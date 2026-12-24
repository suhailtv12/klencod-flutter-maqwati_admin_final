import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';

/// شاشة التتبع المباشر للأسطول والمناديب (LIVE Fleet Radar)
class LiveFleetScreen extends StatefulWidget {
  const LiveFleetScreen({super.key});

  @override
  State<LiveFleetScreen> createState() => _LiveFleetScreenState();
}

class _LiveFleetScreenState extends State<LiveFleetScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();
    final online = state.drivers.where((d) => d.status != 'غير متصل').toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Live Radar Map
          Expanded(
            flex: 7,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'خريطة البث المباشر للمناديب (LIVE GPS)',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: state.trackingWsUrl.isNotEmpty ? AdminColors.dangerSoft : AdminColors.softMint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          state.trackingWsUrl.isNotEmpty ? '● متصل بالبث الحي' : 'بانتظار رابط WebSocket',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: state.trackingWsUrl.isNotEmpty ? AdminColors.danger : AdminColors.emerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (_, __) => CustomPaint(
                          size: Size.infinite,
                          painter: _FleetRadarPainter(
                            pulse: _pulseCtrl.value,
                            driverCount: online.length,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 18),

          // Active Couriers Sidebar List
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المناديب النشطون (${online.length})',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: online.isEmpty
                        ? const Center(
                            child: Text(
                              'لا يوجد مناديب متصلون الآن.\nأضف المناديب من قسم إدارة المناديب.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AdminColors.textSecondary, height: 1.6),
                            ),
                          )
                        : ListView.separated(
                            itemCount: online.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final d = online[i];
                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AdminColors.softMint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(d.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                                    Text('${d.city} • ${d.status}', style: const TextStyle(fontSize: 11.5, color: AdminColors.emerald)),
                                  ],
                                ),
                              );
                            },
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
}

class _FleetRadarPainter extends CustomPainter {
  final double pulse;
  final int driverCount;
  _FleetRadarPainter({required this.pulse, required this.driverCount});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0A2E1B));
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = (size.shortestSide * 0.44).clamp(40.0, 260.0);

    final gridPaint = Paint()
      ..color = AdminColors.limeAccent.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final f in [0.25, 0.5, 0.75, 1.0]) {
      canvas.drawCircle(center, maxR * f, gridPaint);
    }

    canvas.drawCircle(
      center,
      maxR * pulse,
      Paint()
        ..color = AdminColors.limeAccent.withOpacity((1.0 - pulse) * 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    canvas.drawCircle(center, 7, Paint()..color = AdminColors.limeAccent);
    for (int i = 0; i < driverCount; i++) {
      final angle = (i * 2.1) + (pulse * 0.25);
      final r = maxR * (0.35 + ((i % 3) * 0.2));
      final pt = Offset(
        center.dx + r * (i.isEven ? 0.85 : -0.75),
        center.dy + r * (i % 3 == 0 ? -0.55 : 0.48),
      );
      canvas.drawCircle(pt, 9, Paint()..color = AdminColors.emerald);
      canvas.drawCircle(pt, 4, Paint()..color = Colors.white);
      final _ = angle;
    }
  }

  @override
  bool shouldRepaint(covariant _FleetRadarPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.driverCount != driverCount;
}
