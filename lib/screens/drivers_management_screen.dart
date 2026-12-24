import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/admin_models.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';

class DriversManagementScreen extends StatelessWidget {
  const DriversManagementScreen({super.key});

  void _showAddDriverDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '+967 ');
    final cityCtrl = TextEditingController(text: 'عدن');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة مندوب توصيل', style: TextStyle(fontWeight: FontWeight.w900)),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم المندوب')),
              const SizedBox(height: 10),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
              const SizedBox(height: 10),
              TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'المدينة')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              context.read<AdminState>().addDriver(
                    AdminDriver(
                      id: 'd_${DateTime.now().millisecondsSinceEpoch}',
                      name: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      city: cityCtrl.text.trim(),
                      vehicle: 'دراجة نارية',
                      status: 'متصل',
                      rating: 5.0,
                      completedOrders: 0,
                      earnings: 0,
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('إضافة'),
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
              Text(
                'المناديب المسجلون: ${state.drivers.length}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AdminColors.deepForest),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddDriverDialog(context),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('إضافة مندوب'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 340,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.5,
              ),
              itemCount: state.drivers.length,
              itemBuilder: (context, index) {
                final d = state.drivers[index];
                final isOnline = d.status != 'غير متصل';
                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AdminColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 22,
                            backgroundColor: AdminColors.softMint,
                            child: Icon(Icons.delivery_dining_rounded, color: AdminColors.emerald),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                                Text('${d.city} • ${d.vehicle}', style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isOnline ? AdminColors.softMint : AdminColors.dangerSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              d.status,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isOnline ? AdminColors.emerald : AdminColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('⭐ ${d.rating}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text('${d.completedOrders} توصيلة', style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                          Text(formatYerAdmin(d.earnings), style: const TextStyle(fontWeight: FontWeight.w900, color: AdminColors.emerald)),
                        ],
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
