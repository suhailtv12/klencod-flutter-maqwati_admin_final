import 'package:flutter/material.dart';
import '../config/supabase_config.dart';
import '../models/admin_models.dart';
import '../services/supabase_admin_service.dart';

/// حالة لوحة التحكم الكاملة مربوطة مباشرة بقاعدة بيانات Supabase (بدون بيانات وهمية)
class AdminState extends ChangeNotifier {
  final SupabaseAdminService _db = SupabaseAdminService();

  int selectedSection = 0;
  String orderFilterStatus = 'الكل';
  String globalSearch = '';
  bool isLoggedIn = false;
  bool isSyncing = false;
  String? syncError;
  DateTime? lastSyncedAt;

  // Live API & WhatsApp Integration Settings
  String apiBaseUrl = SupabaseConfig.restUrl;
  String trackingWsUrl = '';
  String whatsappProvider = 'ultramsg';
  String whatsappApiUrl = '';
  String whatsappApiToken = '';
  double defaultDeliveryFee = 1000;
  double platformCommissionPercent = 12;
  bool autoAssignDriver = true;
  bool maintenanceMode = false;

  // App Branding & Header Identity Settings
  String appName = 'مقوتي';
  String appTagline = 'توصيل سريع .. من عندنا إليكم ..';
  String logoUrl = '';
  String heroBannerUrl = '';
  String primaryColorHex = '#0B7A3E';
  String supportWhatsapp = '+967770000000';
  String announcementText = '';

  // Collections synced live with Supabase
  final List<AdminOrder> orders = [];
  final List<AdminProduct> products = [];
  final List<String> categories = [];
  final List<AdminDriver> drivers = [];
  final List<AdminCustomer> customers = [];
  final List<AdminCoupon> coupons = [];
  final List<AdminRegion> regions = [];
  final List<TopUpRequest> topUpRequests = [];
  final List pushLogs = [];

  double get todayRevenue => orders
      .where((o) => o.status != 'ملغي')
      .fold<double>(0, (sum, o) => sum + o.total);

  int get activeOrdersCount => orders
      .where((o) =>
          o.status == 'قيد الانتظار' ||
          o.status == 'قيد التجهيز' ||
          o.status == 'في الطريق')
      .length;

  int get onlineDriversCount =>
      drivers.where((d) => d.status != 'غير متصل').length;

