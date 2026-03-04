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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text('Тіркелу'),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Жаңа тіркелгі жасаңыз',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontFamily: null,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Қазір бірнеше мәлімет жеткілікті. Қалғанын кейін толықтыра аласыз.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 16,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              SectionCard(
                child: Column(
                  children: [
                    AppTextField(
                      controller: _nameController,
                      label: 'Аты-жөні',
                      validator: AuthValidators.validateFullName,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _emailController,
                      label: 'Электрондық пошта',
                      keyboardType: TextInputType.emailAddress,
                      validator: AuthValidators.validateEmail,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _ageController,
                            label: 'Жасы',
                            keyboardType: TextInputType.number,
                            validator: AuthValidators.validateAge,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            controller: _phoneController,
                            label: 'Шұғыл байланыс нөмірі',
                            keyboardType: TextInputType.phone,
                            validator: AuthValidators.validatePhone,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _passwordController,
                      label: 'Құпиясөз',
                      isPassword: true,
                      validator: AuthValidators.validateStrongPassword,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _confirmController,
                      label: 'Құпиясөзді қайталаңыз',
                      isPassword: true,
                      validator: _validateConfirmPassword,
                    ),
                    const SizedBox(height: 18),
                    GradientButton(
                      label: _submitting ? 'Тіркеліп жатыр...' : 'Тіркелу',
                      onPressed: _submitting ? null : _handleSubmit,
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/login'),
                      child: const Text('Тіркелгіңіз бар ма? Кіру'),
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

  String? _validateConfirmPassword(String? value) {
    final passwordError = AuthValidators.validateStrongPassword(
      _passwordController.text,
    );
    if (passwordError != null) {
      return 'Алдымен дұрыс құпиясөз енгізіңіз';
    }
    if ((value ?? '').isEmpty) {
      return 'Құпиясөзді қайталаңыз';
    }
    if (value != _passwordController.text) {
      return 'Құпиясөздер сәйкес келмейді';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final auth = context.read<AuthProvider>();
    final phone = AuthValidators.normalizePhone(_phoneController.text);

    setState(() => _submitting = true);
    try {
      await auth.register(
        email: AuthValidators.normalizeEmail(_emailController.text),
        password: _passwordController.text,
        fullName: AuthValidators.normalizeFullName(_nameController.text),
        age: int.tryParse(_ageController.text.trim()),
        emergencyPhone: phone,
      );
      if (!mounted) return;
      AppToast.showSuccess(context, 'Тіркелгі жасалды');
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(context, e.toString());
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }
}
