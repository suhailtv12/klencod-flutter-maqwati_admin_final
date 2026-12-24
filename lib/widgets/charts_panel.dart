import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/admin_theme.dart';

class SalesBarChartCard extends StatelessWidget {
  const SalesBarChartCard({super.key});

  @override
  Widget build(BuildContext context) {
    final days = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
    final values = [0.58, 0.72, 0.65, 0.88, 0.95, 1.0, 0.82];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'المبيعات الأسبوعية (ر.ي)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
              ),
              Text(
                '+18.4% مقارنة بالأسبوع الماضي',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AdminColors.emerald),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(days.length, (i) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 34,
                      height: 150 * values[i],
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: i == 5
                              ? [AdminColors.limeAccent, AdminColors.emerald]
                              : [AdminColors.freshGreen, AdminColors.emerald],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      days[i],
                      style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary, fontWeight: FontWeight.w700),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderStatusDonutCard extends StatelessWidget {
  const OrderStatusDonutCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'توزيع حالات الطلبات',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
          ),
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              width: 150,
              height: 150,
              child: CustomPaint(
                painter: _DonutPainter(),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('1,284', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AdminColors.deepForest)),
                      Text('طلب هذا الشهر', style: TextStyle(fontSize: 10, color: AdminColors.textSecondary)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const _LegendRow(color: AdminColors.emerald, label: 'مكتمل', value: '62%'),
          const _LegendRow(color: AdminColors.limeAccent, label: 'في الطريق', value: '20%'),
          const _LegendRow(color: AdminColors.amber, label: 'قيد التجهيز', value: '12%'),
          const _LegendRow(color: AdminColors.danger, label: 'ملغي', value: '6%'),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendRow({required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AdminColors.deepForest)),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const strokeWidth = 22.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final segments = [
      (0.62, AdminColors.emerald),
      (0.20, AdminColors.limeAccent),
      (0.12, AdminColors.amber),
      (0.06, AdminColors.danger),
    ];

    double start = -math.pi / 2;
    for (final (pct, color) in segments) {
      final sweep = 2 * math.pi * pct;
      paint.color = color;
      canvas.drawArc(rect.deflate(strokeWidth / 2), start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
