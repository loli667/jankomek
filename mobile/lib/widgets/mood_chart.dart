import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/mood.dart';

class MoodChart extends StatelessWidget {
  const MoodChart({super.key, required this.entries});

  final List<MoodEntryModel> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(
        child: Text(
          'Графикті салу үшін деректер жоқ',
          style: TextStyle(color: AppColors.mutedText),
        ),
      );
    }

    final data = entries.take(7).toList().reversed.toList();
    final labels = data
        .map(
          (entry) => _weekdayLabel(entry.entryDate.weekday),
        )
        .toList();
    final values = data.map((entry) => entry.moodScore.toDouble()).toList();

    return Column(
      children: [
        SizedBox(
          height: 200,
          width: double.infinity,
          child: CustomPaint(
            painter: _MoodChartPainter(values),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: labels
              .map(
                (label) => Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  String _weekdayLabel(int weekday) {
    const map = {
      DateTime.monday: 'Дс',
      DateTime.tuesday: 'Сс',
      DateTime.wednesday: 'Ср',
      DateTime.thursday: 'Бс',
      DateTime.friday: 'Жм',
      DateTime.saturday: 'Сн',
      DateTime.sunday: 'Жс',
    };
    return map[weekday] ?? '';
  }
}

class _MoodChartPainter extends CustomPainter {
  _MoodChartPainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final chartHeight = size.height - 16;
    final chartWidth = size.width;

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (int i = 0; i <= 5; i++) {
      final y = chartHeight - (chartHeight / 5) * i;
      canvas.drawLine(Offset(0, y), Offset(chartWidth, y), gridPaint);
    }

    final points = <Offset>[];
    if (values.length == 1) {
      final normalized = (values.first / 5).clamp(0, 1);
      final y = chartHeight - normalized * chartHeight;
      points.add(Offset(chartWidth / 2, y));
    } else {
      final path = Path();
      for (int i = 0; i < values.length; i++) {
        final x = (chartWidth / (values.length - 1)) * i;
        final normalized = (values[i] / 5).clamp(0, 1);
        final y = chartHeight - normalized * chartHeight;
        final point = Offset(x, y);
        points.add(point);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }

      final linePaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, linePaint);
    }

    for (final point in points) {
      final outerPaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.2)
        ..style = PaintingStyle.fill;
      final innerPaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.fill;
      canvas.drawCircle(point, 8, outerPaint);
      canvas.drawCircle(point, 5, innerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
