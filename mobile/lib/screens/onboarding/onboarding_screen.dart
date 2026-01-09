import 'package:flutter/material.dart';

import '../../core/theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final List<_OnboardingSlide> _slides = const [
    _OnboardingSlide(
      icon: Icons.psychology_alt_outlined,
      title: 'Эмоцияңды түсін',
      description:
          'Күнделікті көңіл-күйіңізді бақылаңыз және өзіңізді жақсырақ түсініңіз',
    ),
    _OnboardingSlide(
      icon: Icons.chat_bubble_outline,
      title: 'AI арқылы қолдау',
      description:
          'Кез келген уақытта кеңес алыңыз және тыңдап алушыға ие болыңыз',
    ),
    _OnboardingSlide(
      icon: Icons.shield_outlined,
      title: 'Қауіпсіз әрі құпия',
      description:
          'Сіздің деректеріңіз толығымен қорғалған және құпия сақталады',
    ),
  ];

  int _step = 0;

  void _handleNext() {
    if (_step < _slides.length - 1) {
      setState(() => _step++);
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  void _handleBack() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_step];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    key: ValueKey(slide.title),
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: const Color(0x1420214F),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      slide.icon,
                      size: 48,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Column(
                    key: ValueKey('${slide.title}-${slide.description}'),
                    children: [
                      Text(
                        slide.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: AppColors.primary),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        slide.description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (index) {
                    final selected = index == _step;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: selected ? 26 : 8,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _handleNext,
                    child: Text(
                      _step < _slides.length - 1 ? 'Келесі' : 'Бастау',
                    ),
                  ),
                ),
                if (_step > 0) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _handleBack,
                      child: const Text('Артқа'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}
