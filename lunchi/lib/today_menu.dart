import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'config.dart';

class TodayMenuPage extends StatefulWidget {
  const TodayMenuPage({super.key});

  @override
  State<TodayMenuPage> createState() => _TodayMenuPageState();
}

class _TodayMenuPageState extends State<TodayMenuPage> {
  String getTodayDate() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  Future<Map<String, List<String>>> fetchMenu() async {
    final today = getTodayDate();
    final timestamp = DateTime.now().millisecondsSinceEpoch; // Prevents caching

    try {
      final foodRes = await http.get(
        Uri.parse('${AppConfig.menuEndpoint}?date=$today&type=food&_=$timestamp'),
        headers: {'Cache-Control': 'no-cache'},
      );

      final fruitRes = await http.get(
        Uri.parse('${AppConfig.menuEndpoint}?date=$today&type=fruit&_=$timestamp'),
        headers: {'Cache-Control': 'no-cache'},
      );

      List<String> foodList = [];
      List<String> fruitList = [];

      if (foodRes.statusCode == 200) {
        final foodData = jsonDecode(foodRes.body);
        foodList = List<String>.from(foodData['items'] ?? []);
      }

      if (fruitRes.statusCode == 200) {
        final fruitData = jsonDecode(fruitRes.body);
        fruitList = List<String>.from(fruitData['items'] ?? []);
      }

      return {
        'food': foodList,
        'fruits': fruitList,
      };
    } catch (e) {
      throw Exception('❌ Failed to fetch menu: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/58A3E0E5-B525-4978-9A9E-C2CF92D69F49.jpeg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.5)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "Today's Menu",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'PlayfairDisplay',
                    ),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: FutureBuilder<Map<String, List<String>>>(
                      future: fetchMenu(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(color: Colors.amber),
                          );
                        }

                        if (snapshot.hasError) {
                          return const Center(
                            child: Text(
                              "⚠️ Error loading menu.",
                              style: TextStyle(color: Colors.white, fontFamily: 'Roboto'),
                            ),
                          );
                        }

                        final foodList = snapshot.data?['food'] ?? [];
                        final fruitList = snapshot.data?['fruits'] ?? [];

                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSection(
                                emoji: '🍱',
                                title: 'Food Menu',
                                items: foodList.isEmpty ? ['No food today'] : foodList,
                                color: Colors.orange.shade100,
                              ),
                              const SizedBox(height: 24),
                              _buildSection(
                                emoji: '🍓',
                                title: 'Fruit Menu',
                                items: fruitList.isEmpty ? ['No fruits today'] : fruitList,
                                color: Colors.green.shade100,
                              ),
                            ],
                          ),
                        );
                      },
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

  Widget _buildSection({
    required String emoji,
    required String title,
    required List<String> items,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$emoji $title",
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'PlayfairDisplay',
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: items.map((item) {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFA726), Color(0xFFEF5350)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(2, 3),
                  ),
                ],
              ),
              child: Text(
                item,
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Roboto',
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
