class AppConfig {
  static const bool useNgrok = false; // ❌ Disable ngrok completely

  // ⚠️ Make sure this IP is your system's IP on your Wi-Fi
  static const String _localBaseUrl = 'http://172.16.52.204:3001';

  static String get apiBaseUrl => _localBaseUrl;

  static String get generateQr => '$apiBaseUrl/api/qr/generate-qr';
  static String get scanQr => '$apiBaseUrl/api/qr/scan';

  // ⚡ Fix for menu endpoints (match backend route)
  static String get menuEndpoint => '$apiBaseUrl/api/menu/menu';
  static String get updateMenuEndpoint => '$apiBaseUrl/api/menu/menu/update';

  static String get snackOrders => '$apiBaseUrl/api/snack-orders';
  static String get snackApi => snackOrders;
  static String snackOrderById(String id) => '$snackOrders/$id';
  static String updateSnackOrderStatus(String id) => '$snackOrders/$id';

  static String get snacks => '$apiBaseUrl/api/snacks';

  static String get fruitMenuEndpoint => '$menuEndpoint?type=fruit';
  static String get updateFruitMenuEndpoint => updateMenuEndpoint;
  static String get fruitLunchRequests => '$apiBaseUrl/api/fruit-lunch-requests';
  static String get orderFruitLunch => '$apiBaseUrl/api/fruit-lunch-orders/order-fruit-lunch';
  static String get fruitLunchOrders => '$apiBaseUrl/api/fruit-lunch-orders';
  static String get foodLunchOrders  => '$apiBaseUrl/api/food-lunch-orders';
  static String get fruitLunchOrdersDetails => '$apiBaseUrl/api/fruit-lunch-orders/requests';
  static String get foodLunchOrdersDetails  => '$apiBaseUrl/api/food-lunch-orders/requests';

  static String checkFoodLunchOrder =
      '$apiBaseUrl/api/food-lunch-orders/checkFoodLunchOrder';

  static String get resetFoodLunchOrders => '$apiBaseUrl/api/food-lunch-orders/reset';

  static String couponsFor(String employeeId) => '$apiBaseUrl/api/coupons/$employeeId';
}
