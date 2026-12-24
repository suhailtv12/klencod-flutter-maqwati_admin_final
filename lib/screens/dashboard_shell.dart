import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/admin_topbar.dart';
import 'app_branding_screen.dart';
import 'banners_notifications_screen.dart';
import 'coupons_offers_screen.dart';
import 'customers_management_screen.dart';
import 'drivers_management_screen.dart';
import 'live_fleet_screen.dart';
import 'orders_management_screen.dart';
import 'overview_screen.dart';
import 'products_management_screen.dart';
import 'regions_branches_screen.dart';
import 'settings_screen.dart';
import 'wallet_finance_screen.dart';

class DashboardShell extends StatelessWidget {
  const DashboardShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();

    final titles = AdminSidebar.items.map((e) => e['label'] as String).toList();
    final screens = const [
      OverviewScreen(),
      LiveFleetScreen(),
      OrdersManagementScreen(),
      ProductsManagementScreen(),
      DriversManagementScreen(),
      CustomersManagementScreen(),
      WalletFinanceScreen(),
      CouponsOffersScreen(),
      BannersNotificationsScreen(),
      RegionsBranchesScreen(),
      SettingsScreen(),
      AppBrandingScreen(),
    ];

    return Scaffold(
      body: Row(
        children: [
          AdminSidebar(
            selectedIndex: state.selectedSection,
            onSelect: state.setSection,
            onLogout: state.logout,
          ),
          Expanded(
            child: Column(
              children: [
                AdminTopBar(
                  title: titles[state.selectedSection],
                  onSearch: state.setGlobalSearch,
                ),
                Expanded(
                  child: screens[state.selectedSection],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
