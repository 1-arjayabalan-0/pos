import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/route_names.dart';
import '../../../core/utils/extensions.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/login/login_bloc.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/fade_slide_in.dart';
import '../../widgets/login/login_background.dart';
import '../../widgets/login/login_card.dart';
import '../../widgets/login/login_footer_links.dart';
import '../../widgets/login/login_form.dart';
import '../../widgets/login/login_header.dart';

/// Screen pattern used across the app:
/// - The screen owns the bloc, controllers, and navigation.
/// - The UI pieces are stateless widgets in `widgets/<screen>/`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LoginBloc _bloc = sl<LoginBloc>();
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _mobileController.dispose();
    _pinController.dispose();
    _bloc.close();
    super.dispose();
  }

  void _submit() {
    context.hideKeyboard();
    if (!_formKey.currentState!.validate()) return;
    _bloc.add(LoginSubmitted(
      mobile: _mobileController.text,
      pin: _pinController.text,
    ));
  }

  void _onStateChanged(BuildContext context, LoginState state) {
    switch (state.status) {
      case LoginStatus.success:
        // AuthBloc updates -> router redirects to the Dashboard.
        context.read<AuthBloc>().add(AuthLoggedIn(state.user!));
      case LoginStatus.failure when state.fieldErrors.isEmpty:
        AppSnackbar.error(state.errorMessage!);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dimens = context.dimens;

    return BlocProvider.value(
      value: _bloc,
      child: BlocListener<LoginBloc, LoginState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: _onStateChanged,
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              const LoginBackground(),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(dimens.lg),
                    child: MaxWidthContainer(
                      maxWidth: Breakpoints.maxFormWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const FadeSlideIn(child: LoginHeader()),
                          SizedBox(height: dimens.xl),
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 120),
                            child: LoginCard(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  LoginForm(
                                    formKey: _formKey,
                                    mobileController: _mobileController,
                                    pinController: _pinController,
                                    onSubmit: _submit,
                                  ),
                                  SizedBox(height: dimens.md),
                                  LoginFooterLinks(
                                    onForgotPassword: () => context.push(RoutePaths.forgotPassword),
                                    onRegister: () => context.push(RoutePaths.register),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
