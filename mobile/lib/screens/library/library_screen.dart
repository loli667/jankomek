import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/library_service.dart';
import '../../models/resource_item.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _service = LibraryService();
  final List<String> moods = [
    'тревога',
    'стресс',
    'выгорание',
    'ұйқы',
    'mindfulness'
  ];
  String? _selectedMood;
  List<ResourceItemModel> _items = [];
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
      _items = await _service.fetchBooks(token, mood: _selectedMood);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text('Библиотека'),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: moods.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, index) {
                final label = index == 0 ? 'Барлығы' : moods[index - 1];
                final selected =
                    index == 0 ? _selectedMood == null : _selectedMood == label;
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedMood = index == 0 ? null : label);
                    _load();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.menu_book_outlined,
                                size: 48, color: AppColors.mutedText),
                            const SizedBox(height: 12),
                            const Text(
                              'Таңдалған көңіл-күй бойынша кітап табылмады.',
                              style: TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                setState(() => _selectedMood = null);
                                _load();
                              },
                              child: const Text('Барлық ресурстарды көрсету'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _items.length,
                        itemBuilder: (_, index) {
                          final item = _items[index];
                          return SectionCard(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (item.coverUrl != null)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.network(
                                      item.coverUrl!,
                                      width: 64,
                                      height: 96,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                else
                                  Container(
                                    width: 64,
                                    height: 96,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      color: const Color(0xFFF0EEFF),
                                    ),
                                    child: const Icon(Icons.menu_book,
                                        color: Color(0xFF5F60FF)),
                                  ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          )),
                                      if (item.author != null)
                                        Text(item.author!,
                                            style: const TextStyle(
                                                color: AppColors.mutedText)),
                                      const SizedBox(height: 6),
                                      if (item.description != null)
                                        Text(
                                          item.description!,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: AppColors.mutedText),
                                        ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        children: item.emotionTags
                                            .map(
                                              (tag) => Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 4),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0x0F20214F),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(tag,
                                                    style: const TextStyle(
                                                        fontSize: 12)),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                      const SizedBox(height: 12),
                                      OutlinedButton(
                                        onPressed: () => _openLink(item.url),
                                        child: const Text('Оқу'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
    }
  }
}
