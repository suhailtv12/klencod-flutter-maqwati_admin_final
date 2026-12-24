import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/admin_models.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';

class ProductsManagementScreen extends StatelessWidget {
  const ProductsManagementScreen({super.key});

  void _showAddProductDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final originCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '4500');
    final stockCtrl = TextEditingController(text: '25');
    String category = 'فاخر';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('إضافة صنف جديد', style: TextStyle(fontWeight: FontWeight.w900)),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الصنف')),
                const SizedBox(height: 10),
                TextField(controller: originCtrl, decoration: const InputDecoration(labelText: 'المصدر / المنطقة')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'الفئة'),
                  items: const ['فاخر', 'مميز', 'عادي']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => category = v ?? 'فاخر'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'السعر (ر.ي)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'المخزون'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                context.read<AdminState>().addProduct(
                      AdminProduct(
                        id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                        name: nameCtrl.text.trim(),
                        category: category,
                        origin: originCtrl.text.trim().isEmpty ? 'اليمن' : originCtrl.text.trim(),
                        price: double.tryParse(priceCtrl.text) ?? 4000,
                        stock: int.tryParse(stockCtrl.text) ?? 20,
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('حفظ الصنف'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'إجمالي الأصناف: ${state.products.length}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AdminColors.deepForest),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddProductDialog(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة صنف جديد'),
              ),
            ],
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
                    DataColumn(label: Text('الصنف', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('الفئة', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('المصدر', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('السعر', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('المخزون', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('المبيعات', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.w800))),
                    DataColumn(label: Text('إجراءات', style: TextStyle(fontWeight: FontWeight.w800))),
                  ],
                  rows: state.products.map((p) {
                    return DataRow(cells: [
                      DataCell(Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800))),
                      DataCell(Text(p.category)),
                      DataCell(Text(p.origin)),
                      DataCell(Text(formatYerAdmin(p.price), style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.emerald))),
                      DataCell(Text('${p.stock}')),
                      DataCell(Text('${p.salesCount}')),
                      DataCell(
                        Switch(
                          value: p.isAvailable,
                          activeColor: AdminColors.emerald,
                          onChanged: (_) => state.toggleProductAvailability(p.id),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.danger),
                          onPressed: () => state.deleteProduct(p.id),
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
