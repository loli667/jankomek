import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../models/resource_item.dart';
import '../../providers/auth_provider.dart';
import '../../services/library_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/section_card.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.bottomNav});

  final Widget? bottomNav;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _service = LibraryService();
  final _searchController = TextEditingController();
  final List<_LibraryMood> moods = const [
    _LibraryMood('мазасыздық', 'Мазасыздық'),
    _LibraryMood('күйзеліс', 'Күйзеліс'),
    _LibraryMood('қажу', 'Қажу'),
    _LibraryMood('ұйқы', 'Ұйқы'),
    _LibraryMood('зейін', 'Зейін'),
  ];

  _LibraryMood? _selectedMood;
  List<ResourceItemModel> _items = [];
  bool _loading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final items = await _service.fetchBooks(
        token,
        mood: _selectedMood?.query,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _items = items;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _items = [];
        _errorMessage = 'Материалдарды жүктеу мүмкін болмады.';
      });
      AppToast.showError(context, 'Материалдарды жүктеу мүмкін болмады');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = _items.where((item) {
      final query = _searchController.text.trim().toLowerCase();
      if (query.isEmpty) {
        return true;
      }
      return item.title.toLowerCase().contains(query) ||
          (item.author?.toLowerCase().contains(query) ?? false) ||
          (item.description?.toLowerCase().contains(query) ?? false);
    }).toList();

    return AppScaffold(
      bottomNavigationBar: widget.bottomNav,
      appBar: widget.bottomNav == null
          ? AppBar(title: const Text('Кітапхана'))
          : null,
      child: Column(
        children: [
          if (widget.bottomNav != null) ...[
            Text(
              'Кітапхана',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontFamily: null,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
          ],
          SectionCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Материал іздеу...',
                prefixIcon: Icon(Icons.search_rounded),
                border: InputBorder.none,
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: moods.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, index) {
                final mood = index == 0 ? null : moods[index - 1];
                final selected =
                    index == 0 ? _selectedMood == null : _selectedMood == mood;
                return ChoiceChip(
                  label: Text(mood?.label ?? 'Барлығы'),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedMood = mood);
                    _load();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? _LibraryInfoState(
                        icon: Icons.wifi_off_rounded,
                        message: _errorMessage!,
                        actionLabel: 'Қайта көру',
                        onAction: _load,
                      )
                    : filteredItems.isEmpty
                        ? _LibraryInfoState(
                            icon: Icons.menu_book_outlined,
                            message: 'Сұрауыңызға сай материал табылмады.',
                            actionLabel: 'Тазарту',
                            onAction: () {
                              _searchController.clear();
                              setState(() => _selectedMood = null);
                              _load();
                            },
                          )
                        : ListView.builder(
                            itemCount: filteredItems.length,
                            itemBuilder: (_, index) {
                              final item = filteredItems[index];
                              return SectionCard(
                                padding: const EdgeInsets.all(0),
                                child: InkWell(
                                  borderRadius:
                                      BorderRadius.circular(AppShapes.cardRadius),
                                  onTap: () => _openLink(item.url),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            const BorderRadius.horizontal(
                                          left: Radius.circular(
                                            AppShapes.cardRadius,
                                          ),
                                        ),
                                        child: item.coverUrl != null
                                            ? Image.network(
                                                item.coverUrl!,
                                                width: 108,
                                                height: 126,
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                width: 108,
                                                height: 126,
                                                color: AppColors.backgroundSoft,
                                                child: const Icon(
                                                  Icons.menu_book_outlined,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                spacing: 6,
                                                runSpacing: 6,
                                                children: item.emotionTags
                                                    .take(2)
                                                    .map(
                                                      (tag) => Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                          horizontal: 10,
                                                          vertical: 6,
                                                        ),
                                                        decoration: BoxDecoration(
                                                          color: AppColors.primary
                                                              .withValues(
                                                            alpha: 0.08,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                            999,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          tag,
                                                          style: const TextStyle(
                                                            color: AppColors.primary,
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                item.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 18,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                item.author ?? 'Авторы көрсетілмеген',
                                                style: const TextStyle(
                                                  color: AppColors.secondaryText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }

    if (!mounted) {
      return;
    }

    AppToast.showError(context, 'Сілтемені ашу мүмкін болмады');
  }
}

class _LibraryMood {
  const _LibraryMood(this.query, this.label);

  final String query;
  final String label;
}

class _LibraryInfoState extends StatelessWidget {
  const _LibraryInfoState({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: AppColors.mutedText),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onAction,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
