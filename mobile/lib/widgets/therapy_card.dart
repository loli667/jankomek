import 'package:flutter/material.dart';

import '../core/app_copy.dart';
import '../core/theme.dart';
import '../models/therapy.dart';

class TherapyCard extends StatelessWidget {
  const TherapyCard({super.key, required this.practice});

  final TherapyModel practice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppShapes.cardRadius - 2),
        border: Border.all(color: AppColors.border),
        boxShadow: const [AppShapes.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.backgroundSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              AppCopy.therapyCategoryLabel(practice.category).toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            practice.title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            practice.description,
            style: const TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.timer_outlined,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                '${practice.durationMinutes} минут',
                style: const TextStyle(color: AppColors.secondaryText),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Қадамдар: ${practice.steps}',
            style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}
