import 'package:flutter/material.dart';
import '../theme/admin_theme.dart';

class AdminTopBar extends StatelessWidget {
  final String title;
  final ValueChanged<String> onSearch;

  const AdminTopBar({
    super.key,
    required this.title,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AdminColors.border)),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AdminColors.deepForest,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 280,
            height: 40,
            child: TextField(
              onChanged: onSearch,
              decoration: InputDecoration(
                hintText: 'بحث برقم الطلب أو العميل...',
                hintStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AdminColors.emerald),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                fillColor: AdminColors.canvas,
              ),
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            onPressed: () {},
            icon: const Badge(
              label: Text('3'),
              child: Icon(Icons.notifications_none_rounded, color: AdminColors.deepForest),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AdminColors.softMint,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AdminColors.emerald,
                  child: Icon(Icons.person_rounded, size: 16, color: Colors.white),
                ),
                SizedBox(width: 8),
                Text(
                  'المدير العام',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AdminColors.deepForest),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
