import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/routes/route_names.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/navigation_helper.dart';
import '../../logic/auth_cubit/auth_cubit.dart';
import '../../logic/auth_cubit/auth_state.dart';
import '../widgets/auth_consumer.dart';
import '../widgets/auth_helpers.dart';
import '../widgets/labeled_auth_field.dart';
import 'auth_widget.dart';


class ConfirmEmailScreen extends StatefulWidget {
  final String? userId;
  final String? email;

  const ConfirmEmailScreen({super.key, this.userId, this.email});

  @override
  State<ConfirmEmailScreen> createState() => _ConfirmEmailScreenState();
}

class _ConfirmEmailScreenState extends State<ConfirmEmailScreen> {
  final _codeCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _userId;
  String? _email;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final cubit = context.read<AuthCubit>();
    final storage = cubit.storage;

    final savedUserId = await storage.getUserId();
    final savedEmail = await storage.getEmail();

    setState(() {
      _userId = widget.userId ?? savedUserId;
      _email = widget.email ?? savedEmail;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = context.watch<AuthCubit>();
    final isLoading = authCubit.state is ConfirmEmailLoading;

    return AuthConsumer(
      title: AppStrings.authVerifyYourEmail,
      subtitle: '${AppStrings.authWeSentCodeTo} ${_email ?? AppStrings.authEmail}',
      isLoadingCondition: (state) => state is ConfirmEmailLoading,
      listener: _handleStateChanges,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            LabeledAuthField(
              label: AppStrings.authVerificationCode,
              hint: '',
              controller: _codeCtrl,
              enabled: !isLoading,
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? AppStrings.authRequired : null,
              prefixIcon: AppIcons.key,
            ),
            const SizedBox(height: 24),

            AuthGradientButton(
              label: AppStrings.authConfirm,
              isLoading: isLoading,
              onTap: () => _onConfirmPressed(context),
            ),

            const SizedBox(height: 20),

            _buildResendButton(context, isLoading),
          ],
        ),
      ),
    );
  }

  void _handleStateChanges(BuildContext context, AuthState state) {
    if (state is ConfirmEmailSuccess) {
      showSuccessMessage(context, AppStrings.authEmailVerified);
      Future.delayed(
        const Duration(seconds: 2),
        () => navigateTo(context, RouteNames.login),
      );
    }

    if (state is ConfirmEmailFailure) {
      showAuthError(context, state.message);
    }

    if (state is ResendEmailSuccess) {
      showSuccessMessage(context, AppStrings.authCheckInbox);
    }

    if (state is ResendEmailFailure) {
      showAuthError(context, state.message);
    }
  }

  void _onConfirmPressed(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().confirmEmail(
        userId: _userId,
        code: _codeCtrl.text.trim(),
      );
    }
  }

  Widget _buildResendButton(BuildContext context, bool isLoading) {
    return Center(
      child: TextButton(
        onPressed: isLoading
            ? null
            : () {
                if (_email == null || _email!.isEmpty) {
                  showAuthError(context, 'Missing email');
                  return;
                }

                context.read<AuthCubit>().resendConfirmEmail(_email!);
              },
        child: Text(AppStrings.authDidntGetCode),
      ),
    );
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }
}
