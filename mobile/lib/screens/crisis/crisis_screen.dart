import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../models/crisis.dart';
import '../../providers/auth_provider.dart';
import '../../services/crisis_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/section_card.dart';

class CrisisScreen extends StatefulWidget {
  const CrisisScreen({super.key});

  @override
  State<CrisisScreen> createState() => _CrisisScreenState();
}

class _CrisisScreenState extends State<CrisisScreen> {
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
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, e.toString());
      }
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
        title: const Text('Шұғыл көмек'),
      ),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                GradientCard(
                  colors: const [
                    Color(0xFFFF4A68),
                    Color(0xFFD934A4),
                  ],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Сіз жалғыз емессіз. Біз көмектесуге дайынбыз',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        (_payload?.immediateSteps ?? [])
                            .take(2)
                            .join('\n'),
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Жедел көмек',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFamily: null,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 14),
                _ActionSupportCard(
                  title: 'Тыныс жаттығуы',
                  subtitle: 'Тез тыныштануға арналған қысқа жаттығу',
                  colors: const [Color(0xFF46B7FF), Color(0xFF1CA4E7)],
                  icon: Icons.air_rounded,
                  child: _BreathingTimer(
                    duration: _payload?.breathingDuration ?? 90,
                  ),
                ),
                _ActionSupportCard(
                  title: 'Қолдау мәтіні',
                  subtitle: 'Жақын адамға арналған хабарламаны көшіріңіз',
                  colors: const [Color(0xFFC96BFF), Color(0xFF8A63D2)],
                  icon: Icons.chat_bubble_outline_rounded,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                    onPressed: (_payload?.emergencyMessageTemplate.isNotEmpty ??
                            false)
                        ? () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: _payload!.emergencyMessageTemplate,
                              ),
                            );
                            if (!mounted) return;
                            AppToast.showSuccess(
                              context,
                              'Хабарлама көшірілді',
                            );
                          }
                        : null,
                    child: const Text('Мәтінді көшіру'),
                  ),
                ),
                _ActionSupportCard(
                  title: 'Қолдау сұхбаты',
                  subtitle: 'Дәл қазір жазыңыз',
                  colors: const [Color(0xFF2CCB74), Color(0xFF08B58E)],
                  icon: Icons.chat_outlined,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                    onPressed: () => Navigator.pushNamed(context, '/chat'),
                    child: const Text('Сұхбатты ашу'),
                  ),
                ),
                SectionCard(
                  background: const Color(0xFFFFFBEE),
                  borderColor: const Color(0xFFECCB74),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.favorite_border, color: Color(0xFFE39A00)),
                          SizedBox(width: 10),
                          Text(
                            'Сіз маңыздысыз',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Егер жағдайыңыз қатты қиындаса, төмендегі мамандарға хабарласыңыз. Сіздің өміріңіз маңызды.',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Сенім телефондары',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFamily: null,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 14),
                ...(_payload?.contacts ?? [])
                    .map((contact) => _ContactTile(contact: contact))
                    .toList(),
                if (user?.emergencyPhone != null)
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Жақын адаммен байланысу',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user!.emergencyPhone!,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => _callNumber(user.emergencyPhone!),
                          icon: const Icon(Icons.phone_rounded),
                          label: const Text('Қоңырау шалу'),
                        ),
                      ],
                    ),
                  ),
                if ((_payload?.groundingSteps.isNotEmpty ?? false))
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Мына қадамдарды орындаңыз',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._payload!.groundingSteps.map(
                          (step) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: AppColors.backgroundSoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    step,
                                    style: const TextStyle(
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _callNumber(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      AppToast.showError(context, 'Бұл құрылғыда қоңырау шалу қолжетімсіз');
    }
  }
}

class _ActionSupportCard extends StatelessWidget {
  const _ActionSupportCard({
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.icon,
    required this.child,
  });

  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      colors: colors,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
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
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _BreathingTimer extends StatefulWidget {
  const _BreathingTimer({required this.duration});

  final int duration;

  @override
  State<_BreathingTimer> createState() => _BreathingTimerState();
}

class _BreathingTimerState extends State<_BreathingTimer> {
  static const _phases = ['Дем алу', 'Кідіріс', 'Дем шығару'];
  static const _phaseDurations = [4, 4, 6];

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

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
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
          width: 130,
          height: 130,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: _timer != null ? _progress : 0,
                backgroundColor: Colors.white24,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 10,
              ),
              Center(
                child: Text(
                  '${_remaining}s',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _timer == null ? 'Бастау үшін басыңыз' : _phases[_phaseIndex],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white),
          ),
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
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            contact.name,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            contact.phone ?? 'Нөмір көрсетілмеген',
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            contact.description ?? 'Тәулік бойы жұмыс істейтін қолдау желісі',
            style: const TextStyle(
              color: AppColors.secondaryText,
              height: 1.45,
            ),
          ),
          if (contact.phone != null) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => launchUrl(Uri.parse('tel:${contact.phone}')),
              icon: const Icon(Icons.call_outlined),
              label: const Text('Қоңырау шалу'),
            ),
          ],
        ],
      ),
    );
  }
}
