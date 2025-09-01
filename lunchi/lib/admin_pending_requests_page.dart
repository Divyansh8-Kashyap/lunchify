import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';

class AdminPendingRequestsPage extends StatefulWidget {
  const AdminPendingRequestsPage({Key? key}) : super(key: key);

  @override
  State<AdminPendingRequestsPage> createState() => _AdminPendingRequestsPageState();
}

class _AdminPendingRequestsPageState extends State<AdminPendingRequestsPage> {
  List<Map<String, dynamic>> fruitRequests = [];
  List<Map<String, dynamic>> foodRequests = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _fetchAllRequests();
  }

  Future<void> _fetchAllRequests() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final fruitRes = await http.get(Uri.parse(AppConfig.fruitLunchOrdersDetails));
      final foodRes = await http.get(Uri.parse(AppConfig.foodLunchOrdersDetails));

      print('Fruit response: ${fruitRes.statusCode}, body: ${fruitRes.body}');
      print('Food response: ${foodRes.statusCode}, body: ${foodRes.body}');

      if (fruitRes.statusCode == 200 && foodRes.statusCode == 200) {
        final List<dynamic> fruitJson = json.decode(fruitRes.body);
        final List<dynamic> foodJson = json.decode(foodRes.body);

        setState(() {
          fruitRequests = fruitJson.cast<Map<String, dynamic>>();
          foodRequests = foodJson.cast<Map<String, dynamic>>();
        });
      } else {
        setState(() {
          error = 'Failed to load requests: Fruit ${fruitRes.statusCode}, Food ${foodRes.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        error = 'Error: $e';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> _updateStatus(String type, int id, String status) async {
    final baseUrl =
        '${AppConfig.apiBaseUrl}/api/${type == 'fruit' ? 'fruit-lunch-orders' : 'food-lunch-orders'}/$id/status';

    try {
      final res = await http.patch(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': status}),
      );

      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Request $status')));
        await _fetchAllRequests();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ${res.body}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Widget _buildCard(Map<String, dynamic> order, String type) {
    final id = order['id'];
    final name = order['name'] ?? 'Unknown';
    final empId = order['employee_id'] ?? 'N/A';
    final qty = order['quantity']?.toString() ?? '1';
    final room = order['room_number'] ?? '-';
    final time = order['delivery_time'] ?? '-';
    final date = order['date'] ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        leading: Icon(
          type == 'fruit' ? Icons.apple : Icons.restaurant,
          color: type == 'fruit' ? Colors.orange : Colors.teal,
        ),
        title: Text('$name • $empId'),
        subtitle: Text('Qty: $qty • Room: $room • Time: $time • Date: $date'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () => _updateStatus(type, id, 'accepted'),
              child: const Text('Accept', style: TextStyle(color: Colors.green)),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => _updateStatus(type, id, 'rejected'),
              child: const Text('Reject', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final noRequests = fruitRequests.isEmpty && foodRequests.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Delivery Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAllRequests,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
          : noRequests
          ? const Center(child: Text('No pending delivery requests for today.'))
          : RefreshIndicator(
        onRefresh: _fetchAllRequests,
        child: ListView(
          children: [
            if (fruitRequests.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Fruit Lunch Orders',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ...fruitRequests.map((o) => _buildCard(o, 'fruit')),
            if (foodRequests.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Food Lunch Orders',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ...foodRequests.map((o) => _buildCard(o, 'food')),
          ],
        ),
      ),
    );
  }
}
