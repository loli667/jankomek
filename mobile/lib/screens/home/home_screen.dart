import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/mood_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/self_check_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/section_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.bottomNav});

  final Widget? bottomNav;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<_MoodOption> _moodOptions = const [
    _MoodOption(1, Icons.sentiment_very_dissatisfied_outlined, 'Өте нашар'),
    _MoodOption(2, Icons.sentiment_dissatisfied_outlined, 'Нашар'),
    _MoodOption(3, Icons.sentiment_neutral_outlined, 'Орташа'),
    _MoodOption(4, Icons.sentiment_satisfied_outlined, 'Жақсы'),
    _MoodOption(5, Icons.sentiment_very_satisfied_outlined, 'Өте жақсы'),
  ];
  final List<String> _selfCheckEmotions = [
    'тыныш',
    'мазасыз',
    'шаршадым',
    'қуаныштымын',
    'ренжідім'
  ];
  final TextEditingController _noteController = TextEditingController();
  int? _selectedMood;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null) {
        context.read<MoodProvider>().loadEntries(token);
      }
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveMood() async {
    if (_selectedMood == null) return;
    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    final note = _noteController.text.trim().isEmpty
        ? null
        : _noteController.text.trim();
    setState(() => _saving = true);
    try {
      await context.read<MoodProvider>().addEntry(token, _selectedMood!, note);
      _noteController.clear();
      setState(() => _selectedMood = null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Көңіл-күй жазбасы сақталды')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final moodProvider = context.watch<MoodProvider>();

    return AppScaffold(
      bottomNavigationBar: widget.bottomNav,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Сәлем, ${auth.user?.fullName ?? 'жан'} 👋',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            const Text(
              'Бүгін өзіңізді қалай сезінесіз?',
              style: TextStyle(color: AppColors.mutedText),
            ),
            const SizedBox(height: 24),
            SectionCard(
              background: AppColors.primary,
              borderColor: Colors.transparent,
              showShadow: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.emergency_share, color: Colors.white),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Маған қазір қиын',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Тыныс алу таймері, grounding және жедел байланыстар бір жерде.',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    onPressed: () => Navigator.pushNamed(context, '/crisis'),
                    child: const Text('Кризистік режимді ашу'),
                  ),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Көңіл-күй шкаласы',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: _moodOptions.map((option) {
                      final selected = _selectedMood == option.value;
                      return Expanded(
                        child: _MoodOptionButton(
                          option: option,
                          selected: selected,
                          onTap: () =>
                              setState(() => _selectedMood = option.value),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _noteController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Қаласаңыз, көңіл-күй туралы жазыңыз...',
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed:
                        _selectedMood == null || _saving ? null : _saveMood,
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(_saving ? 'Жіберілуде...' : 'Жазбаны сақтау'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Орташа көңіл-күй: ${moodProvider.averageMood.toStringAsFixed(1)} / 5',
                    style: const TextStyle(color: AppColors.mutedText),
                  ),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Өзін-өзі тексеру',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Эмоция, дене күйі және ойыңызды белгілеңіз. Бұл өзіңізді түсінуге көмектеседі.',
                    style: TextStyle(color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _openSelfCheckSheet,
                    icon: const Icon(Icons.favorite_outline),
                    label: const Text('Self-check жасау'),
                  ),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0x1420214F),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.auto_awesome,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'AI ұсынысы',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'AI тәлімгері соңғы жазбаларыңызға қарап тыныштану жаттығуларын ұсынды.',
                    style: TextStyle(color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/therapy'),
                    child: const Text('Дем алу практикасын бастау >'),
                  ),
                ],
              ),
            ),
            GridView.count(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.05,
              children: [
                _QuickAction(
                  icon: Icons.psychology_alt_outlined,
                  label: 'AI Психолог',
                  description: 'Әңгімелесу',
                  onTap: () => context.read<NavigationProvider>().setIndex(1),
                ),
                _QuickAction(
                  icon: Icons.trending_up,
                  label: 'Mood Tracker',
                  description: 'Статистика',
                  onTap: () => Navigator.pushNamed(context, '/mood'),
                ),
                _QuickAction(
                  icon: Icons.menu_book_outlined,
                  label: 'Библиотека',
                  description: 'Ресурстар',
                  onTap: () => Navigator.pushNamed(context, '/library'),
                ),
                _QuickAction(
                  icon: Icons.person_outline,
                  label: 'Профиль',
                  description: 'Аналитика',
                  onTap: () => context.read<NavigationProvider>().setIndex(2),
                ),
              ],
            ),
            SectionCard(
              background: AppColors.warningBg,
              borderColor: Colors.transparent,
              showShadow: false,
              padding: const EdgeInsets.all(18),
              child: const Text(
                'Ескерту: JanKomek кәсіби маманның орнын баспайды. Қауіпті жағдайда маманға жүгініңіз.',
                style: TextStyle(color: AppColors.warningText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSelfCheckSheet() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    final bodyController = TextEditingController();
    final thoughtController = TextEditingController();
    String? selectedEmotion;
    bool saving = false;

    final parentContext = context;
    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Self-check',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: _selfCheckEmotions.map((emotion) {
                      final selected = selectedEmotion == emotion;
                      return ChoiceChip(
                        label: Text(emotion),
                        selected: selected,
                        onSelected: (_) =>
                            setModalState(() => selectedEmotion = emotion),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: bodyController,
                    label: 'Дене күйі',
                    hintText: 'Мысалы: иығым қысылған, тынысым ауыр...',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: thoughtController,
                    label: 'Ойлар',
                    hintText: 'Қазір ойыңызда не бар?',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: selectedEmotion == null || saving
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              try {
                                await context.read<SelfCheckProvider>().add(
                                      token,
                                      selectedEmotion!,
                                      _optionalText(bodyController.text),
                                      _optionalText(thoughtController.text),
                                    );
                                if (context.mounted) {
                                  Navigator.of(sheetContext).pop(true);
                                }
                              } catch (e) {
                                if (mounted) {
                                  setModalState(() => saving = false);
                                  ScaffoldMessenger.of(parentContext)
                                      .showSnackBar(
                                    SnackBar(content: Text('Қате: $e')),
                                  );
                                }
                              }
                            },
                      child: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Сақтау'),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    bodyController.dispose();
    thoughtController.dispose();

    if (saved == true && mounted) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        const SnackBar(content: Text('Self-check сақталды')),
      );
    }
  }

  String? _optionalText(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class _MoodOption {
  const _MoodOption(this.value, this.icon, this.label);

  final int value;
  final IconData icon;
  final String label;
}

class _MoodOptionButton extends StatelessWidget {
  const _MoodOptionButton({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _MoodOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : const Color(0x1420214F),
              shape: BoxShape.circle,
            ),
            child: Icon(
              option.icon,
              color: selected ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            option.value.toString(),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.primary : AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppShapes.cardRadius),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppShapes.cardRadius),
          border: Border.all(color: AppColors.border),
          boxShadow: const [AppShapes.cardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0x1420214F),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(
                color: AppColors.mutedText,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
