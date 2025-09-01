import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config.dart'; // Adjust path if needed

class UpdateFullMenuPage extends StatefulWidget {
  const UpdateFullMenuPage({super.key});

  @override
  State<UpdateFullMenuPage> createState() => _UpdateFullMenuPageState();
}

class _UpdateFullMenuPageState extends State<UpdateFullMenuPage> {
  final TextEditingController foodController = TextEditingController();
  final TextEditingController fruitController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadExistingMenu();
  }

  String getTodayDate() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  Future<void> loadExistingMenu() async {
    try {
      final today = getTodayDate();

      final foodRes = await http.get(Uri.parse('${AppConfig.menuEndpoint}?date=$today&type=food'));
      final fruitRes = await http.get(Uri.parse('${AppConfig.menuEndpoint}?date=$today&type=fruit'));

      if (foodRes.statusCode == 200) {
        final foodData = jsonDecode(foodRes.body);
        final foodList = List<String>.from(foodData['items'] ?? []);
        foodController.text = foodList.join(', ');
      }

      if (fruitRes.statusCode == 200) {
        final fruitData = jsonDecode(fruitRes.body);
        final fruitList = List<String>.from(fruitData['items'] ?? []);
        fruitController.text = fruitList.join(', ');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to load menu: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> updateMenus() async {
    final today = getTodayDate();

    final foodItems = foodController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final fruitItems = fruitController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (foodItems.isEmpty && fruitItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please add at least one food or fruit item.")),
      );
      return;
    }

    try {
      // ✅ Update food menu
      if (foodItems.isNotEmpty) {
        await http.post(
          Uri.parse(AppConfig.updateMenuEndpoint),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'date': today,
            'lunchType': 'food',
            'items': foodItems,
          }),
        );
      }

      // ✅ Update fruit menu (same endpoint, type = fruit)
      if (fruitItems.isNotEmpty) {
        await http.post(
          Uri.parse(AppConfig.updateMenuEndpoint),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'date': today,
            'lunchType': 'fruit',
            'items': fruitItems,
          }),
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Menu updated successfully!")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Update failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Update Today's Menu",
          style: TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/F5AA3692-4C45-4377-A990-9A981EED30BE.jpeg',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.4),
              colorBlendMode: BlendMode.darken,
            ),
          ),
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 100, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "🍱 Food Menu",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: foodController,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      hintText: 'e.g. Rice, Dal, Paneer, Roti',
                      hintStyle: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "🍓 Fruit Menu",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: fruitController,
                    maxLines: 2,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      hintText: 'e.g. Apple, Banana, Orange',
                      hintStyle: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 30),
                  GestureDetector(
                    onTap: updateMenus,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.lightGreenAccent.shade100.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(2, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          "💾 Save Both Menus",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Roboto',
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
