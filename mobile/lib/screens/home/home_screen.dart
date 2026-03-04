import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/therapy.dart';
import '../../providers/auth_provider.dart';
import '../../providers/mood_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/self_check_provider.dart';
import '../../services/analytics_service.dart';
import '../../services/therapy_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/section_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.bottomNav});

  final Widget? bottomNav;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _analyticsService = AnalyticsService();
  final _therapyService = TherapyService();
  final List<_HomeMood> _moods = const [
    _HomeMood(5, 'Өте жақсы', '😊'),
    _HomeMood(4, 'Жақсы', '🙂'),
    _HomeMood(3, 'Қалыпты', '😐'),
    _HomeMood(2, 'Мұңды', '😔'),
  ];
  final List<String> _selfCheckEmotions = const [
    'calm',
    'anxious',
    'tired',
    'hopeful',
    'angry',
  ];

  AnalyticsSummaryModel? _summary;
  TherapyModel? _recommendedPractice;
  int? _selectedMood;
  bool _savingMood = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDashboard());
  }

  Future<void> _loadDashboard() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      return;
    }

    setState(() => _loading = true);
    try {
      await context.read<MoodProvider>().loadEntries(token);
      final summary = await _analyticsService.fetchMoodSummary(token);
      final recommendations = await _therapyService.recommend(
        token,
        summary.averageMood == 0 ? 3 : summary.averageMood.round().clamp(1, 5),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _summary = summary;
        _recommendedPractice =
            recommendations.isEmpty ? null : recommendations.first;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      AppToast.showError(context, e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _saveQuickMood() async {
    if (_selectedMood == null) {
      AppToast.showError(context, 'Көңіл күйді таңдаңыз');
      return;
    }

    final token = context.read<AuthProvider>().token;
    if (token == null) {
      return;
    }

    setState(() => _savingMood = true);
    try {
      await context.read<MoodProvider>().addEntry(
            token,
            _selectedMood!,
            null,
          );
      if (!mounted) {
        return;
      }
      AppToast.showSuccess(context, 'Көңіл күй сақталды');
      await _loadDashboard();
    } catch (e) {
      if (!mounted) {
        return;
      }
      AppToast.showError(context, e.toString());
    } finally {
      if (mounted) {
        setState(() => _savingMood = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final entriesCount = _summary?.entriesCount ?? 0;
    final streakDays = _summary?.streakDays ?? 0;
    final weeklyGoalPercent = entriesCount == 0
        ? 0.0
        : (entriesCount.clamp(0, 7) / 7).toDouble();

    return AppScaffold(
      bottomNavigationBar: widget.bottomNav,
      child: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: ListView(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Сәлем, ${user?.fullName?.split(' ').first ?? 'дос'}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              fontFamily: null,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Бүгін өзіңізді қалай сезініп тұрсыз?',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
                _RoundIconButton(
                  icon: Icons.edit_note_rounded,
                  onTap: () => Navigator.pushNamed(context, '/mood'),
                ),
                const SizedBox(width: 10),
                _RoundIconButton(
                  icon: Icons.person_outline_rounded,
                  onTap: () => context.read<NavigationProvider>().setIndex(4),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: _moods.map((mood) {
                      final selected = _selectedMood == mood.score;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => setState(() => _selectedMood = mood.score),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary.withValues(alpha: 0.10)
                                    : AppColors.backgroundSoft,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary.withValues(alpha: 0.35)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    mood.emoji,
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    mood.label,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _savingMood ? null : _saveQuickMood,
                      child: Text(
                        _savingMood ? 'Сақталып жатыр...' : 'Көңіл күйді сақтау',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            GradientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _GradientMetric(
                        title: '$streakDays күн',
                        subtitle: 'Қатарынан күн',
                      ),
                      const SizedBox(width: 12),
                      _GradientMetric(
                        title: '${(weeklyGoalPercent * 100).round()}%',
                        subtitle: 'Апталық мақсат',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      minHeight: 8,
                      value: weeklyGoalPercent,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    streakDays > 0
                        ? 'Жақсы нәтиже. Күн сайын шағын қадамды жалғастырыңыз.'
                        : 'Бүгін алғашқы шағын қадамды жасаңыз.',
                    style: const TextStyle(
                      color: Colors.white,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            SectionCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Күн кеңесі',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _summary?.suggestedFocus.isNotEmpty == true
                              ? _summary!.suggestedFocus
                              : 'Өзіңізге жұмсақ болыңыз. Бір тыныш қадамның өзі жеткілікті.',
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            GradientCard(
              colors: const [
                Color(0xFFD94A6A),
                Color(0xFF9C2AB3),
              ],
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Шұғыл көмек керек пе?',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Тәулік бойы шұғыл қолдау',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/crisis'),
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    child: const Text('Ашу'),
                  ),
                ],
              ),
            ),
            if (_recommendedPractice != null)
              GradientCard(
                colors: const [
                  Color(0xFF9C7AE8),
                  Color(0xFF5A2E98),
                ],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Бүгінгі тәжірибе',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFB200),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Ұсынамыз',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _recommendedPractice!.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 28,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _recommendedPractice!.description,
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white),
                      ),
                      onPressed: () => context.read<NavigationProvider>().setIndex(2),
                      child: const Text('Тәжірибені бастау'),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                Text(
                  'Жылдам өту',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFamily: null,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _openSelfCheckSheet,
                  child: const Text('Өзін тексеру'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.count(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.02,
              children: [
                _QuickTile(
                  title: 'AI сұхбат',
                  icon: Icons.psychology_alt_outlined,
                  colors: const [Color(0xFF4B9BFF), Color(0xFF6D63FF)],
                  onTap: () => context.read<NavigationProvider>().setIndex(1),
                ),
                _QuickTile(
                  title: 'Тәжірибелер',
                  icon: Icons.air_rounded,
                  colors: const [Color(0xFF8A63D2), Color(0xFF5A2E98)],
                  onTap: () => context.read<NavigationProvider>().setIndex(2),
                ),
                _QuickTile(
                  title: 'Кітапхана',
                  icon: Icons.menu_book_outlined,
                  colors: const [Color(0xFFC96BFF), Color(0xFF8A63D2)],
                  onTap: () => context.read<NavigationProvider>().setIndex(3),
                ),
                _QuickTile(
                  title: 'Күнделік',
                  icon: Icons.edit_note_outlined,
                  colors: const [Color(0xFFA877FF), Color(0xFF5A2E98)],
                  onTap: () => Navigator.pushNamed(context, '/mood'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Сіздің ілгерілеуіңіз',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProgressRow(
                    label: 'Осы аптадағы жазбалар',
                    value: '$entriesCount/7',
                    progress: weeklyGoalPercent,
                  ),
                  _ProgressRow(
                    label: 'Қазіргі қатар',
                    value: '$streakDays',
                    progress: (streakDays.clamp(0, 7) / 7).toDouble(),
                  ),
                  _ProgressRow(
                    label: 'Орташа көңіл күй',
                    value:
                        '${_summary?.weeklyAverage.toStringAsFixed(1) ?? '0.0'}/5',
                    progress:
                        ((_summary?.weeklyAverage ?? 0) / 5).clamp(0, 1).toDouble(),
                  ),
                ],
              ),
            ),
            SectionCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_border_rounded,
                    color: AppColors.primary,
                  ),
                ),
                title: const Text(
                  'Қолдау керек пе?',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Сұхбатқа жазыңыз немесе шұғыл көмекті ашыңыз'),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.mutedText,
                ),
                onTap: () => context.read<NavigationProvider>().setIndex(1),
              ),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Center(child: CircularProgressIndicator()),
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

    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.only(
                left: 22,
                right: 22,
                top: 22,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 22,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Өзін тексеру',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontFamily: null,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Дәл қазір не сезіп тұрғаныңызды қысқаша белгілеңіз.',
                    style: TextStyle(color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selfCheckEmotions.map((emotion) {
                      final selected = selectedEmotion == emotion;
                      return ChoiceChip(
                        label: Text(_emotionLabel(emotion)),
                        selected: selected,
                        onSelected: (_) =>
                            setModalState(() => selectedEmotion = emotion),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: bodyController,
                    label: 'Денеңізде не болып тұр?',
                    hintText: 'Мысалы: ауырлық, шаршау, кернеу',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: thoughtController,
                    label: 'Ойыңызда не айналып жүр?',
                    hintText: 'Қысқаша жазсаңыз болады',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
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
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop(true);
                                }
                              } catch (e) {
                                if (!mounted) return;
                                setModalState(() => saving = false);
                                AppToast.showError(this.context, e.toString());
                              }
                            },
                      child: Text(saving ? 'Сақталып жатыр...' : 'Сақтау'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    bodyController.dispose();
    thoughtController.dispose();

    if (saved == true && mounted) {
      AppToast.showSuccess(context, 'Өзін тексеру сақталды');
    }
  }

  String? _optionalText(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _emotionLabel(String emotion) {
    switch (emotion) {
      case 'calm':
        return 'Сабырлы';
      case 'anxious':
        return 'Мазасыз';
      case 'tired':
        return 'Шаршаңқы';
      case 'hopeful':
        return 'Үміт бар';
      case 'angry':
        return 'Ашулы';
      default:
        return emotion;
    }
  }
}

class _HomeMood {
  const _HomeMood(this.score, this.label, this.emoji);

  final int score;
  final String label;
  final String emoji;
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.card,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: const [AppShapes.cardShadow],
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
    );
  }
}

class _GradientMetric extends StatelessWidget {
  const _GradientMetric({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white70,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.title,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: colors.first,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            boxShadow: [
              BoxShadow(
                color: colors.last.withValues(alpha: 0.28),
                blurRadius: 22,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(icon, color: Colors.white, size: 28),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.value,
    required this.progress,
  });

  final String label;
  final String value;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: progress.clamp(0, 1),
              backgroundColor: AppColors.backgroundSoft,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
