class AdminOrder {
  final String id;
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String city;
  final String itemsSummary;
  final double total;
  final String paymentMethod;
  String status; // قيد الانتظار، قيد التجهيز، في الطريق، مكتمل، ملغي
  String driverName;
  final String createdAt;

  AdminOrder({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    required this.city,
    required this.itemsSummary,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.driverName,
    required this.createdAt,
  });
}

class AdminProduct {
  final String id;
  String name;
  String category;
  String origin;
  double price;
  int stock;
  bool isAvailable;
  int salesCount;

  AdminProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.origin,
    required this.price,
    required this.stock,
    this.isAvailable = true,
    this.salesCount = 0,
  });
}

class AdminDriver {
  final String id;
  String name;
  String phone;
  String city;
  String vehicle;
  String status; // متصل، في توصيل، غير متصل
  double rating;
  int completedOrders;
  double earnings;

  AdminDriver({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    required this.vehicle,
    required this.status,
    required this.rating,
    required this.completedOrders,
    required this.earnings,
  });
}

class AdminCustomer {
  final String id;
  final String name;
  final String phone;
  final String city;
  final int ordersCount;
  final double walletBalance;
  final int loyaltyPoints;
  bool isBlocked;

  AdminCustomer({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    required this.ordersCount,
    required this.walletBalance,
    required this.loyaltyPoints,
    this.isBlocked = false,
  });
}

class AdminCoupon {
  final String id;
  String code;
  int discountPercent;
  int usedCount;
  int usageLimit;
  bool isActive;

  AdminCoupon({
    required this.id,
    required this.code,
    required this.discountPercent,
    required this.usedCount,
    required this.usageLimit,
    this.isActive = true,
  });
}

class AdminRegion {
  final String id;
  String city;
  String districts;
  double deliveryFee;
  int avgMinutes;
  bool isActive;

  AdminRegion({
    required this.id,
    required this.city,
    required this.districts,
    required this.deliveryFee,
    required this.avgMinutes,
    this.isActive = true,
  });
}

class TopUpRequest {
  final String id;
  final String customerName;
  final String method;
  final double amount;
  String status; // معلق، معتمد، مرفوض
  final String date;

  TopUpRequest({
    required this.id,
    required this.customerName,
    required this.method,
    required this.amount,
    required this.status,
    required this.date,
  });
}
