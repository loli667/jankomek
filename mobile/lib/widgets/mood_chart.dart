import 'package:flutter/material.dart';

import '../core/app_copy.dart';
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
          'График көрсету үшін дерек әлі жоқ',
          style: TextStyle(color: AppColors.mutedText),
        ),
      );
    }

    final data = entries.take(7).toList().reversed.toList();
    final labels = data
        .map(
          (entry) => AppCopy.weekdayLabel(entry.entryDate.weekday),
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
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
      final linePath = Path();
      final fillPath = Path();
      for (int i = 0; i < values.length; i++) {
        final x = (chartWidth / (values.length - 1)) * i;
        final normalized = (values[i] / 5).clamp(0, 1);
        final y = chartHeight - normalized * chartHeight;
        final point = Offset(x, y);
        points.add(point);
        if (i == 0) {
          linePath.moveTo(x, y);
          fillPath.moveTo(x, chartHeight);
          fillPath.lineTo(x, y);
        } else {
          linePath.lineTo(x, y);
          fillPath.lineTo(x, y);
        }
      }
      fillPath.lineTo(chartWidth, chartHeight);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x4D9A7AE5),
            Color(0x009A7AE5),
          ],
        ).createShader(Rect.fromLTWH(0, 0, chartWidth, chartHeight))
        ..style = PaintingStyle.fill;
      canvas.drawPath(fillPath, fillPaint);

      final linePaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(linePath, linePaint);
    }

    for (final point in points) {
      final outerPaint = Paint()
        ..color = AppColors.accent.withValues(alpha: 0.28)
        ..style = PaintingStyle.fill;
      final innerPaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.fill;
      canvas.drawCircle(point, 8, outerPaint);
      canvas.drawCircle(point, 4.8, innerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
