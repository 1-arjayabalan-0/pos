[CmdletBinding()]
param(
  [string]$Server = 'localhost',
  [string]$Database,
  [string]$Login,
  [string]$EnvFile,
  [switch]$SkipElevation
)

$ErrorActionPreference = 'Stop'

$scriptDir = Split-Path -Parent $PSCommandPath
$backendDir = Split-Path -Parent $scriptDir
if (-not $EnvFile) {
  $EnvFile = Join-Path $backendDir '.env'
}

function Read-DotEnv {
  param([string]$Path)
  if (-not (Test-Path -LiteralPath $Path)) {
    throw "Environment file not found: $Path"
  }
  $values = @{}
  foreach ($line in Get-Content -LiteralPath $Path) {
    $trimmed = $line.Trim()
    if (-not $trimmed -or $trimmed.StartsWith('#')) { continue }
    $index = $trimmed.IndexOf('=')
    if ($index -lt 1) { continue }
    $key = $trimmed.Substring(0, $index).Trim()
    $value = $trimmed.Substring($index + 1).Trim()
    if (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'"))) {
      $value = $value.Substring(1, $value.Length - 2)
    }
    $values[$key] = $value
  }
  return $values
}

function ConvertTo-SqlLiteral {
  param([string]$Value)
  return $Value.Replace("'", "''")
}

function ConvertTo-SqlIdentifier {
  param([string]$Value)
  return '[' + $Value.Replace(']', ']]') + ']'
}

$dotenv = Read-DotEnv -Path $EnvFile
if (-not $Database) { $Database = if ($dotenv['DB_NAME']) { $dotenv['DB_NAME'] } else { 'POS' } }
if (-not $Login) { $Login = if ($dotenv['DB_USER']) { $dotenv['DB_USER'] } else { 'pos_app' } }
$Password = $dotenv['DB_PASS']
if ([string]::IsNullOrWhiteSpace($Password)) {
  throw "DB_PASS missing in $EnvFile"
}

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  if ($SkipElevation) {
    throw 'Administrator privileges required to enable mixed mode and restart SQL Server.'
  }
  Write-Host 'Administrator privileges required. Requesting elevation...'
  $argList = @(
    '-NoProfile',
    '-ExecutionPolicy', 'Bypass',
    '-File', "`"$PSCommandPath`"",
    '-Server', "`"$Server`"",
    '-Database', "`"$Database`"",
    '-Login', "`"$Login`"",
    '-EnvFile', "`"$EnvFile`""
  )
  $process = Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $argList -PassThru -Wait
  exit $process.ExitCode
}

$instanceKey = 'HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL'
if (-not (Test-Path $instanceKey)) {
  throw 'SQL Server instance registry key not found.'
}
$instanceId = (Get-ItemProperty -Path $instanceKey).MSSQLSERVER
if (-not $instanceId) {
  throw 'Default SQL Server instance MSSQLSERVER not registered.'
}

$service = Get-Service -Name 'MSSQLSERVER' -ErrorAction Stop
$loginModePath = "HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\$instanceId\MSSQLServer"
$loginMode = (Get-ItemProperty -Path $loginModePath -Name LoginMode -ErrorAction Stop).LoginMode

function Wait-ForSqlServer {
  param([int]$Attempts = 30)
  for ($i = 0; $i -lt $Attempts; $i++) {
    & sqlcmd -S $Server -E -C -Q 'SELECT 1' -b *> $null
    if ($LASTEXITCODE -eq 0) { return }
    Start-Sleep -Seconds 1
  }
  throw "SQL Server $Server did not become ready after restart."
}

if ($loginMode -ne 2) {
  Write-Host "Enabling mixed-mode authentication on $instanceId..."
  Set-ItemProperty -Path $loginModePath -Name LoginMode -Value 2
  Write-Host 'Restarting MSSQLSERVER service...'
  Restart-Service -Name $service.Name -Force
  Wait-ForSqlServer
}

$sqlDatabase = ConvertTo-SqlIdentifier $Database
$sqlLogin = ConvertTo-SqlIdentifier $Login
$sqlPassword = ConvertTo-SqlLiteral $Password
$sqlLoginLiteral = ConvertTo-SqlLiteral $Login
$sqlDbLiteral = ConvertTo-SqlLiteral $Database

$sql = @"
IF DB_ID(N'$sqlDbLiteral') IS NULL
BEGIN
  CREATE DATABASE $sqlDatabase;
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.sql_logins WHERE name = N'$sqlLoginLiteral')
BEGIN
  CREATE LOGIN $sqlLogin WITH PASSWORD = N'$sqlPassword', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;
END
ELSE
BEGIN
  ALTER LOGIN $sqlLogin WITH PASSWORD = N'$sqlPassword', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;
END
GO

USE $sqlDatabase;
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'$sqlLoginLiteral')
BEGIN
  CREATE USER $sqlLogin FOR LOGIN $sqlLogin;
END
ELSE
BEGIN
  ALTER USER $sqlLogin WITH LOGIN = $sqlLogin;
END
GO

IF NOT EXISTS (
  SELECT 1
  FROM sys.database_role_members drm
  JOIN sys.database_principals role_principal ON role_principal.principal_id = drm.role_principal_id
  JOIN sys.database_principals member_principal ON member_principal.principal_id = drm.member_principal_id
  WHERE role_principal.name = N'db_owner' AND member_principal.name = N'$sqlLoginLiteral'
)
BEGIN
  ALTER ROLE [db_owner] ADD MEMBER $sqlLogin;
END
GO
"@

$tempFile = Join-Path ([System.IO.Path]::GetTempPath()) ("pos-setup-{0}.sql" -f [Guid]::NewGuid().ToString('N'))
try {
  Set-Content -LiteralPath $tempFile -Value $sql -Encoding UTF8
  & sqlcmd -S $Server -E -C -b -i $tempFile
  if ($LASTEXITCODE -ne 0) {
    throw "sqlcmd failed with exit code $LASTEXITCODE"
  }
} finally {
  Remove-Item -LiteralPath $tempFile -Force -ErrorAction SilentlyContinue
}

$mode = (& sqlcmd -S $Server -E -C -h -1 -W -b -Q "SET NOCOUNT ON; SELECT CAST(SERVERPROPERTY('IsIntegratedSecurityOnly') AS int);").Trim()
if ($mode -ne '0') {
  throw "Mixed-mode authentication is still disabled (IsIntegratedSecurityOnly=$mode)."
}

$previousSqlCmdPassword = $env:SQLCMDPASSWORD
try {
  $env:SQLCMDPASSWORD = $Password
  $verify = & sqlcmd -S $Server -U $Login -d $Database -C -h -1 -W -b -Q "SET NOCOUNT ON; SELECT DB_NAME() + '|' + SUSER_SNAME();"
  if ($LASTEXITCODE -ne 0) {
    throw "SQL login verification failed for $Login on $Database."
  }
  Write-Host "SQL Server ready. Verified login: $($verify.Trim())"
} finally {
  if ($null -eq $previousSqlCmdPassword) {
    Remove-Item Env:\SQLCMDPASSWORD -ErrorAction SilentlyContinue
  } else {
    $env:SQLCMDPASSWORD = $previousSqlCmdPassword
  }
}

Write-Host "Database $Database ready at $Server."
