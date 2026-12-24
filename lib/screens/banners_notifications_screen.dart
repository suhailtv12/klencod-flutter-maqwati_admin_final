import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/animated_admin_dropdown.dart';

/// شاشة إرسال الإشعارات الفورية وإدارة البانرات
class BannersNotificationsScreen extends StatefulWidget {
  const BannersNotificationsScreen({super.key});

  @override
  State<BannersNotificationsScreen> createState() =>
      _BannersNotificationsScreenState();
}

class _BannersNotificationsScreenState extends State<BannersNotificationsScreen> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _target = 'جميع العملاء';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'إرسال إشعار فوري للعملاء',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
                  ),
                  const SizedBox(height: 16),
                  AnimatedAdminDropdown<String>(
                    label: 'الفئة المستهدفة',
                    hint: 'اختر الفئة',
                    value: _target,
                    items: const ['جميع العملاء', 'عملاء عدن', 'عملاء صنعاء', 'عملاء تعز', 'جميع المناديب'],
                    itemLabel: (x) => x,
                    onChanged: (v) => setState(() => _target = v),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'عنوان الإشعار'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bodyCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'نص الإشعار أو كود الخصم'),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_titleCtrl.text.trim().isEmpty) return;
                      state.sendPushNotification(
                        target: _target,
                        title: _titleCtrl.text.trim(),
                        body: _bodyCtrl.text.trim(),
                      );
                      _titleCtrl.clear();
                      _bodyCtrl.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تسجيل الإشعار وإرساله بنجاح'),
                          backgroundColor: AdminColors.emerald,
                        ),
                      );
                    },
                    icon: const Icon(Icons.campaign_rounded),
                    label: const Text('إرسال الإشعار الآن'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'سجل الإشعارات المرسلة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
                  ),
                  const SizedBox(height: 12),
                  if (state.pushLogs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'لم يتم إرسال أي إشعارات بعد.',
                          style: TextStyle(color: AdminColors.textSecondary),
                        ),
                      ),
                    )
                  else
                    ...state.pushLogs.map((log) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AdminColors.softMint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${log['title']} (${log['target']})', style: const TextStyle(fontWeight: FontWeight.w800)),
                              Text(log['body'] ?? '', style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                            ],
                          ),
                        )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
