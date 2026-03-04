import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/therapy.dart';
import '../../providers/auth_provider.dart';
import '../../services/therapy_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/section_card.dart';
import 'therapy_practice_screen.dart';

class TherapyScreen extends StatefulWidget {
  const TherapyScreen({super.key, this.bottomNav});

  final Widget? bottomNav;

  @override
  State<TherapyScreen> createState() => _TherapyScreenState();
}

class _TherapyScreenState extends State<TherapyScreen> {
  final _service = TherapyService();
  List<TherapyModel> _recommended = [];
  List<TherapyModel> _all = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      return;
    }
    setState(() => _loading = true);
    try {
      final all = await _service.fetchPractices(token);
      final recommendations = await _service.recommend(token, 3);
      if (!mounted) {
        return;
      }
      setState(() {
        _all = all;
        _recommended = recommendations;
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

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomNavigationBar: widget.bottomNav,
      appBar: widget.bottomNav == null
          ? AppBar(title: const Text('Тәжірибелер'))
          : null,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                if (widget.bottomNav != null) ...[
                  Text(
                    'Тәжірибелер',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontFamily: null,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Өзіңізге сай тыныштандыру тәжірибесін таңдаңыз',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                if (_recommended.isNotEmpty)
                  GradientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Бүгінгі ұсыныс',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _recommended.first.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 28,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _recommended.first.description,
                          style: const TextStyle(
                            color: Colors.white70,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                          ),
                          onPressed: () => _openPractice(_recommended.first),
                          child: const Text('Тәжірибені бастау'),
                        ),
                      ],
                    ),
                  ),
                ..._all.map((practice) => _PracticeCard(
                      practice: practice,
                      onOpen: () => _openPractice(practice),
                    )),
              ],
            ),
    );
  }

  void _openPractice(TherapyModel practice) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TherapyPracticeScreen(practice: practice),
      ),
    );
  }
}

class _PracticeCard extends StatelessWidget {
  const _PracticeCard({
    required this.practice,
    required this.onOpen,
  });

  final TherapyModel practice;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(0),
      child: Row(
        children: [
          Container(
            width: 104,
            height: 132,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _colorsForCategory(practice.category),
              ),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(AppShapes.cardRadius),
              ),
            ),
            child: Icon(
              _iconForCategory(practice.category),
              color: Colors.white,
              size: 34,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    practice.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _labelForCategory(practice.category),
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${practice.durationMinutes} мин',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onOpen,
                      child: const Text('Ашу'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _colorsForCategory(String category) {
    switch (category) {
      case 'breathing':
        return const [Color(0xFF43B4FF), Color(0xFF2F83FF)];
      case 'grounding':
        return const [Color(0xFFB07CFF), Color(0xFF7D5AF5)];
      case 'sleep':
        return const [Color(0xFF6B5CFF), Color(0xFF4A3BCF)];
      case 'self-support':
        return const [Color(0xFFFF6CAA), Color(0xFFFF4B87)];
      case 'connection':
        return const [Color(0xFFFFB347), Color(0xFFFF8D2E)];
      default:
        return const [AppColors.secondary, AppColors.primary];
    }
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'breathing':
        return Icons.air_rounded;
      case 'grounding':
        return Icons.self_improvement_outlined;
      case 'sleep':
        return Icons.nightlight_round;
      case 'self-support':
        return Icons.favorite_border;
      case 'connection':
        return Icons.music_note_rounded;
      default:
        return Icons.psychology_alt_outlined;
    }
  }

  String _labelForCategory(String category) {
    switch (category) {
      case 'breathing':
        return 'Тыныс';
      case 'grounding':
        return 'Зейін жинау';
      case 'sleep':
        return 'Ұйқы';
      case 'self-support':
        return 'Өзіңізді қолдау';
      case 'connection':
        return 'Дыбыстар';
      default:
        return 'Тәжірибе';
    }
  }
}
