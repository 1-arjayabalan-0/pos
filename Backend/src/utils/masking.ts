export const maskEmail = (email: string): string => {
    if (!email) return email;
    const atIndex = email.indexOf('@');
    if (atIndex <= 0) return '***';
    const name = email.slice(0, atIndex);
    const domain = email.slice(atIndex + 1);
    if (!name || !domain) return '***';
    const domainParts = domain.split('.');
    const tld = domainParts.length > 1 ? domainParts[domainParts.length - 1] : domain;
    return `${name[0]}***@${domain[0]}***.${tld}`;
};

export const maskPhone = (phone: string): string => {
    if (!phone) return phone;
    const digits = phone.replace(/\D/g, '');
    if (digits.length < 6) return '*****';
    return `${digits.slice(0, 2)}*****${digits.slice(-4)}`;
};