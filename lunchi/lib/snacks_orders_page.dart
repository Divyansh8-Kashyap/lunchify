import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config.dart'; // Make sure AppConfig.snacks points to /api/snacks

class SnacksOrdersPage extends StatefulWidget {
  const SnacksOrdersPage({super.key});

  @override
  State<SnacksOrdersPage> createState() => _SnacksOrdersPageState();
}

class _SnacksOrdersPageState extends State<SnacksOrdersPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  bool _isSubmitting = false;
  List<Map<String, dynamic>> _snacks = [];

  @override
  void initState() {
    super.initState();
    _fetchSnacks();
  }

  Future<void> _fetchSnacks() async {
    try {
      final response = await http.get(Uri.parse(AppConfig.snacks));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<Map<String, dynamic>> snackList;
        if (decoded is List) {
          snackList = List<Map<String, dynamic>>.from(decoded);
        } else if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
          snackList = List<Map<String, dynamic>>.from(decoded['data']);
        } else {
          throw Exception('Unexpected response format');
        }
        setState(() {
          _snacks = snackList;
        });
      } else {
        throw Exception('Failed to load snacks');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching snacks: $e')),
        );
      }
    }
  }

  Future<void> _addSnack() async {
    final name = _nameController.text.trim();
    final priceText = _priceController.text.trim();

    if (name.isEmpty || priceText.isEmpty || _isSubmitting) return;

    final double? price = double.tryParse(priceText);
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❗ Enter a valid numeric price")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final response = await http.post(
        Uri.parse(AppConfig.snacks),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'cost': price}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _nameController.clear();
        _priceController.clear();
        await _fetchSnacks();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Snack Added Successfully")),
          );
        }
      } else {
        final errorMsg = jsonDecode(response.body)['message'] ?? 'Failed to add snack';
        throw Exception(errorMsg);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding snack: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteSnack(int id) async {
    try {
      final response = await http.delete(Uri.parse('${AppConfig.snacks}/$id'));
      if (response.statusCode == 200) {
        await _fetchSnacks();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("🗑️ Snack Deleted")),
          );
        }
      } else {
        throw Exception('Failed to delete snack');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting snack: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Snacks"),
        backgroundColor: Colors.deepOrange,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/snacks_bg.jpg"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.5)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 80.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Snack Name',
                        filled: true,
                        fillColor: Color(0xFFFFF8E1),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _priceController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Cost (₹)',
                        filled: true,
                        fillColor: Color(0xFFFFF8E1),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _addSnack,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Text("Add Snack", style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(height: 20),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Available Snacks:",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: _snacks.isEmpty
                          ? const Center(
                        child: Text(
                          "No snacks available.",
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                          : ListView.builder(
                        itemCount: _snacks.length,
                        itemBuilder: (context, index) {
                          final snack = _snacks[index];
                          return Card(
                            child: ListTile(
                              title: Text(snack['name'] ?? 'Unknown'),
                              subtitle: Text("₹${snack['cost'] ?? 0}"),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteSnack(snack['id']),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
