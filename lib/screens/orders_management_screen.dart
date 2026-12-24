import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';

class OrdersManagementScreen extends StatelessWidget {
  const OrdersManagementScreen({super.key});

  static const statuses = ['الكل', 'قيد الانتظار', 'قيد التجهيز', 'في الطريق', 'مكتمل', 'ملغي'];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();
    final orders = state.filteredOrders;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: statuses.map((s) {
              final selected = state.orderFilterStatus == s;
              return ChoiceChip(
                label: Text(s),
                selected: selected,
                onSelected: (_) => state.setOrderFilter(s),
                selectedColor: AdminColors.emerald,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AdminColors.deepForest,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Expanded(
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
                    DataColumn(label: Text('رقم الطلب', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('العميل', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('الأصناف', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('المدينة', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('الدفع', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('تعيين مندوب', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('تحديث الحالة', style: TextStyle(fontWeight: FontWeight.w800))),
                  ],
                  rows: orders.map((o) {
                    final List<String> driverNames = ['غير معين', ...state.drivers.map((d) => d.name)];
                    return DataRow(cells: [
                      DataCell(Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.w800))),
                      DataCell(Text('${o.customerName}\n${o.customerPhone}', style: const TextStyle(fontSize: 12))),
                      DataCell(Text(o.itemsSummary, style: const TextStyle(fontSize: 12))),
                      DataCell(Text(o.city)),
                      DataCell(Text(o.paymentMethod, style: const TextStyle(fontSize: 12))),
                      DataCell(Text(formatYerAdmin(o.total), style: const TextStyle(fontWeight: FontWeight.w900, color: AdminColors.emerald))),
                      DataCell(
                        DropdownButton<String>(
                          value: driverNames.contains(o.driverName) ? o.driverName : 'غير معين',
                          underline: const SizedBox.shrink(),
                          items: driverNames
                              .map((dn) => DropdownMenuItem<String>(value: dn, child: Text(dn, style: const TextStyle(fontSize: 12))))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) state.assignDriverToOrder(o.id, v);
                          },
                        ),
                      ),
                      DataCell(
                        DropdownButton<String>(
                          value: o.status,
                          underline: const SizedBox.shrink(),
                          items: statuses
                              .where((s) => s != 'الكل')
                              .map((s) => DropdownMenuItem<String>(value: s, child: Text(s, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) state.updateOrderStatus(o.id, v);
                          },
                        ),
                      ),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
