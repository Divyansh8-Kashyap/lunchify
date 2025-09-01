import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'update_full_menu_page.dart';
import 'fruit_lunch_orders_page.dart';
import 'food_lunch_orders_page.dart';
import 'qr_scanner.dart';
import 'snacks_orders_page.dart';
import 'snack_requests_page.dart';
import 'admin_pending_requests_page.dart';
import 'login_page.dart'; // Ensure you have your login page imported

class AdminPage extends StatelessWidget {
  final String adminName;
  final String jwtToken;

  const AdminPage({
    super.key,
    required this.adminName,
    required this.jwtToken,
  });

  final List<Color> gradientColors = const [
    Color(0xFFFFA726),
    Color(0xFFEF5350),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          "Welcome, $adminName",
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'PlayfairDisplay',
            color: Color(0xFFFFA726),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/95C08E87-A882-4416-84DE-23B0B662DB11.jpeg',
              fit: BoxFit.cover,
            ),
          ),
          Container(color: Colors.black.withOpacity(0.55)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  const SizedBox(height: 10),
                  const Text(
                    "Admin Dashboard",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'PlayfairDisplay',
                      color: Color(0xFFFFA726),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  _buildGradientButton(
                    context,
                    icon: Icons.edit,
                    label: "Update Today's Menu",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const UpdateFullMenuPage()),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildGradientButton(
                    context,
                    icon: Icons.local_grocery_store,
                    label: "View Fruit Lunch Orders",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FruitLunchOrdersPage()),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildGradientButton(
                    context,
                    icon: Icons.restaurant_menu,
                    label: "View Food Lunch Orders",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FoodLunchOrdersPage()),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildGradientButton(
                    context,
                    icon: Icons.qr_code_scanner,
                    label: "Scan QR for Lunch",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QRScannerPage(scannerId: adminName),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildGradientButton(
                    context,
                    icon: Icons.fastfood,
                    label: "View Snacks Orders",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SnacksOrdersPage()),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildGradientButton(
                    context,
                    icon: Icons.inbox,
                    label: "Manage Snack Requests",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SnackRequestsPage()),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildGradientButton(
                    context,
                    icon: Icons.pending_actions,
                    label: "Pending Delivery Requests",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminPendingRequestsPage()),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Logout button at bottom
                  _buildGradientButton(
                    context,
                    icon: Icons.logout,
                    label: "Logout",
                    onTap: () async {
                      await FirebaseAuth.instance.signOut();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                            (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientButton(
      BuildContext context, {
        required IconData icon,
        required String label,
        required VoidCallback onTap,
      }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withOpacity(0.5),
            blurRadius: 14,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          splashColor: Colors.black26,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 26),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 28),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.white70),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
