import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth_validators.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/section_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return AppScaffold(
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 28),
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: const LinearGradient(
                    colors: [AppColors.secondary, AppColors.primary],
                  ),
                  boxShadow: const [AppShapes.cardShadow],
                ),
                child: Center(
                  child: Image.asset(
                    'assets/photo1_transparent.png',
                    width: 42,
                    height: 42,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Қайта келгеніңізге қуаныштымыз',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontFamily: null,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Тіркелгіңізге кіріңіз',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      controller: _emailController,
                      label: 'Электрондық пошта',
                      hintText: 'example@mail.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: AuthValidators.validateEmail,
                      autofillHints: const [
                        AutofillHints.username,
                        AutofillHints.email,
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _passwordController,
                      label: 'Құпиясөз',
                      hintText: 'Құпиясөзді енгізіңіз',
                      isPassword: true,
                      validator: AuthValidators.validateLoginPassword,
                      autofillHints: const [AutofillHints.password],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/forgot-password'),
                        child: const Text('Құпиясөзді ұмыттыңыз ба?'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    GradientButton(
                      label: auth.loading ? 'Кіріп жатыр...' : 'Кіру',
                      onPressed: auth.loading ? null : _handleSubmit,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pushReplacementNamed(
                          context,
                          '/register',
                        ),
                        child: const Text('Тіркелгі жоқ па? Тіркелу'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final auth = context.read<AuthProvider>();

    try {
      await auth.login(
        AuthValidators.normalizeEmail(_emailController.text),
        _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      if (auth.isAuthenticated) {
        AppToast.showSuccess(context, 'Кіру сәтті аяқталды');
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      AppToast.showError(context, e.toString());
    }
  }
}
