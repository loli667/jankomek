import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/section_card.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _sending = false;
  bool _resetting = false;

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1-қадам: Email мекенжайыңызды енгізіңіз. Біз қалпына келтіру токенін жібереміз.',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _emailController,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    leadingIcon: Icons.mail_outline,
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
                        : const Text('Токен жіберу'),
                  ),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2-қадам: Токенді және жаңа құпиясөзді енгізіңіз.',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _tokenController,
                    label: 'Токен',
                    leadingIcon: Icons.verified_outlined,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _newPasswordController,
                    label: 'Жаңа құпиясөз',
                    leadingIcon: Icons.lock_outline,
                    isPassword: true,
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
          ],
        ),
      ),
    );
  }

  Future<void> _sendRequest(AuthProvider auth) async {
    setState(() => _sending = true);
    try {
      await auth.requestPasswordReset(_emailController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Нұсқаулар email арқылы жіберілді')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Қате: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  Future<void> _resetPassword(AuthProvider auth) async {
    setState(() => _resetting = true);
    try {
      await auth.resetPassword(
        _tokenController.text.trim(),
        _newPasswordController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Құпиясөз сәтті жаңартылды')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Қате: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _resetting = false);
      }
    }
  }
}
