import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/kpi_card.dart';

class WalletFinanceScreen extends StatelessWidget {
  const WalletFinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();
    final totalWallets = state.customers.fold<double>(0, (s, c) => s + c.walletBalance);
    final commission = state.todayRevenue * (state.platformCommissionPercent / 100);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.1,
            children: [
              KpiCard(
                title: 'إجمالي أرصدة محافظ العملاء',
                value: formatYerAdmin(totalWallets),
                trend: 'نشط',
                icon: Icons.account_balance_wallet_rounded,
              ),
              KpiCard(
                title: 'عمولة المنصة اليوم (${state.platformCommissionPercent.round()}%)',
                value: formatYerAdmin(commission),
                trend: 'صافي',
                icon: Icons.trending_up_rounded,
                color: AdminColors.freshGreen,
              ),
              KpiCard(
                title: 'طلبات شحن معلقة',
                value: '${state.topUpRequests.where((t) => t.status == 'معلق').length}',
                trend: 'مراجعة',
                icon: Icons.pending_actions_rounded,
                color: AdminColors.amber,
                bgColor: AdminColors.amberSoft,
              ),
            ],
          ),
          const SizedBox(height: 22),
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
                const Text(
                  'طلبات شحن المحفظة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
                ),
                const SizedBox(height: 12),
                DataTable(
                  headingRowColor: WidgetStateProperty.all(AdminColors.softMint),
                  columns: const [
                    DataColumn(label: Text('العميل', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('طريقة التحويل', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('المبلغ', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('التاريخ', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('إجراء', style: TextStyle(fontWeight: FontWeight.w800))),
                  ],
                  rows: state.topUpRequests.map((t) {
                    return DataRow(cells: [
                      DataCell(Text(t.customerName, style: const TextStyle(fontWeight: FontWeight.w800))),
                      DataCell(Text(t.method)),
                      DataCell(Text(formatYerAdmin(t.amount), style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.emerald))),
                      DataCell(Text(t.date)),
                      DataCell(Text(t.status, style: const TextStyle(fontWeight: FontWeight.w700))),
                      DataCell(
                        t.status == 'معلق'
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ElevatedButton(
                                    onPressed: () => state.updateTopUpStatus(t.id, 'معتمد'),
                                    child: const Text('اعتماد'),
                                  ),
                                  const SizedBox(width: 6),
                                  TextButton(
                                    onPressed: () => state.updateTopUpStatus(t.id, 'مرفوض'),
                                    child: const Text('رفض', style: TextStyle(color: AdminColors.danger)),
                                  ),
                                ],
                              )
                            : const Text('تمت المراجعة', style: TextStyle(color: AdminColors.textSecondary, fontSize: 12)),
                      ),
                    ]);
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
