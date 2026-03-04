import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/auth_validators.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/section_card.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _requestFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _sending = false;
  bool _resetting = false;
  PasswordResetRequestResult? _requestResult;

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return AppScaffold(
      appBar: AppBar(
        title: const Text('Құпиясөзді қалпына келтіру'),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            SectionCard(
              background: AppColors.warningBg,
              borderColor: Colors.transparent,
              showShadow: false,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Сынақ режимі',
                    style: TextStyle(
                      color: AppColors.warningText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Бұл нұсқада жалған электрондық пошта қолданылуы мүмкін. Сол себепті қалпына келтіру коды осы экранда бірден көрсетіледі.',
                    style: TextStyle(
                      color: AppColors.warningText,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            SectionCard(
              child: Form(
                key: _requestFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1-қадам',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Тіркелгінің электрондық поштасын енгізіп, қалпына келтіру кодын алыңыз.',
                      style: TextStyle(color: AppColors.mutedText),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _emailController,
                      label: 'Электрондық пошта',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      leadingIcon: Icons.mail_outline,
                      validator: AuthValidators.validateEmail,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _sending ? null : () => _sendRequest(auth),
                      child: _sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Кодты алу'),
                    ),
                  ],
                ),
              ),
            ),
            if (_requestResult != null)
              _buildRequestResultCard(_requestResult!),
            SectionCard(
              child: Form(
                key: _resetFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2-қадам',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _requestResult?.hasInAppToken == true
                          ? 'Код өріске автоматты түрде қойылды. Енді жаңа құпиясөзді енгізіңіз.'
                          : 'Қалпына келтіру кодын енгізіп, жаңа құпиясөз орнатыңыз.',
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _tokenController,
                      label: 'Қалпына келтіру коды',
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      leadingIcon: Icons.verified_outlined,
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'Қалпына келтіру кодын енгізіңіз';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _newPasswordController,
                      label: 'Жаңа құпиясөз',
                      leadingIcon: Icons.lock_outline,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      isPassword: true,
                      validator: AuthValidators.validateStrongPassword,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _resetting ? null : () => _resetPassword(auth),
                      child: _resetting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Құпиясөзді жаңарту'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestResultCard(PasswordResetRequestResult result) {
    final expiresText = result.expiresInMinutes == null
        ? null
        : 'Код ${result.expiresInMinutes} минут жарамды.';

    return SectionCard(
      background: AppColors.backgroundSoft,
      borderColor: AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.detail,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (expiresText != null) ...[
            const SizedBox(height: 8),
            Text(
              expiresText,
              style: const TextStyle(color: AppColors.secondaryText),
            ),
          ],
          if (result.hasInAppToken) ...[
            const SizedBox(height: 14),
            const Text(
              'Қалпына келтіру коды',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              result.resetToken!,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _copyToken(result.resetToken!),
              icon: const Icon(Icons.copy_all_outlined),
              label: const Text('Кодты көшіру'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _sendRequest(AuthProvider auth) async {
    if (!(_requestFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _sending = true);
    try {
      final result = await auth.requestPasswordReset(
        AuthValidators.normalizeEmail(_emailController.text),
      );
      if (!mounted) return;

      setState(() {
        _requestResult = result;
        if (result.hasInAppToken) {
          _tokenController.text = result.resetToken!;
        }
      });
      AppToast.showSuccess(context, result.detail);
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(context, 'Қалпына келтіру сәтсіз: $e');
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  Future<void> _resetPassword(AuthProvider auth) async {
    if (!(_resetFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _resetting = true);
    try {
      await auth.resetPassword(
        _tokenController.text.trim(),
        _newPasswordController.text,
      );
      if (!mounted) return;

      AppToast.showSuccess(context, 'Құпиясөз жаңартылды');
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(context, 'Құпиясөзді өзгерту сәтсіз: $e');
    } finally {
      if (mounted) {
        setState(() => _resetting = false);
      }
    }
  }

  Future<void> _copyToken(String token) async {
    await Clipboard.setData(ClipboardData(text: token));
    if (!mounted) return;
    AppToast.showSuccess(context, 'Код көшірілді');
  }
}
