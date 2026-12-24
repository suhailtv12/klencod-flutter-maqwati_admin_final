import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/admin_models.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';

class CouponsOffersScreen extends StatelessWidget {
  const CouponsOffersScreen({super.key});

  void _showAddCoupon(BuildContext context) {
    final codeCtrl = TextEditingController();
    final pctCtrl = TextEditingController(text: '10');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إنشاء كوبون خصم', style: TextStyle(fontWeight: FontWeight.w900)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'كود الخصم (مثال: ADEN15)')),
            const SizedBox(height: 10),
            TextField(controller: pctCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'نسبة الخصم %')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (codeCtrl.text.trim().isEmpty) return;
              context.read<AdminState>().addCoupon(
                    AdminCoupon(
                      id: 'cp_${DateTime.now().millisecondsSinceEpoch}',
                      code: codeCtrl.text.trim().toUpperCase(),
                      discountPercent: int.tryParse(pctCtrl.text) ?? 10,
                      usedCount: 0,
                      usageLimit: 300,
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('إنشاء'),
          ),
        ],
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
              const Text('إدارة الكوبونات والعروض الترويجية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ElevatedButton.icon(
                onPressed: () => _showAddCoupon(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('كوبون جديد'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: state.coupons.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final cp = state.coupons[index];
                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AdminColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AdminColors.softMint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          cp.code,
                          style: const TextStyle(fontWeight: FontWeight.w900, color: AdminColors.emerald, fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'خصم ${cp.discountPercent}%  •  الاستخدام: ${cp.usedCount} / ${cp.usageLimit}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Switch(
                        value: cp.isActive,
                        activeColor: AdminColors.emerald,
                        onChanged: (_) => state.toggleCoupon(cp.id),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
