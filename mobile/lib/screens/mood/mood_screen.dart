import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/mood.dart';
import '../../providers/auth_provider.dart';
import '../../providers/mood_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/section_card.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  final List<_MoodChoice> _moodChoices = const [
    _MoodChoice(5, '😊', 'Өте жақсы'),
    _MoodChoice(4, '🙂', 'Жақсы'),
    _MoodChoice(3, '😐', 'Қалыпты'),
    _MoodChoice(2, '😔', 'Мұңды'),
    _MoodChoice(1, '😣', 'Ауыр'),
  ];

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
  Widget build(BuildContext context) {
    final provider = context.watch<MoodProvider>();
    final daysCount = provider.entries.length;

    return AppScaffold(
      appBar: AppBar(
        title: const Text('Көңіл күй күнделігі'),
      ),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Күн сайын күйіңізді белгілеп отырыңыз',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _openAddSheet,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Жазба қосу'),
            ),
          ),
          const SizedBox(height: 16),
          GradientCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$daysCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Белгіленген күн саны',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.calendar_month_outlined,
                  color: Colors.white70,
                  size: 40,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: provider.loading
                ? const Center(child: CircularProgressIndicator())
                : provider.entries.isEmpty
                    ? const _MoodEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 12),
                        itemCount: provider.entries.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (_, index) {
                          if (index == 0) {
                            return const _AdviceCard();
                          }

                          final entry = provider.entries[index - 1];
                          return _MoodEntryCard(entry: entry);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddSheet() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      return;
    }

    final noteController = TextEditingController();
    final helpfulController = TextEditingController();
    int? selectedMood;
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
                    'Жаңа жазба',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontFamily: null,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Көңіл күйді таңдап, қаласаңыз күніңіз туралы қысқаша жазыңыз.',
                    style: TextStyle(color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _moodChoices.map((choice) {
                      final selected = selectedMood == choice.score;
                      return ChoiceChip(
                        label: Text('${choice.emoji} ${choice.label}'),
                        selected: selected,
                        onSelected: (_) =>
                            setModalState(() => selectedMood = choice.score),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: noteController,
                    label: 'Күніңіз қалай өтті?',
                    hintText: 'Қысқаша жазсаңыз болады',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: helpfulController,
                    label: 'Не көмектесті?',
                    hintText: 'Мысалы: демалыс, серуен, музыка',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: selectedMood == null || saving
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              try {
                                await context.read<MoodProvider>().addEntry(
                                      token,
                                      selectedMood!,
                                      _optionalText(noteController.text),
                                      helpfulAction:
                                          _optionalText(helpfulController.text),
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

    noteController.dispose();
    helpfulController.dispose();

    if (saved == true && mounted) {
      AppToast.showSuccess(context, 'Жазба сақталды');
    }
  }

  String? _optionalText(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class _MoodChoice {
  const _MoodChoice(this.score, this.emoji, this.label);

  final int score;
  final String emoji;
  final String label;
}

class _MoodEmptyState extends StatelessWidget {
  const _MoodEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: AppColors.primary,
              size: 34,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Әзірге жазба жоқ',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Өзгерістерді байқау үшін алғашқы жазбаңызды қосыңыз.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.mutedText,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodEntryCard extends StatelessWidget {
  const _MoodEntryCard({required this.entry});

  final MoodEntryModel entry;

  @override
  Widget build(BuildContext context) {
    final mood = _moodMeta(entry.moodScore);

    return SectionCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: mood.color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    mood.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mood.label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(entry.createdAt),
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                _formatTime(entry.createdAt),
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (entry.note != null) ...[
            const SizedBox(height: 16),
            Text(
              entry.note!,
              style: const TextStyle(
                color: AppColors.secondaryText,
                height: 1.55,
              ),
            ),
          ],
          if (entry.helpfulAction != null) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    entry.helpfulAction!,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  _MoodMeta _moodMeta(int score) {
    switch (score) {
      case 5:
        return const _MoodMeta('😊', 'Өте жақсы', Color(0xFF2CCB74));
      case 4:
        return const _MoodMeta('🙂', 'Жақсы', Color(0xFF3F8CFF));
      case 3:
        return const _MoodMeta('😐', 'Қалыпты', Color(0xFFF0B400));
      case 2:
        return const _MoodMeta('😔', 'Мұңды', Color(0xFFFF8A00));
      default:
        return const _MoodMeta('😣', 'Ауыр', Color(0xFFFF5A6F));
    }
  }

  String _formatDate(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day.$month.${value.year}';
  }

  String _formatTime(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _MoodMeta {
  const _MoodMeta(this.emoji, this.label, this.color);

  final String emoji;
  final String label;
  final Color color;
}

class _AdviceCard extends StatelessWidget {
  const _AdviceCard();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      margin: EdgeInsets.zero,
      background: AppColors.backgroundSoft,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tips_and_updates_outlined, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Кеңес',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'Тіпті қысқа жазбаның өзі көңіл күйіңіздегі өзгерісті байқауға көмектеседі. Бір-екі сөйлем жеткілікті.',
            style: TextStyle(
              color: AppColors.secondaryText,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
