import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';

class AppBrandingScreen extends StatefulWidget {
  const AppBrandingScreen({super.key});

  @override
  State<AppBrandingScreen> createState() => _AppBrandingScreenState();
}

class _AppBrandingScreenState extends State<AppBrandingScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _taglineCtrl;
  late final TextEditingController _logoCtrl;
  late final TextEditingController _bannerCtrl;
  late final TextEditingController _colorCtrl;
  late final TextEditingController _supportCtrl;
  late final TextEditingController _announceCtrl;

  static const List<String> _presetColors = [
    '#0B7A3E',
    '#189C46',
    '#074F28',
    '#1B5E20',
    '#00695C',
    '#2E7D32',
  ];

  @override
  void initState() {
    super.initState();
    final st = context.read<AdminState>();
    _nameCtrl = TextEditingController(text: st.appName);
    _taglineCtrl = TextEditingController(text: st.appTagline);
    _logoCtrl = TextEditingController(text: st.logoUrl);
    _bannerCtrl = TextEditingController(text: st.heroBannerUrl);
    _colorCtrl = TextEditingController(text: st.primaryColorHex);
    _supportCtrl = TextEditingController(text: st.supportWhatsapp);
    _announceCtrl = TextEditingController(text: st.announcementText);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _taglineCtrl.dispose();
    _logoCtrl.dispose();
    _bannerCtrl.dispose();
    _colorCtrl.dispose();
    _supportCtrl.dispose();
    _announceCtrl.dispose();
    super.dispose();
  }

  Color _parseHex(String hex) {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final value = int.tryParse('FF$clean', radix: 16);
      if (value != null) return Color(value);
    }
    return AdminColors.emerald;
  }

  @override
  Widget build(BuildContext context) {
    final previewColor = _parseHex(_colorCtrl.text);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 860),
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
              'التحكم في هوية التطبيق والشعار',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: AdminColors.deepForest,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'عدّل شعار رأس الصفحة، اسم التطبيق، الألوان، البانر، ونص الإعلان العلوي مباشرةً — وتُحفظ التعديلات في Supabase.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 18),

            // Live Header Preview
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: previewColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _logoCtrl.text.trim().isNotEmpty
                        ? Image.network(
                            _logoCtrl.text.trim(),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.eco_rounded,
                              color: previewColor,
                              size: 28,
                            ),
                          )
                        : Icon(
                            Icons.eco_rounded,
                            color: previewColor,
                            size: 28,
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nameCtrl.text.trim().isEmpty
                              ? 'مقوتي'
                              : _nameCtrl.text.trim(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          _taglineCtrl.text.trim().isEmpty
                              ? 'توصيل سريع .. من عندنا إليكم ..'
                              : _taglineCtrl.text.trim(),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'معاينة رأس الصفحة',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            TextField(
              controller: _nameCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'اسم التطبيق في رأس الصفحة',
                hintText: 'مقوتي',
                prefixIcon: Icon(Icons.title_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _taglineCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'الشعار اللفظي (Tagline)',
                hintText: 'توصيل سريع .. من عندنا إليكم ..',
                prefixIcon: Icon(Icons.short_text_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _logoCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'رابط شعار التطبيق (Logo URL - PNG/JPG)',
                hintText: 'https://example.com/logo.png',
                prefixIcon: Icon(Icons.image_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bannerCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'رابط البانر الرئيسي داخل التطبيق (Banner URL)',
                hintText: 'https://example.com/banner.jpg',
                prefixIcon: Icon(Icons.panorama_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _announceCtrl,
              decoration: const InputDecoration(
                labelText: 'نص شريط الإعلان / الترحيب أعلى التطبيق',
                hintText: 'مثال: توصيل مجاني للطلبات فوق 10,000 ريال',
                prefixIcon: Icon(Icons.campaign_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _supportCtrl,
              decoration: const InputDecoration(
                labelText: 'رقم واتساب الدعم الفني',
                hintText: '+967770000000',
                prefixIcon: Icon(Icons.support_agent_rounded),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'اللون الرئيسي للتطبيق',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _presetColors.map((hex) {
                final c = _parseHex(hex);
                final selected =
                    _colorCtrl.text.trim().toUpperCase() == hex.toUpperCase();
                return InkWell(
                  onTap: () => setState(() => _colorCtrl.text = hex),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? AdminColors.deepForest : Colors.white,
                        width: selected ? 3 : 1.5,
                      ),
                    ),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _colorCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'كود اللون الرئيسي (HEX)',
                hintText: '#0B7A3E',
                prefixIcon: Icon(Icons.color_lens_rounded),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                context.read<AdminState>().updateBrandingSettings(
                      name: _nameCtrl.text.trim(),
                      tagline: _taglineCtrl.text.trim(),
                      logo: _logoCtrl.text.trim(),
                      banner: _bannerCtrl.text.trim(),
                      colorHex: _colorCtrl.text.trim(),
                      supportPhone: _supportCtrl.text.trim(),
                      announcement: _announceCtrl.text.trim(),
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم حفظ هوية التطبيق والشعار ومزامنتها مع Supabase'),
                    backgroundColor: AdminColors.emerald,
                  ),
                );
              },
              icon: const Icon(Icons.save_rounded),
              label: const Text('حفظ هوية التطبيق والشعار'),
            ),
          ],
        ),
      ),
    );
  }
}
