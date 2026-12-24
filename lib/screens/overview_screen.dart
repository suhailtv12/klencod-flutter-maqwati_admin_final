import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/charts_panel.dart';
import '../widgets/kpi_card.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 900 ? 4 : 2;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.55,
                children: [
                  KpiCard(
                    title: 'إجمالي المبيعات اليوم',
                    value: formatYerAdmin(state.todayRevenue),
                    trend: '+14.2%',
                    icon: Icons.payments_rounded,
                  ),
                  KpiCard(
                    title: 'الطلبات النشطة الآن',
                    value: '${state.activeOrdersCount}',
                    trend: 'مباشر',
                    icon: Icons.local_shipping_rounded,
                    color: AdminColors.amber,
                    bgColor: AdminColors.amberSoft,
                  ),
                  KpiCard(
                    title: 'المناديب المتصلون',
                    value: '${state.onlineDriversCount} / ${state.drivers.length}',
                    trend: 'جاهز',
                    icon: Icons.delivery_dining_rounded,
                    color: AdminColors.freshGreen,
                  ),
                  KpiCard(
                    title: 'إجمالي العملاء المسجلين',
                    value: '${state.customers.length + 1240}',
                    trend: '+8.5%',
                    icon: Icons.people_alt_rounded,
                    color: AdminColors.info,
                    bgColor: AdminColors.infoSoft,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),

          // Charts Row
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 850) {
                return const Column(
                  children: [
                    SalesBarChartCard(),
                    SizedBox(height: 16),
                    OrderStatusDonutCard(),
                  ],
                );
              }
              return const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: SalesBarChartCard()),
                  SizedBox(width: 16),
                  Expanded(flex: 3, child: OrderStatusDonutCard()),
                ],
              );
            },
          ),
          const SizedBox(height: 22),

          // Latest Orders Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AdminColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'أحدث الطلبات الواردة',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
                    ),
                    TextButton(
                      onPressed: () => state.setSection(1),
                      child: const Text('عرض جميع الطلبات'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(AdminColors.softMint),
                    columns: const [
                      DataColumn(label: Text('رقم الطلب', style: TextStyle(fontWeight: FontWeight.w800))),
                      DataColumn(label: Text('العميل', style: TextStyle(fontWeight: FontWeight.w800))),
                      DataColumn(label: Text('المنطقة', style: TextStyle(fontWeight: FontWeight.w800))),
                      DataColumn(label: Text('المبلغ', style: TextStyle(fontWeight: FontWeight.w800))),
                      DataColumn(label: Text('المندوب', style: TextStyle(fontWeight: FontWeight.w800))),
                      DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.w800))),
                    ],
                    rows: state.orders.take(5).map((o) {
                      return DataRow(cells: [
                        DataCell(Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.w800))),
                        DataCell(Text(o.customerName)),
                        DataCell(Text(o.city)),
                        DataCell(Text(formatYerAdmin(o.total), style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.emerald))),
                        DataCell(Text(o.driverName)),
                        DataCell(_StatusPill(status: o.status)),
                      ]);
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg = AdminColors.softMint;
    Color fg = AdminColors.emerald;
    if (status == 'في الطريق') {
      bg = AdminColors.infoSoft;
      fg = AdminColors.info;
    } else if (status == 'قيد التجهيز' || status == 'قيد الانتظار') {
      bg = AdminColors.amberSoft;
      fg = AdminColors.amber;
    } else if (status == 'ملغي') {
      bg = AdminColors.dangerSoft;
      fg = AdminColors.danger;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}
