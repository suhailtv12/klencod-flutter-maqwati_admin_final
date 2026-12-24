import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/admin_state.dart';
import 'screens/admin_login_screen.dart';
import 'screens/dashboard_shell.dart';
import 'theme/admin_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaqwatiAdminWebApp());
}

class MaqwatiAdminWebApp extends StatelessWidget {
  const MaqwatiAdminWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AdminState(),
      child: MaterialApp(
        title: 'مقوتي | لوحة التحكم - MAQWATI Admin',
        debugShowCheckedModeBanner: false,
        theme: AdminTheme.theme,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: Consumer<AdminState>(
          builder: (_, state, __) =>
              state.isLoggedIn ? const DashboardShell() : const AdminLoginScreen(),
        ),
      ),
    );
  }
}