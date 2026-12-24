import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/animated_admin_dropdown.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _apiCtrl;
  late final TextEditingController _wsCtrl;
  late final TextEditingController _waUrlCtrl;
  late final TextEditingController _waTokenCtrl;

  @override
  void initState() {
    super.initState();
    final st = context.read<AdminState>();
    _apiCtrl = TextEditingController(text: st.apiBaseUrl);
    _wsCtrl = TextEditingController(text: st.trackingWsUrl);
    _waUrlCtrl = TextEditingController(text: st.whatsappApiUrl);
    _waTokenCtrl = TextEditingController(text: st.whatsappApiToken);
  }

  @override
  void dispose() {
    _apiCtrl.dispose();
    _wsCtrl.dispose();
    _waUrlCtrl.dispose();
    _waTokenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 820),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AdminColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'إعدادات الربط الحقيقي والواتساب (WhatsApp OTP & API)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _apiCtrl,
              decoration: const InputDecoration(
                labelText: 'رابط الخادم الرئيسي (Backend REST API URL)',
                hintText: 'https://api.maqwati.ye/v1',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _wsCtrl,
              decoration: const InputDecoration(
                labelText: 'رابط البث المباشر للمناديب (Live Tracking WebSocket URL)',
                hintText: 'wss://live.maqwati.ye/couriers',
              ),
            ),
            const SizedBox(height: 12),
            AnimatedAdminDropdown<String>(
              label: 'مزود إرسال رمز التحقق عبر واتساب',
              hint: 'اختر المزود',
              value: state.whatsappProvider,
              items: const ['ultramsg', 'meta_cloud', 'evolution_api', 'custom_webhook'],
              itemLabel: (p) {
                switch (p) {
                  case 'meta_cloud':
                    return 'Meta WhatsApp Cloud API';
                  case 'ultramsg':
                    return 'UltraMsg WhatsApp API';
                  case 'evolution_api':
                    return 'Evolution API';
                  default:
                    return 'Custom Webhook';
                }
              },
              onChanged: (v) => state.updateIntegrationSettings(waProvider: v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _waUrlCtrl,
              decoration: const InputDecoration(labelText: 'رابط WhatsApp API Endpoint'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _waTokenCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'مفتاح / توكن WhatsApp API'),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                state.updateIntegrationSettings(
                  apiUrl: _apiCtrl.text.trim(),
                  wsUrl: _wsCtrl.text.trim(),
                  waUrl: _waUrlCtrl.text.trim(),
                  waToken: _waTokenCtrl.text.trim(),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم حفظ إعدادات الربط وواتساب بنجاح'),
                    backgroundColor: AdminColors.emerald,
                  ),
                );
              },
              icon: const Icon(Icons.save_rounded),
              label: const Text('حفظ إعدادات الربط'),
            ),
            const SizedBox(height: 22),
            const Divider(color: AdminColors.border),
            const SizedBox(height: 10),
            SwitchListTile(
              title: const Text('التعيين التلقائي لأقرب مندوب', style: TextStyle(fontWeight: FontWeight.w800)),
              activeColor: AdminColors.emerald,
              value: state.autoAssignDriver,
              onChanged: (v) => state.updateSettings(autoAssign: v),
            ),
            SwitchListTile(
              title: const Text('وضع الصيانة المؤقت', style: TextStyle(fontWeight: FontWeight.w800)),
              activeColor: AdminColors.danger,
              value: state.maintenanceMode,
              onChanged: (v) => state.updateSettings(maintenance: v),
            ),
            const SizedBox(height: 8),
            Text('رسوم التوصيل الافتراضية: ${formatYerAdmin(state.defaultDeliveryFee)}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            Slider(
              value: state.defaultDeliveryFee,
              min: 500,
              max: 3000,
              divisions: 10,
              activeColor: AdminColors.emerald,
              onChanged: (v) => state.updateSettings(deliveryFee: v),
            ),
            Text('عمولة المنصة: ${state.platformCommissionPercent.round()}%',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            Slider(
              value: state.platformCommissionPercent,
              min: 5,
              max: 25,
              divisions: 20,
              activeColor: AdminColors.emerald,
              onChanged: (v) => state.updateSettings(commission: v),
            ),
          ],
        ),
      ),
    );
  }
}
