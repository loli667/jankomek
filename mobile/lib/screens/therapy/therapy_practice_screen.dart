import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';

class TherapyPractice {
  const TherapyPractice({
    required this.title,
    required this.description,
    required this.icon,
    required this.duration,
    required this.steps,
    required this.reflectionPrompt,
  });

  final String title;
  final String description;
  final IconData icon;
  final String duration;
  final List<String> steps;
  final String reflectionPrompt;

  static List<TherapyPractice> samples() {
    return [
      const TherapyPractice(
        title: 'Тыныс алу',
        description: '4-7-8 әдісі арқылы тыныштық табу',
        icon: Icons.air,
        duration: '5 минут',
        steps: [
          'Ыңғайлы отырыңыз және арқаңызды тік ұстаңыз.',
          'Мұрын арқылы 4 секунд дем алыңыз.',
          '7 секунд бойы тынысты ұстап тұрыңыз.',
          'Ауыз арқылы 8 секундта баяу шығарыңыз.',
          'Циклді 4 рет қайталаңыз және денеңізді бақылаңыз.',
        ],
        reflectionPrompt: 'Жаттығудан кейін денеңіздегі сезімдерді жазыңыз.',
      ),
      const TherapyPractice(
        title: 'Медитация',
        description: '5 минуттық mindful медитация',
        icon: Icons.self_improvement_outlined,
        duration: '7 минут',
        steps: [
          'Көзді жұма отырып, тынысты бақылаңыз.',
          'Келген ойларды бағаламай, жай ғана байқаңыз.',
          'Назарды дене сезімдеріне аударыңыз.',
          'Кеудеңіз бен иығыңыздың босаңсуын елестетіңіз.',
          'Соңында үш терең дем алып, көзіңізді ашыңыз.',
        ],
        reflectionPrompt: 'Қандай ойлар келді? Қайсысын жіберуге дайынсыз?',
      ),
      const TherapyPractice(
        title: 'Стресс басқару',
        description: 'Grounding 5-4-3-2-1',
        icon: Icons.energy_savings_leaf_outlined,
        duration: '6 минут',
        steps: [
          'Көруге болатын 5 затты атап шығыңыз.',
          'Сезінуге болатын 4 нәрсені анықтаңыз.',
          'Еститін 3 дыбысты тыңдаңыз.',
          'Иіскеуге болатын 2 нәрсені байқаңыз.',
          'Дәмін сезетін 1 нәрсені атап өтіңіз.',
        ],
        reflectionPrompt: 'Қай сезім мүшесі сізге көбірек көмектесті?',
      ),
      const TherapyPractice(
        title: 'Ұйқы',
        description: 'Тыныш ұйқыға арналған ритуал',
        icon: Icons.nightlight_outlined,
        duration: '10 минут',
        steps: [
          'Экрандарды өшіріп, жарықты жұмсарта түсіңіз.',
          'Бөлмеңізді желдетіп, ыңғайлы төсек дайындаңыз.',
          '2 минут бойы денеңізді созу жаттығуын жасаңыз.',
          'Күн үшін алғыс айтып, ойыңызды тыныштандырыңыз.',
          'Жұмсақ музыка немесе ақ шуды қосып, көзіңізді жұмыңыз.',
        ],
        reflectionPrompt: 'Қай қадам сізге ұйықтауға көбірек көмектесті?',
      ),
      const TherapyPractice(
        title: 'Өзін-өзі қабылдау',
        description: 'Позитивті аффирмациялар',
        icon: Icons.favorite_border,
        duration: '8 минут',
        steps: [
          'Айна алдында тұрып, тыныс алыңыз.',
          'Өзіңіз туралы 3 жылы сөз айтыңыз.',
          'Қиындықтарды еңсерген 2 жағдайды еске түсіріңіз.',
          'Бүгінгі күніңіз үшін бір алғыс жазыңыз.',
          'Аффирмацияны қайталаңыз: «Мен өзімді бағалаймын»',
        ],
        reflectionPrompt: 'Сіз өзіңіз туралы қандай жаңа ой қалыптастырдыңыз?',
      ),
    ];
  }
}

class TherapyPracticeScreen extends StatefulWidget {
  const TherapyPracticeScreen({super.key, required this.practice});

  final TherapyPractice practice;

  @override
  State<TherapyPracticeScreen> createState() => _TherapyPracticeScreenState();
}

class _TherapyPracticeScreenState extends State<TherapyPracticeScreen> {
  final TextEditingController _notesController = TextEditingController();
  int _currentStep = 0;
  bool _started = false;
  bool _completed = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _handleAction() {
    if (!_started) {
      setState(() => _started = true);
      return;
    }
    if (_completed) {
      Navigator.of(context).pop();
      return;
    }
    if (_currentStep < widget.practice.steps.length - 1) {
      setState(() => _currentStep++);
    } else {
      setState(() => _completed = true);
    }
  }

  String get _buttonLabel {
    if (!_started) return 'Бастау';
    if (_completed) return 'Сеансты аяқтау';
    return _currentStep == widget.practice.steps.length - 1
        ? 'Аяқтау'
        : 'Келесі қадам';
  }

  @override
  Widget build(BuildContext context) {
    final practice = widget.practice;
    return AppScaffold(
      appBar: AppBar(
        title: Text(practice.title),
      ),
      bottomPadding: 0,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SectionCard(
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: const Color(0x1420214F),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(practice.icon, color: AppColors.primary),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                practice.description,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Ұзақтығы: ${practice.duration}',
                                style: const TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Қадамдар',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(practice.steps.length, (index) {
                          final step = practice.steps[index];
                          final isDone = index < _currentStep;
                          final isCurrent = index == _currentStep;
                          final indicatorColor = !_started
                              ? AppColors.mutedText
                              : isDone
                                      ? AppColors.primary
                                      : isCurrent
                                          ? AppColors.primary
                                          : AppColors.mutedText.withValues(alpha: 0.4);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: const Color(0x1420214F),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Icon(
                                      isDone
                                          ? Icons.check
                                          : Icons.circle_outlined,
                                      size: 16,
                                      color: indicatorColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    step,
                                    style: TextStyle(
                                      color: isDone
                                          ? AppColors.primary
                                          : AppColors.secondaryText,
                                      fontWeight:
                                          isCurrent ? FontWeight.w600 : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  if (_completed)
                    SectionCard(
                      background: AppColors.warningBg,
                      borderColor: Colors.transparent,
                      showShadow: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Жаттығу аяқталды 🎉',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.warningText,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Қалауыңызша ойларыңызды жазып, нәтижені бағалаңыз.',
                            style: TextStyle(color: AppColors.warningText),
                          ),
                        ],
                      ),
                    ),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          practice.reflectionPrompt,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _notesController,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            hintText:
                                'Аралық ойларыңызды немесе сезімдеріңізді жазыңыз...',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _handleAction,
              child: Text(_buttonLabel),
            ),
          ),
        ],
      ),
    );
  }
}
