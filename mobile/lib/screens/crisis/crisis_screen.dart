import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/crisis_service.dart';
import '../../models/crisis.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';

class CrisisScreen extends StatefulWidget {
  const CrisisScreen({super.key});

  @override
  State<CrisisScreen> createState() => _CrisisScreenState();
}

class _CrisisScreenState extends State<CrisisScreen>
    with SingleTickerProviderStateMixin {
  final _service = CrisisService();
  CrisisPayloadModel? _payload;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    setState(() => _loading = true);
    try {
      _payload = await _service.fetchCrisisData(token);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return AppScaffold(
      appBar: AppBar(
        title: const Text('Кризистік режим'),
      ),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Демалыс 4-4-4',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        const Text(
                            '4 секунд дем алыңыз, 4 секунд ұстап тұрыңыз, 4 секунд шығарыңыз.'),
                        const SizedBox(height: 12),
                        _BreathingTimer(
                            duration: _payload?.breathingDuration ?? 90),
                      ],
                    ),
                  ),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Grounding 5-4-3-2-1',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        ...(_payload?.groundingSteps ?? []).map(
                          (step) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_outline,
                                    color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(child: Text(step)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (user?.emergencyPhone != null)
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Жақынға қоңырау шалу',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Text('Нөмір: ${user!.emergencyPhone}',
                              style:
                                  const TextStyle(color: AppColors.mutedText)),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () => _callNumber(user.emergencyPhone!),
                            icon: const Icon(Icons.phone),
                            label: const Text('Қоңырау шалу'),
                          ),
                        ],
                      ),
                    )
                  else
                    SectionCard(
                      background: AppColors.warningBg,
                      borderColor: Colors.transparent,
                      showShadow: false,
                      child: const Text(
                        'Жақыныңыздың нөмірін профильде қосыңыз – кризистік сәтте тез хабарласуға болады.',
                        style: TextStyle(color: AppColors.warningText),
                      ),
                    ),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Қолдау контактілері',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        ...(_payload?.contacts ?? [])
                            .map((contact) => _ContactTile(contact: contact))
                            .toList(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _callNumber(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Қоңырау шалу мүмкін емес')),
        );
      }
    }
  }
}

class _BreathingTimer extends StatefulWidget {
  const _BreathingTimer({required this.duration});

  final int duration;

  @override
  State<_BreathingTimer> createState() => _BreathingTimerState();
}

class _BreathingTimerState extends State<_BreathingTimer>
    with SingleTickerProviderStateMixin {
  static const _phases = ['Дем алыңыз', 'Ұстаңыз', 'Шығарыңыз'];
  static const _phaseDurations = [4, 4, 4];

  Timer? _timer;
  late int _remaining;
  int _phaseIndex = 0;
  int _phaseSecondsLeft = _phaseDurations.first;

  @override
  void initState() {
    super.initState();
    _reset(notify: false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _reset({bool notify = true}) {
    _timer?.cancel();
    _timer = null;
    _remaining = widget.duration;
    _phaseIndex = 0;
    _phaseSecondsLeft = _phaseDurations.first;
    if (notify && mounted) {
      setState(() {});
    }
  }

  void _toggleTimer() {
    if (_timer != null) {
      _reset();
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_remaining > 0) {
          _remaining--;
        }
        _phaseSecondsLeft--;
        if (_phaseSecondsLeft <= 0) {
          _phaseIndex = (_phaseIndex + 1) % _phases.length;
          _phaseSecondsLeft = _phaseDurations[_phaseIndex];
        }
        if (_remaining <= 0) {
          _reset();
        }
      });
    });
    setState(() {});
  }

  double get _progress => 1 - (_remaining / widget.duration);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: _timer != null ? _progress : 0,
                backgroundColor: AppColors.border,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
                strokeWidth: 10,
              ),
              Center(
                child: Text(
                  '${_remaining}s',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            _timer == null ? 'Дайын болғанда бастау' : _phases[_phaseIndex],
            key: ValueKey(_phases[_phaseIndex] + _remaining.toString()),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 4),
        if (_timer != null)
          Text(
            'Келесі фазаға ${_phaseSecondsLeft}s',
            style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _toggleTimer,
          child: Text(_timer != null ? 'Тоқтату' : 'Бастау'),
        ),
      ],
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.contact});

  final CrisisContactModel contact;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x0F20214F),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(contact.type == 'hotline' ? Icons.support_agent : Icons.people,
              color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                if (contact.description != null)
                  Text(contact.description!,
                      style: const TextStyle(color: AppColors.mutedText)),
              ],
            ),
          ),
          if (contact.phone != null)
            IconButton(
              icon: const Icon(Icons.phone),
              onPressed: () => launchUrl(Uri.parse('tel:${contact.phone}')),
            ),
        ],
      ),
    );
  }
}