  List<AdminOrder> get filteredOrders {
    return orders.where((o) {
      final matchesStatus =
          orderFilterStatus == 'الكل' || o.status == orderFilterStatus;
      final q = globalSearch.trim();
      final matchesQuery = q.isEmpty ||
          o.orderNumber.contains(q) ||
          o.customerName.contains(q) ||
          o.city.contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  /// تحميل جميع البيانات الحقيقية مباشرةً من Supabase
  Future<void> syncFromSupabase() async {
    if (!SupabaseConfig.isConfigured) return;
    isSyncing = true;
    syncError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _db.fetchTable('categories', query: 'order=sort_order.asc'),
        _db.fetchTable('products', query: 'order=created_at.desc'),
        _db.fetchTable('orders', query: 'order=created_at.desc'),
        _db.fetchTable('drivers', query: 'order=created_at.desc'),
        _db.fetchTable('customers', query: 'order=created_at.desc'),
        _db.fetchTable('coupons', query: 'order=created_at.desc'),
        _db.fetchTable('regions', query: 'order=created_at.desc'),
        _db.fetchTable('topup_requests', query: 'order=created_at.desc'),
        _db.fetchTable('push_logs', query: 'order=created_at.desc'),
        _db.fetchTable('app_settings', query: 'id=eq.1&limit=1'),
      ]);

      final catRows = results[0];
      if (catRows.isNotEmpty) {
        categories
          ..clear()
          ..addAll(catRows.map((e) => e['name']?.toString() ?? '').where((s) => s.isNotEmpty));
      }

      products
        ..clear()
        ..addAll(results[1].map((m) => AdminProduct(
              id: m['id'].toString(),
              name: m['name']?.toString() ?? '',
              category: m['category']?.toString() ?? 'قات قطف اليوم',
              origin: m['origin']?.toString() ?? '',
              price: (m['price'] as num?)?.toDouble() ?? 0,
              stock: (m['stock'] as num?)?.toInt() ?? 0,
              isAvailable: m['is_available'] == true,
              salesCount: (m['sales_count'] as num?)?.toInt() ?? 0,
            )));

      orders
        ..clear()
        ..addAll(results[2].map((m) => AdminOrder(
              id: m['id'].toString(),
              orderNumber: m['order_number']?.toString() ?? '',
              customerName: m['customer_name']?.toString() ?? '',
              customerPhone: m['customer_phone']?.toString() ?? '',
              city: m['city']?.toString() ?? '',
              itemsSummary: m['items_summary']?.toString() ?? '',
              total: (m['total'] as num?)?.toDouble() ?? 0,
              paymentMethod: m['payment_method']?.toString() ?? 'عند الاستلام',
              status: m['status']?.toString() ?? 'قيد الانتظار',
              driverName: m['driver_name']?.toString() ?? 'لم يُعيّن بعد',
              createdAt: (m['created_at']?.toString() ?? '').length >= 16
                  ? m['created_at'].toString().substring(0, 16)
                  : (m['created_at']?.toString() ?? ''),
            )));

      drivers
        ..clear()
        ..addAll(results[3].map((m) => AdminDriver(
              id: m['id'].toString(),
              name: m['name']?.toString() ?? '',
              phone: m['phone']?.toString() ?? '',
              city: m['city']?.toString() ?? 'عدن',
              vehicle: m['vehicle']?.toString() ?? 'دراجة نارية',
              status: m['status']?.toString() ?? 'غير متصل',
              rating: (m['rating'] as num?)?.toDouble() ?? 5.0,
              completedOrders: (m['completed_orders'] as num?)?.toInt() ?? 0,
              earnings: (m['earnings'] as num?)?.toDouble() ?? 0,
            )));

      customers
        ..clear()
        ..addAll(results[4].map((m) => AdminCustomer(
              id: m['id'].toString(),
              name: m['name']?.toString() ?? 'عميل مقوتي',
              phone: m['phone']?.toString() ?? '',
              city: m['city']?.toString() ?? 'عدن',
              ordersCount: (m['orders_count'] as num?)?.toInt() ?? 0,
              walletBalance: (m['wallet_balance'] as num?)?.toDouble() ?? 0,
              loyaltyPoints: (m['loyalty_points'] as num?)?.toInt() ?? 0,
              isBlocked: m['is_blocked'] == true,
            )));

      coupons
        ..clear()
        ..addAll(results[5].map((m) => AdminCoupon(
              id: m['id'].toString(),
              code: m['code']?.toString() ?? '',
              discountPercent: (m['discount_percent'] as num?)?.toInt() ?? 0,
              usedCount: (m['used_count'] as num?)?.toInt() ?? 0,
              usageLimit: (m['usage_limit'] as num?)?.toInt() ?? 100,
              isActive: m['is_active'] == true,
            )));

      regions
        ..clear()
        ..addAll(results[6].map((m) => AdminRegion(
              id: m['id'].toString(),
              city: m['city']?.toString() ?? '',
              districts: m['districts']?.toString() ?? '',
              deliveryFee: (m['delivery_fee'] as num?)?.toDouble() ?? 1000,
              avgMinutes: (m['avg_minutes'] as num?)?.toInt() ?? 35,
              isActive: m['is_active'] == true,
            )));

      topUpRequests
        ..clear()
        ..addAll(results[7].map((m) => TopUpRequest(
              id: m['id'].toString(),
              customerName: m['customer_name']?.toString() ?? '',
              method: m['method']?.toString() ?? '',
              amount: (m['amount'] as num?)?.toDouble() ?? 0,
              status: m['status']?.toString() ?? 'معلق',
              date: (m['created_at']?.toString() ?? '').length >= 10
                  ? m['created_at'].toString().substring(0, 10)
                  : '',
            )));

      pushLogs
        ..clear()
        ..addAll(results[8].map((m) => {
              'target': m['target_city']?.toString() ?? 'الكل',
              'title': m['title']?.toString() ?? '',
              'body': m['body']?.toString() ?? '',
              'time': (m['created_at']?.toString() ?? '').length >= 16
                  ? m['created_at'].toString().substring(0, 16)
                  : '',
            }));

      final settingsRows = results[9];
      if (settingsRows.isNotEmpty) {
        final s = settingsRows.first;
        defaultDeliveryFee = (s['default_delivery_fee'] as num?)?.toDouble() ?? 1000;
        platformCommissionPercent =
            (s['platform_commission_percent'] as num?)?.toDouble() ?? 12;
        autoAssignDriver = s['auto_assign_driver'] == true;
        maintenanceMode = s['maintenance_mode'] == true;
        whatsappProvider = s['whatsapp_provider']?.toString() ?? 'ultramsg';
        appName = s['app_name']?.toString() ?? appName;
        supportWhatsapp = s['support_whatsapp']?.toString() ?? supportWhatsapp;
        appTagline = s['tagline']?.toString() ?? appTagline;
        logoUrl = s['logo_url']?.toString() ?? logoUrl;
        heroBannerUrl = s['hero_banner_url']?.toString() ?? heroBannerUrl;
        primaryColorHex = s['primary_color']?.toString() ?? primaryColorHex;
        announcementText = s['announcement_text']?.toString() ?? announcementText;
      }

      lastSyncedAt = DateTime.now();
    } catch (e) {
      syncError = 'تعذر الاتصال بقاعدة البيانات Supabase: $e';
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<String?> loginWithSupabase(String email, String password) async {
    final err = await _db.signInWithEmail(email, password);
    if (err != null) {
      isLoggedIn = false;
      notifyListeners();
      return err;
    }
    isLoggedIn = true;
    notifyListeners();
    await syncFromSupabase();
    return null;
  }

  void logout() {
    _db.signOut();
    isLoggedIn = false;
    orders.clear();
    products.clear();
    categories.clear();
    drivers.clear();
    customers.clear();
    coupons.clear();
    regions.clear();
    topUpRequests.clear();
    pushLogs.clear();
    notifyListeners();
  }

  void setSection(int index) {
    selectedSection = index;
    notifyListeners();
  }

  void setOrderFilter(String status) {
    orderFilterStatus = status;
    notifyListeners();
  }

  void setGlobalSearch(String q) {
    globalSearch = q;
    notifyListeners();
  }

  void addCategory(String cat) {
    final trimmed = cat.trim();
    if (trimmed.isNotEmpty && !categories.contains(trimmed)) {
      categories.add(trimmed);
      notifyListeners();
      _db.insertRow('categories', {
        'name': trimmed,
        'sort_order': categories.length,
        'is_active': true,
      });
    }
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx >= 0) {
      orders[idx].status = newStatus;
      notifyListeners();
      _db.updateById('orders', orderId, {'status': newStatus});
    }
  }

  void assignDriverToOrder(String orderId, String driverName) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx >= 0) {
      orders[idx].driverName = driverName;
      final newStatus = orders[idx].status == 'قيد الانتظار'
          ? 'قيد التجهيز'
          : orders[idx].status;
      orders[idx].status = newStatus;
      notifyListeners();
      _db.updateById('orders', orderId, {
        'driver_name': driverName,
        'status': newStatus,
      });
    }
  }

  void addProduct(AdminProduct p) {
    products.insert(0, p);
    if (!categories.contains(p.category)) {
      categories.add(p.category);
    }
    notifyListeners();
    _db.insertRow('products', {
      'name': p.name,
      'category': p.category,
      'origin': p.origin,
      'price': p.price,
      'stock': p.stock,
      'is_available': p.isAvailable,
      'sales_count': p.salesCount,
    }).then((row) {
      if (row != null) {
        syncFromSupabase();
      }
    });
  }

  void toggleProductAvailability(String id) {
    final idx = products.indexWhere((p) => p.id == id);
    if (idx >= 0) {
      products[idx].isAvailable = !products[idx].isAvailable;
      final nextVal = products[idx].isAvailable;
      notifyListeners();
      _db.updateById('products', id, {'is_available': nextVal});
    }
  }

  void deleteProduct(String id) {
    products.removeWhere((p) => p.id == id);
    notifyListeners();
    _db.deleteById('products', id);
  }

  void addDriver(AdminDriver d) {
    drivers.insert(0, d);
    notifyListeners();
    _db.insertRow('drivers', {
      'name': d.name,
      'phone': d.phone,
      'city': d.city,
      'vehicle': d.vehicle,
      'status': d.status,
      'rating': d.rating,
      'completed_orders': d.completedOrders,
      'earnings': d.earnings,
    }).then((row) {
      if (row != null) syncFromSupabase();
    });
  }

  void updateDriverStatus(String id, String status) {
    final idx = drivers.indexWhere((d) => d.id == id);
    if (idx >= 0) {
      drivers[idx].status = status;
      notifyListeners();
      _db.updateById('drivers', id, {'status': status});
    }
  }

  void toggleCustomerBlock(String id) {
    final idx = customers.indexWhere((c) => c.id == id);
    if (idx >= 0) {
      customers[idx].isBlocked = !customers[idx].isBlocked;
      final nextVal = customers[idx].isBlocked;
      notifyListeners();
      _db.updateById('customers', id, {'is_blocked': nextVal});
    }
  }

  void addCoupon(AdminCoupon c) {
    coupons.insert(0, c);
    notifyListeners();
    _db.insertRow('coupons', {
      'code': c.code.trim().toUpperCase(),
      'discount_percent': c.discountPercent,
      'used_count': c.usedCount,
      'usage_limit': c.usageLimit,
      'is_active': c.isActive,
    }).then((row) {
      if (row != null) syncFromSupabase();
    });
  }

  void toggleCoupon(String id) {
    final idx = coupons.indexWhere((c) => c.id == id);
    if (idx >= 0) {
      coupons[idx].isActive = !coupons[idx].isActive;
      final nextVal = coupons[idx].isActive;
      notifyListeners();
      _db.updateById('coupons', id, {'is_active': nextVal});
    }
  }

  void deleteCoupon(String id) {
    coupons.removeWhere((c) => c.id == id);
    notifyListeners();
    _db.deleteById('coupons', id);
  }

  void addRegion(AdminRegion r) {
    regions.insert(0, r);
    notifyListeners();
    _db.insertRow('regions', {
      'city': r.city,
      'districts': r.districts,
      'delivery_fee': r.deliveryFee,
      'avg_minutes': r.avgMinutes,
      'is_active': r.isActive,
    }).then((row) {
      if (row != null) syncFromSupabase();
    });
  }

  void updateTopUpStatus(String id, String status) {
    final idx = topUpRequests.indexWhere((t) => t.id == id);
    if (idx >= 0) {
      topUpRequests[idx].status = status;
      notifyListeners();
      _db.updateById('topup_requests', id, {'status': status});
    }
  }

  void sendPushNotification({
    required String target,
    required String title,
    required String body,
  }) {
    pushLogs.insert(0, {
      'target': target,
      'title': title,
      'body': body,
      'time': DateTime.now().toString().substring(0, 16),
    });
    notifyListeners();
    _db.insertRow('push_logs', {
      'target_city': target,
      'title': title,
      'body': body,
    });
  }

  void updateIntegrationSettings({
    String? apiUrl,
    String? wsUrl,
    String? waProvider,
    String? waUrl,
    String? waToken,
  }) {
    if (apiUrl != null) apiBaseUrl = apiUrl;
    if (wsUrl != null) trackingWsUrl = wsUrl;
    if (waProvider != null) whatsappProvider = waProvider;
    if (waUrl != null) whatsappApiUrl = waUrl;
    if (waToken != null) whatsappApiToken = waToken;
    notifyListeners();
    _db.updateSettings({'whatsapp_provider': whatsappProvider});
  }

  void updateSettings({
    double? deliveryFee,
    double? commission,
    bool? autoAssign,
    bool? maintenance,
  }) {
    if (deliveryFee != null) defaultDeliveryFee = deliveryFee;
    if (commission != null) platformCommissionPercent = commission;
    if (autoAssign != null) autoAssignDriver = autoAssign;
    if (maintenance != null) maintenanceMode = maintenance;
    notifyListeners();
    _db.updateSettings({
      'default_delivery_fee': defaultDeliveryFee,
      'platform_commission_percent': platformCommissionPercent,
      'auto_assign_driver': autoAssignDriver,
      'maintenance_mode': maintenanceMode,
    });
  }

  void updateBrandingSettings({
    String? name,
    String? tagline,
    String? logo,
    String? banner,
    String? colorHex,
    String? supportPhone,
    String? announcement,
  }) {
    if (name != null && name.isNotEmpty) appName = name;
    if (tagline != null) appTagline = tagline;
    if (logo != null) logoUrl = logo;
    if (banner != null) heroBannerUrl = banner;
    if (colorHex != null && colorHex.isNotEmpty) primaryColorHex = colorHex;
    if (supportPhone != null) supportWhatsapp = supportPhone;
    if (announcement != null) announcementText = announcement;
    notifyListeners();
    _db.updateSettings({
      'app_name': appName,
      'support_whatsapp': supportWhatsapp,
      'tagline': appTagline,
      'logo_url': logoUrl,
      'hero_banner_url': heroBannerUrl,
      'primary_color': primaryColorHex,
      'announcement_text': announcementText,
    });
  }
}
