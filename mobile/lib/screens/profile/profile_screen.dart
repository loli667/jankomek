import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../services/analytics_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/gradient_card.dart';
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
    final authProvider = context.read<AuthProvider>();
    final entriesCount = _summary?.entriesCount ?? 0;
    final streakDays = _summary?.streakDays ?? 0;
    final average = _summary?.weeklyAverage.toStringAsFixed(1) ?? '0.0';

    return AppScaffold(
      bottomNavigationBar: widget.bottomNav,
      child: SingleChildScrollView(
        child: Column(
          children: [
            GradientCard(
              margin: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Парақша',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            (user?.fullName?.isNotEmpty ?? false)
                                ? user!.fullName!.characters.first.toUpperCase()
                                : 'J',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 30,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.fullName ?? 'Пайдаланушы',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              user?.email ?? '',
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _showEditProfileDialog,
                        icon: const Icon(Icons.edit_outlined, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: [
                _StatCard(
                  color: const Color(0xFF3DB7FF),
                  value: '$entriesCount',
                  label: 'Жазба',
                ),
                _StatCard(
                  color: const Color(0xFFD761FF),
                  value: '$streakDays',
                  label: 'Күн қатарынан',
                ),
                _StatCard(
                  color: const Color(0xFF19C98A),
                  value: average,
                  label: 'Орташа',
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Деректер мен қауіпсіздік',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _MenuTile(
                    icon: Icons.person_outline_rounded,
                    title: 'Парақшаны өңдеу',
                    subtitle: 'Аты-жөні, жасы және шұғыл байланыс',
                    onTap: _showEditProfileDialog,
                  ),
                  _MenuTile(
                    icon: Icons.lock_outline_rounded,
                    title: 'Құпиясөзді өзгерту',
                    subtitle: 'Тіркелгі құпиясөзін жаңарту',
                    onTap: () => _showChangePasswordDialog(authProvider),
                  ),
                  _MenuTile(
                    icon: Icons.download_outlined,
                    title: 'Деректерімді көшіру',
                    subtitle: 'Барлық деректі алмасу буферіне көшіру',
                    onTap: _actionLoading ? null : _exportData,
                  ),
                  _MenuTile(
                    icon: Icons.phone_in_talk_outlined,
                    title: 'Шұғыл байланыс',
                    subtitle: user?.emergencyPhone ?? 'Қосылмаған',
                    onTap: user?.emergencyPhone != null
                        ? () => _callNumber(user!.emergencyPhone!)
                        : _showEditProfileDialog,
                  ),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Қолдау',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _MenuTile(
                    icon: Icons.psychology_alt_outlined,
                    title: 'AI сұхбатты ашу',
                    subtitle: 'Жылдам әңгіме және қолдау',
                    onTap: () => context.read<NavigationProvider>().setIndex(1),
                  ),
                  _MenuTile(
                    icon: Icons.support_agent_outlined,
                    title: 'Шұғыл көмек',
                    subtitle: 'Байланыстар мен жедел әрекеттер',
                    onTap: () => Navigator.pushNamed(context, '/crisis'),
                  ),
                ],
              ),
            ),
            if (_summary != null)
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Апта қорытындысы',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _summary!.aiSummary,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              onPressed: _actionLoading ? null : _confirmDeleteAccount,
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Тіркелгіні өшіру'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                context.read<NavigationProvider>().setIndex(0);
                authProvider.logout();
              },
              child: const Text('Тіркелгіден шығу'),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditProfileDialog() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    final nameController = TextEditingController(text: user?.fullName ?? '');
    final ageController = TextEditingController(
      text: user?.age?.toString() ?? '',
    );
    final phoneController = TextEditingController(
      text: user?.emergencyPhone ?? '',
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Парақшаны өңдеу'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: nameController,
                  label: 'Аты-жөні',
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: ageController,
                  label: 'Жасы',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: phoneController,
                  label: 'Шұғыл байланыс',
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Бас тарту'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  await auth.updateProfile(
                    fullName: nameController.text.trim().isEmpty
                        ? null
                        : nameController.text.trim(),
                    age: int.tryParse(ageController.text.trim()),
                    emergencyPhone: phoneController.text.trim().isEmpty
                        ? null
                        : phoneController.text.trim(),
                  );
                  if (!mounted) return;
                  Navigator.of(dialogContext).pop();
                  AppToast.showSuccess(context, 'Парақша сақталды');
                } catch (e) {
                  if (!mounted) return;
                  AppToast.showError(context, e.toString());
                }
              },
              child: const Text('Сақтау'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    ageController.dispose();
    phoneController.dispose();
  }

  Future<void> _exportData() async {
    final auth = context.read<AuthProvider>();
    setState(() => _actionLoading = true);
    try {
      final export = await auth.exportMyData();
      final pretty = const JsonEncoder.withIndent('  ').convert(export);
      if (!mounted) return;
      await Clipboard.setData(ClipboardData(text: pretty));
      AppToast.showSuccess(context, 'Деректер көшірілді');
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(context, e.toString());
    } finally {
      if (mounted) {
        setState(() => _actionLoading = false);
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final auth = context.read<AuthProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Тіркелгіні өшіру керек пе?'),
          content: const Text(
            'Парақша, көңіл күй тарихы, чат және сақталған тәжірибе прогресі өшіріледі.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Бас тарту'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Өшіру'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() => _actionLoading = true);
    try {
      await auth.deleteAccount();
      if (!mounted) return;
      context.read<NavigationProvider>().setIndex(0);
      AppToast.showSuccess(context, 'Тіркелгі өшірілді');
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(context, e.toString());
    } finally {
      if (mounted) {
        setState(() => _actionLoading = false);
      }
    }
  }

  Future<void> _showChangePasswordDialog(AuthProvider auth) async {
    final oldController = TextEditingController();
    final newController = TextEditingController();
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Құпиясөзді өзгерту'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: oldController,
                label: 'Қазіргі құпиясөз',
                isPassword: true,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: newController,
                label: 'Жаңа құпиясөз',
                isPassword: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Бас тарту'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                try {
                  await auth.changePassword(
                    oldController.text,
                    newController.text,
                  );
                  if (!mounted) return;
                  AppToast.showSuccess(context, 'Құпиясөз жаңартылды');
                } catch (e) {
                  if (!mounted) return;
                  AppToast.showError(context, e.toString());
                }
              },
              child: const Text('Сақтау'),
            ),
          ],
        );
      },
    );
    oldController.dispose();
    newController.dispose();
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.color,
    required this.value,
    required this.label,
  });

  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [AppShapes.cardShadow],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppColors.mutedText,
          height: 1.35,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.mutedText,
      ),
    );
  }
}
