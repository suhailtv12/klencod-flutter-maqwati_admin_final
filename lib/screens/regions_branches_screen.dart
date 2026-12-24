import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';

class RegionsBranchesScreen extends StatelessWidget {
  const RegionsBranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final regions = context.watch<AdminState>().regions;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 420,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.9,
        ),
        itemCount: regions.length,
        itemBuilder: (context, index) {
          final r = regions[index];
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(r.city, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.deepForest)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AdminColors.softMint, borderRadius: BorderRadius.circular(20)),
                      child: const Text('نشط', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AdminColors.emerald)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('المديريات: ${r.districts}', style: const TextStyle(fontSize: 12.5, color: AdminColors.textSecondary)),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('رسوم التوصيل: ${formatYerAdmin(r.deliveryFee)}', style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.emerald)),
                    Text('متوسط الوقت: ${r.avgMinutes} دقيقة', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
