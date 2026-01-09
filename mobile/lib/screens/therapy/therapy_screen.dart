import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/section_card.dart';
import 'therapy_practice_screen.dart';

class TherapyScreen extends StatelessWidget {
  const TherapyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final practices = TherapyPractice.samples();

    return AppScaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Терапия және практикалар'),
            Text(
              'Жанға жайлы жаттығулар жинағы',
              style: TextStyle(fontSize: 13, color: AppColors.mutedText),
            ),
          ],
        ),
      ),
      child: ListView.builder(
        itemCount: practices.length,
        itemBuilder: (_, index) {
          final practice = practices[index];
          return SectionCard(
            margin:
                EdgeInsets.only(bottom: index == practices.length - 1 ? 0 : 18),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0x1420214F),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(practice.icon, color: AppColors.primary),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        practice.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        practice.description,
                        style: const TextStyle(color: AppColors.mutedText),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            TherapyPracticeScreen(practice: practice),
                      ),
                    );
                  },
                  child: const Text('Бастау'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
