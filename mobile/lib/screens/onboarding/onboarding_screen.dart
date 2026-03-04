import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/gradient_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();

  final List<_OnboardingSlide> _slides = const [
    _OnboardingSlide(
      icon: Icons.favorite_border_rounded,
      colors: [Color(0xFFFF5CA8), Color(0xFFFF3F7E)],
      title: 'Өзіңізге қамқор болыңыз',
      description:
          'Көңіл күйіңізді түсініп, күн сайын өзіңізді жұмсақ қолдауға үйреніңіз.',
      actionLabel: 'Келесі',
    ),
    _OnboardingSlide(
      icon: Icons.psychology_alt_outlined,
      colors: [Color(0xFFA877FF), Color(0xFF6D63FF)],
      title: 'Ішкі тыныштықты күшейтіңіз',
      description:
          'Тыныс жаттығулары мен қысқа тәжірибелер тірек сезімін табуға көмектеседі.',
      actionLabel: 'Келесі',
    ),
    _OnboardingSlide(
      icon: Icons.sentiment_satisfied_alt_outlined,
      colors: [Color(0xFF42B9FF), Color(0xFF05B0E6)],
      title: 'Жақсы сәттерді байқап жүріңіз',
      description:
          'Көңіл күйіңізді бақылап, ұсыныстар алып, шағын қадаммен алға жылжыңыз.',
      actionLabel: 'Бастау',
    ),
  ];

  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _slides.length - 1) {
      Navigator.of(context).pushReplacementNamed('/login');
      return;
    }

    _controller.nextPage(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 18, 26, 26),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed('/login'),
                      child: const Text('Өткізіп жіберу'),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _slides.length,
                      onPageChanged: (value) => setState(() => _index = value),
                      itemBuilder: (context, index) {
                        final slide = _slides[index];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 210,
                              height: 210,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.34),
                              ),
                              child: Center(
                                child: Container(
                                  width: 150,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: slide.colors,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x225A2E98),
                                        blurRadius: 24,
                                        offset: Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    slide.icon,
                                    size: 70,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 38),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall
                                  ?.copyWith(
                                    fontFamily: null,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 18,
                                height: 1.55,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) {
                      final selected = index == _index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: selected ? 30 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.secondary
                              : AppColors.mutedText.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 30),
                  GradientButton(
                    label: _slides[_index].actionLabel,
                    icon: Icons.arrow_forward_ios_rounded,
                    onPressed: _next,
                  ),
                ],
              ),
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
    required this.colors,
    required this.title,
    required this.description,
    required this.actionLabel,
  });

  final IconData icon;
  final List<Color> colors;
  final String title;
  final String description;
  final String actionLabel;
}
