import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/validators.dart';
import '../../blocs/login/login_bloc.dart';
import '../common/app_button.dart';
import '../common/app_text_field.dart';

/// Mobile number + PIN fields and the Login button.
///
/// Stateless: the controllers and form key belong to LoginScreen.
/// Only the small parts that depend on the bloc rebuild (BlocSelector).
class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.formKey,
    required this.mobileController,
    required this.pinController,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController mobileController;
  final TextEditingController pinController;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;
    final bloc = context.read<LoginBloc>();

    return Form(
      key: formKey,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.login,
              textAlign: TextAlign.center,
              style: context.textTheme.headlineSmall,
            ),
            SizedBox(height: dimens.xs),
            Text(
              AppStrings.loginSubtitle,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            SizedBox(height: dimens.xl),
            BlocSelector<LoginBloc, LoginState, String?>(
              selector: (state) => state.fieldErrors['mobile'],
              builder: (context, error) => AppTextField(
                controller: mobileController,
                label: AppStrings.mobile,
                hint: AppStrings.mobileHint,
                prefixIcon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(AppConstants.mobileLength),
                ],
                validator: Validators.mobile,
                errorText: error,
                onChanged: (_) => bloc.add(const LoginFieldChanged('mobile')),
              ),
            ),
            SizedBox(height: dimens.md),
            BlocSelector<LoginBloc, LoginState, String?>(
              selector: (state) => state.fieldErrors['pin'],
              builder: (context, error) => AppTextField(
                controller: pinController,
                label: AppStrings.pin,
                hint: AppStrings.pinHint,
                prefixIcon: Icons.pin_outlined,
                isPassword: true, // hidden, with show/hide toggle
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(AppConstants.pinMaxLength),
                ],
                validator: Validators.pin,
                errorText: error,
                onChanged: (_) => bloc.add(const LoginFieldChanged('pin')),
                onSubmitted: (_) => onSubmit(),
              ),
            ),
            SizedBox(height: dimens.xl),
            BlocSelector<LoginBloc, LoginState, bool>(
              selector: (state) => state.isLoading,
              builder: (context, isLoading) => AppButton(
                label: AppStrings.login,
                isLoading: isLoading,
                expand: true,
                onPressed: onSubmit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
