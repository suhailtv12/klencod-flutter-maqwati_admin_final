import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';

class AdminSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;

  const AdminSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.onLogout,
  });

  static const List items = [
    {'label': 'نظرة عامة', 'icon': Icons.dashboard_rounded},
    {'label': 'التتبع المباشر LIVE', 'icon': Icons.radar_rounded},
    {'label': 'إدارة الطلبات', 'icon': Icons.receipt_long_rounded},
    {'label': 'الأصناف والأقسام', 'icon': Icons.eco_rounded},
    {'label': 'إدارة المناديب', 'icon': Icons.delivery_dining_rounded},
    {'label': 'العملاء', 'icon': Icons.people_alt_rounded},
    {'label': 'المحفظة والمالية', 'icon': Icons.account_balance_wallet_rounded},
    {'label': 'أكواد الخصم والعروض', 'icon': Icons.local_offer_rounded},
    {'label': 'البانرات والإشعارات', 'icon': Icons.campaign_rounded},
    {'label': 'المناطق ورسوم التوصيل', 'icon': Icons.map_rounded},
    {'label': 'الربط والواتساب والإعدادات', 'icon': Icons.settings_rounded},
    {'label': 'هوية التطبيق والشعار', 'icon': Icons.palette_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();
    return Container(
      width: 266,
      color: AdminColors.deepForest,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: state.logoUrl.trim().isNotEmpty
                      ? Image.network(
                          state.logoUrl.trim(),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.eco_rounded,
                            color: AdminColors.emerald,
                            size: 28,
                          ),
                        )
                      : const Icon(
                          Icons.eco_rounded,
                          color: AdminColors.emerald,
                          size: 28,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.appName.trim().isEmpty ? 'مقوتي' : state.appName,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        'FULL CONTROL v2',
                        style: GoogleFonts.montserrat(
                          color: AdminColors.limeAccent,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final active = selectedIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Material(
                    color: active ? AdminColors.emerald : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onSelect(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              size: 19,
                              color: active ? Colors.white : Colors.white70,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                item['label'] as String,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                  color: active ? Colors.white : Colors.white.withOpacity(0.84),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          Padding(
            padding: const EdgeInsets.all(10),
            child: ListTile(
              onTap: onLogout,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              leading: const Icon(Icons.logout_rounded, color: Colors.white70, size: 20),
              title: const Text(
                'تسجيل الخروج',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
