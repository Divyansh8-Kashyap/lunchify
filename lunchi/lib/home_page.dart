import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'config.dart';
import 'login_page.dart';
import 'today_menu.dart';
import 'qr_buy_lunch_page.dart';
import 'snack_order_employee.dart';
import 'coupon_count.dart';
import 'snack_order_status_page.dart';
import 'auth_service.dart';

class LunchifyHomePage extends StatefulWidget {
  final String employeeName;
  final String employeeId;

  const LunchifyHomePage({
    super.key,
    required this.employeeName,
    required this.employeeId,
  });

  @override
  State<LunchifyHomePage> createState() => _LunchifyHomePageState();
}

class _LunchifyHomePageState extends State<LunchifyHomePage>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  int _couponCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.forward();
    _fetchCouponCount();
  }

  Future<void> _fetchCouponCount() async {
    try {
      final res = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/api/coupons/${widget.employeeId}'),
        headers: {
          'Authorization': 'Bearer ${AuthService.token}',
        },
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _couponCount = data['couponsUsed'] ?? 0;
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load coupons');
      }
    } catch (e) {
      debugPrint("❌ Error fetching coupons: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout(BuildContext context) async {
    AuthService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool isLoading() => _isLoading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  'assets/images/B05B1052-49AE-412B-822C-32F833771C6D.jpeg',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Dark overlay
          Container(color: Colors.black.withOpacity(0.65)),

          // Content
          FadeTransition(
            opacity: _fadeIn,
            child: isLoading()
                ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                : SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 80),
                  Text(
                    "Hi, ${widget.employeeName}",
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'PlayfairDisplay',
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    "Welcome to Lunchify!",
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white70,
                      fontFamily: 'PlayfairDisplay',
                    ),
                  ),
                  const SizedBox(height: 40),

                  _buildButton(
                    context,
                    icon: Icons.restaurant_menu,
                    label: "Today's Menu",
                    page: const TodayMenuPage(),
                  ),
                  _buildButton(
                    context,
                    icon: Icons.confirmation_num,
                    label: "Coupons Used: $_couponCount",
                    page: CouponCount(employeeId: widget.employeeId),
                  ),
                  _buildButton(
                    context,
                    icon: Icons.qr_code_scanner,
                    label: "Buy Lunch & Show QR",
                    page: BuyLunchQrPage(
                      employeeId: widget.employeeId,
                      employeeName: widget.employeeName, // ✅ add this
                    ),

                  ),
                  _buildButton(
                    context,
                    icon: Icons.fastfood,
                    label: "Snacks Order",
                    page: EmployeeSnackOrderPage(employeeId: widget.employeeId),
                  ),
                  _buildButton(
                    context,
                    icon: Icons.receipt_long,
                    label: "Snack Order Status",
                    page: SnackOrderStatusPage(employeeId: widget.employeeId),
                  ),
                  _buildButton(
                    context,
                    icon: Icons.logout,
                    label: "Logout",
                    onTap: () => _logout(context),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
      BuildContext context, {
        required IconData icon,
        required String label,
        Widget? page,
        VoidCallback? onTap,
      }) {
    final isLogout = icon == Icons.logout;

    final gradientColors = isLogout
        ? [Colors.red.shade700, Colors.red.shade900]
        : const [Color(0xFFFFA726), Color(0xFFEF5350)];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: SizedBox(
        width: double.infinity,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 16,
                spreadRadius: 1,
                offset: const Offset(0, 8),
              ),
            ],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              splashColor: Colors.black26,
              onTap: onTap ??
                      () {
                    if (page != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => page),
                      );
                    }
                  },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 24, color: Colors.white),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Roboto',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
