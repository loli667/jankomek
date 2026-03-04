import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/section_card.dart';

class PersonalizeScreen extends StatefulWidget {
  const PersonalizeScreen({super.key});

  @override
  State<PersonalizeScreen> createState() => _PersonalizeScreenState();
}

class _PersonalizeScreenState extends State<PersonalizeScreen> {
  final List<_ChoiceItem> _focusAreas = const [
    _ChoiceItem('stress', 'Күйзелісті азайту', Icons.cloud_outlined),
    _ChoiceItem('anxiety', 'Мазасыздықты жеңілдету', Icons.bolt_outlined),
    _ChoiceItem('motivation', 'Көңіл күйді жақсарту', Icons.favorite_border),
    _ChoiceItem(
      'self-esteem',
      'Зейінді күшейту',
      Icons.psychology_alt_outlined,
    ),
    _ChoiceItem('sleep', 'Ұйқыны жақсарту', Icons.nightlight_outlined),
    _ChoiceItem('loneliness', 'Көбірек тірек сезіну', Icons.groups_2_outlined),
  ];

  final List<_ChoiceItem> _goals = const [
    _ChoiceItem('feel_calmer', 'Жиірек тынышталғым келеді', Icons.spa_outlined),
    _ChoiceItem('sleep_better', 'Жақсырақ ұйықтағым келеді', Icons.bedtime_outlined),
    _ChoiceItem(
      'understand_triggers',
      'Триггерлерімді түсінгім келеді',
      Icons.track_changes_outlined,
    ),
    _ChoiceItem(
      'build_routine',
      'Пайдалы күн тәртібін құрғым келеді',
      Icons.calendar_today_outlined,
    ),
    _ChoiceItem('talk_openly', 'Өзім туралы ашығырақ айтқым келеді', Icons.chat_outlined),
  ];

  final List<_ChoiceItem> _times = const [
    _ChoiceItem('morning', 'Таңертең', Icons.wb_sunny_outlined),
    _ChoiceItem('afternoon', 'Күндіз', Icons.wb_cloudy_outlined),
    _ChoiceItem('evening', 'Кешке', Icons.nightlight_round),
  ];

  final TextEditingController _copingController = TextEditingController();
  final Set<String> _selectedFocus = {};
  final Set<String> _selectedGoals = {};
  String? _selectedTime;
  int _step = 0;

  @override
  void dispose() {
    _copingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return AppScaffold(
      appBar: AppBar(
        title: const Text('Жеке баптау'),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(2, (index) {
              final active = index <= _step;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index == 0 ? 8 : 0),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.secondary
                        : AppColors.mutedText.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 22),
          Expanded(
            child: SingleChildScrollView(
              child: _step == 0 ? _buildGoalsStep() : _buildPreferencesStep(),
            ),
          ),
          const SizedBox(height: 16),
          GradientButton(
            label: auth.loading
                ? 'Сақталып жатыр...'
                : _step == 0
                    ? 'Келесі'
                    : 'Аяқтау',
            onPressed: auth.loading ? null : _handlePrimaryAction,
          ),
          if (_step > 0) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => setState(() => _step = 0),
              child: const Text('Артқа'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGoalsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Сіздің мақсатыңыз',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: null,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Қай бағытты жақсартқыңыз келетінін таңдаңыз. Бірнеше нұсқаны белгілеуге болады.',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        ..._focusAreas.map(
          (item) => _SelectCard(
            item: item,
            selected: _selectedFocus.contains(item.value),
            onTap: () => _toggle(_selectedFocus, item.value, 3),
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Қазір сіз үшін не маңызды',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _goals.map((item) {
                  return FilterChip(
                    label: Text(item.label),
                    selected: _selectedGoals.contains(item.value),
                    onSelected: (_) => _toggle(_selectedGoals, item.value, 3),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreferencesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Сіздің ырғағыңыз',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: null,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Бұл еске салу уақытын және сізге сай тәжірибелерді таңдауға көмектеседі.',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        ..._times.map(
          (item) => _RadioCard(
            item: item,
            selected: _selectedTime == item.value,
            onTap: () => setState(() => _selectedTime = item.value),
          ),
        ),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Өзіңізді жақсырақ сезінуге не көмектеседі',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Мысалы: серуен, музыка, тыныс жаттығуы немесе жақын адаммен әңгіме.',
                style: TextStyle(
                  color: AppColors.mutedText,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _copingController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Серуен, музыка, тыныс жаттығуы',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _toggle(Set<String> target, String value, int limit) {
    setState(() {
      if (target.contains(value)) {
        target.remove(value);
      } else if (target.length < limit) {
        target.add(value);
      }
    });
  }

  Future<void> _handlePrimaryAction() async {
    if (_step == 0) {
      if (_selectedFocus.isEmpty) {
        AppToast.showError(context, 'Кемінде бір мақсатты таңдаңыз');
        return;
      }
      if (_selectedGoals.isEmpty) {
        AppToast.showError(context, 'Кемінде бір бағытты таңдаңыз');
        return;
      }
      setState(() => _step = 1);
      return;
    }

    if (_selectedTime == null) {
      AppToast.showError(context, 'Өзіңізге ыңғайлы уақытты таңдаңыз');
      return;
    }

    final copingStrategies = _copingController.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    try {
      await context.read<AuthProvider>().completeOnboarding(
            focusAreas: _selectedFocus.toList(),
            supportGoals: _selectedGoals.toList(),
            preferredCheckInTime: _selectedTime!,
            copingStrategies: copingStrategies,
          );
      if (!mounted) {
        return;
      }
      AppToast.showSuccess(context, 'Жеке жоспарыңыз дайын');
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    } catch (e) {
      if (!mounted) {
        return;
      }
      AppToast.showError(context, e.toString());
    }
  }
}

class _ChoiceItem {
  const _ChoiceItem(this.value, this.label, this.icon);

  final String value;
  final String label;
  final IconData icon;
}

class _SelectCard extends StatelessWidget {
  const _SelectCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _ChoiceItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : AppColors.backgroundSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(item.icon, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class _RadioCard extends StatelessWidget {
  const _RadioCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _ChoiceItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primary : AppColors.mutedText,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.value == 'morning'
                        ? 'Күнді жайлы бастау үшін'
                        : item.value == 'afternoon'
                            ? 'Күн ортасында өзіңізді қолдау үшін'
                            : 'Күнді тыныш аяқтау үшін',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
