import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../services/analytics_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.bottomNav});

  final Widget? bottomNav;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _analytics = AnalyticsService();
  AnalyticsSummaryModel? _summary;
  bool _loading = false;
  bool _actionLoading = false;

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
      _summary = await _analytics.fetchMoodSummary(token);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  bool get _isAfterNine => DateTime.now().hour >= 21;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final authProvider = context.read<AuthProvider>();
    final average = _summary?.averageMood ?? 0;
    final notesCount = _summary?.trend.length ?? 0;

    return AppScaffold(
      bottomNavigationBar: widget.bottomNav,
      child: SingleChildScrollView(
        child: Column(
          children: [
            SectionCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          color: AppColors.primary.withValues(alpha: 0.18),
                        ),
                        child: Center(
                          child: Text(
                            (user?.fullName ?? 'J')[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.fullName ?? 'Анықталмаған пайдаланушы',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.mail_outline,
                                    size: 16, color: AppColors.mutedText),
                                const SizedBox(width: 6),
                                Text(
                                  user?.email ?? '-',
                                  style: const TextStyle(
                                      color: AppColors.mutedText),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _StatTile(
                          icon: Icons.cake_outlined,
                          label: 'Жасы',
                          value: user?.age?.toString() ?? '-'),
                      _StatTile(
                        icon: Icons.trending_up,
                        label: 'Орташа',
                        value: average == 0
                            ? '-'
                            : '${average.toStringAsFixed(1)}/5',
                      ),
                      _StatTile(
                          icon: Icons.description_outlined,
                          label: 'Жазбалар',
                          value: '$notesCount'),
                    ],
                  ),
                ],
              ),
            ),
            SectionCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Жақын байланыс',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 12),
                  if (user?.emergencyPhone != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user!.emergencyPhone!,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Кризистік жағдайда бір батырмамен хабарласыңыз.',
                          style: TextStyle(color: AppColors.mutedText),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () =>
                                    _callNumber(user.emergencyPhone!),
                                icon: const Icon(Icons.phone),
                                label: const Text('Қоңырау шалу'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _actionLoading
                                    ? null
                                    : () =>
                                        _showEditProfileDialog(authProvider),
                                child: const Text('Өңдеу'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Жақыныңыздың байланыс нөмірін қосыңыз. «Маған қазір қиын» режимінде бірден хабарласа аласыз.',
                          style: TextStyle(color: AppColors.mutedText),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _actionLoading
                              ? null
                              : () => _showEditProfileDialog(authProvider),
                          child: const Text('Нөмір қосу'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            SectionCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.auto_awesome,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Text('AI қорытындысы',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const Center(child: CircularProgressIndicator())
                  else if (_isAfterNine)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0x0F20214F),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _summary?.aiSummary ?? 'Деректер әлі жиналған жоқ.',
                        style: const TextStyle(
                            color: AppColors.secondaryText, height: 1.5),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.warningBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.transparent),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                              '⏰ Күнделікті қорытынды 21:00-де жаңартылады',
                              style: TextStyle(color: AppColors.warningText)),
                          const SizedBox(height: 6),
                          Text(
                            '${(21 - DateTime.now().hour).clamp(0, 21)} сағат қалды',
                            style: const TextStyle(
                                color: AppColors.warningText, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SectionCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Апталық прогресс',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 16),
                  _ProgressTile(
                    title: 'Көңіл-күй тұрақтылығы',
                    valueLabel: '${(average / 5 * 100).round()}%',
                    progress: (average / 5).clamp(0, 1),
                  ),
                  const SizedBox(height: 12),
                  const _ProgressTile(
                      title: 'Практикалар орындалды',
                      valueLabel: '12/15',
                      progress: 0.8),
                  const SizedBox(height: 12),
                  const _ProgressTile(
                      title: 'AI чатпен әрекет',
                      valueLabel: '7 рет',
                      progress: 0.7),
                ],
              ),
            ),
            SectionCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Әрекеттер',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 14),
                  _ActionButton(
                    icon: Icons.edit_outlined,
                    label: 'Профильді өңдеу',
                    color: AppColors.primary,
                    background: const Color(0x0F20214F),
                    onTap: _actionLoading
                        ? null
                        : () => _showEditProfileDialog(authProvider),
                  ),
                  const SizedBox(height: 10),
                  _ActionButton(
                    icon: Icons.lock_outline,
                    label: 'Құпиясөзді өзгерту',
                    color: AppColors.primary,
                    background: const Color(0x0F20214F),
                    onTap: () => _showChangePasswordDialog(authProvider),
                  ),
                  const SizedBox(height: 10),
                  _ActionButton(
                    icon: Icons.logout,
                    label: 'Шығу',
                    color: const Color(0xFFD94A4A),
                    background: const Color(0xFFFFF3F3),
                    onTap: () {
                      context.read<NavigationProvider>().setIndex(0);
                      authProvider.logout();
                    },
                  ),
                ],
              ),
            ),
            SectionCard(
              background: AppColors.warningBg,
              padding: const EdgeInsets.all(18),
              child: const Text(
                '🔒 Сіздің деректеріңіз қауіпсіз. Біз жеке ақпаратты үшінші тараптармен бөліспейміз.',
                style: TextStyle(color: AppColors.warningText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditProfileDialog(AuthProvider auth) async {
    final user = auth.user;
    final nameController = TextEditingController(text: user?.fullName ?? '');
    final ageController =
        TextEditingController(text: user?.age?.toString() ?? '');
    final phoneController =
        TextEditingController(text: user?.emergencyPhone ?? '');
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Профильді өңдеу'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Аты-жөні'),
              ),
              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Жасы'),
              ),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration:
                    const InputDecoration(labelText: 'Жедел байланыс нөмірі'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Болдырмау'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(context).pop();
                setState(() => _actionLoading = true);
                try {
                  final ageValue = int.tryParse(ageController.text);
                  await auth.updateProfile(
                    fullName: nameController.text.trim().isEmpty
                        ? null
                        : nameController.text.trim(),
                    age: ageValue,
                    emergencyPhone: phoneController.text.trim().isEmpty
                        ? null
                        : phoneController.text.trim(),
                  );
                  _load();
                } finally {
                  setState(() => _actionLoading = false);
                }
              },
              child: const Text('Сақтау'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showChangePasswordDialog(AuthProvider auth) async {
    final oldController = TextEditingController();
    final newController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Құпиясөзді өзгерту'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldController,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Ағымдағы құпиясөз'),
              ),
              TextField(
                controller: newController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Жаңа құпиясөз'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Болдырмау'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await auth.changePassword(
                  oldController.text,
                  newController.text,
                );
              },
              child: const Text('Сақтау'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _callNumber(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Қоңырау шалу мүмкін болмады')),
      );
    }
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0x0F20214F),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 6),
            Text(label,
                style:
                    const TextStyle(color: AppColors.mutedText, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}

class _ProgressTile extends StatelessWidget {
  const _ProgressTile({
    required this.title,
    required this.valueLabel,
    required this.progress,
  });

  final String title;
  final String valueLabel;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: AppColors.mutedText)),
            Text(valueLabel,
                style: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: progress,
            backgroundColor: const Color(0xFFE9E9F4),
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: color == const Color(0xFFD94A4A)
                        ? color
                        : AppColors.primary),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.mutedText),
          ],
        ),
      ),
    );
  }
}
