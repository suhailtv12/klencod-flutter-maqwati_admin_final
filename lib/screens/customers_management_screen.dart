import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';

class CustomersManagementScreen extends StatelessWidget {
  const CustomersManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AdminColors.border),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AdminColors.softMint),
            columns: const [
              DataColumn(label: Text('العميل', style: TextStyle(fontWeight: FontWeight.w800))),
              DataColumn(label: Text('رقم الهاتف', style: TextStyle(fontWeight: FontWeight.w800))),
              DataColumn(label: Text('المدينة', style: TextStyle(fontWeight: FontWeight.w800))),
              DataColumn(label: Text('عدد الطلبات', style: TextStyle(fontWeight: FontWeight.w800))),
              DataColumn(label: Text('رصيد المحفظة', style: TextStyle(fontWeight: FontWeight.w800))),
              DataColumn(label: Text('نقاط الولاء', style: TextStyle(fontWeight: FontWeight.w800))),
              DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.w800))),
            ],
            rows: state.customers.map((c) {
              return DataRow(cells: [
                DataCell(Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800))),
                DataCell(Text(c.phone, textDirection: TextDirection.ltr)),
                DataCell(Text(c.city)),
                DataCell(Text('${c.ordersCount}')),
                DataCell(Text(formatYerAdmin(c.walletBalance), style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.emerald))),
                DataCell(Text('${c.loyaltyPoints} نقطة')),
                DataCell(
                  TextButton(
                    onPressed: () => state.toggleCustomerBlock(c.id),
                    child: Text(
                      c.isBlocked ? 'محظور (رفع الحظر)' : 'نشط (حظر)',
                      style: TextStyle(
                        color: c.isBlocked ? AdminColors.danger : AdminColors.emerald,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }
}
