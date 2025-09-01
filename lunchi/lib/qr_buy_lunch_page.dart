import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:lunchi/config.dart';
import 'dart:async';

class BuyLunchQrPage extends StatefulWidget {
  final String employeeId;
  final String employeeName;

  const BuyLunchQrPage({
    Key? key,
    required this.employeeId,
    required this.employeeName,
  }) : super(key: key);

  @override
  State<BuyLunchQrPage> createState() => _BuyLunchQrPageState();
}

class _BuyLunchQrPageState extends State<BuyLunchQrPage> {
  bool isLoading = false;
  String? qrToken;
  DateTime? qrExpiresAt;
  Timer? _statusTimer;

  // Fruit Lunch
  int fruitLunchQuantity = 1;
  String? fruitOrderType;
  String? fruitRoomNumber;
  TimeOfDay? fruitDeliveryTime;

  // Food Lunch
  int foodLunchQuantity = 1;
  String? foodOrderType;
  String? foodRoomNumber;
  TimeOfDay? foodDeliveryTime;

  // Helper: build full API URL
  String _url(String path) => '${AppConfig.apiBaseUrl}$path';

  // ------------------ Fruit Lunch Order ------------------
  Future<void> _showFruitLunchOrderDialog() async {
    setState(() {
      fruitLunchQuantity = 1;
      fruitOrderType = null;
      fruitRoomNumber = null;
      fruitDeliveryTime = null;
    });

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fruit Lunch Order'),
        content: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _quantitySelector(
                  value: fruitLunchQuantity,
                  onChanged: (v) => setState(() => fruitLunchQuantity = v),
                ),
                const SizedBox(height: 10),
                _orderTypeSelector(
                  value: fruitOrderType,
                  onChanged: (v) => setState(() => fruitOrderType = v),
                ),
                if (fruitOrderType == 'cabin') ...[
                  const SizedBox(height: 10),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Room Number'),
                    onChanged: (val) => fruitRoomNumber = val,
                  ),
                  const SizedBox(height: 10),
                  _timePickerRow(
                    label: 'Delivery Time',
                    time: fruitDeliveryTime,
                    onPick: (t) => setState(() => fruitDeliveryTime = t),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (!_validateFruitOrder()) return;
              Navigator.pop(context);
              await _placeFruitLunchOrder();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  bool _validateFruitOrder() {
    if (fruitOrderType == null) {
      _showSnack('Please select order type');
      return false;
    }
    if (fruitOrderType == 'cabin') {
      if (fruitRoomNumber == null || fruitRoomNumber!.trim().isEmpty) {
        _showSnack('Enter room number');
        return false;
      }
      if (fruitDeliveryTime == null) {
        _showSnack('Select delivery time');
        return false;
      }
    }
    return true;
  }

  Future<void> _placeFruitLunchOrder() async {
    setState(() => isLoading = true);
    try {
      final deliveryTimeStr = fruitDeliveryTime != null
          ? _format24Hour(fruitDeliveryTime!)
          : null;

      final resp = await http.post(
        Uri.parse(_url('/api/fruit-lunch-orders/order-fruit-lunch')),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'employeeId': widget.employeeId,
          'name': widget.employeeName,
          'quantity': fruitLunchQuantity,
          'orderType': fruitOrderType,
          'roomNumber': fruitRoomNumber,
          'deliveryTime': deliveryTimeStr,
          'date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        }),
      ).timeout(const Duration(seconds: 10));

      final body = jsonDecode(resp.body);
      if (resp.statusCode == 200 && body['success'] == true) {
        await _showInfoDialog('Success', body['message'] ?? 'Fruit lunch ordered.');
      } else {
        await _showInfoDialog('Failed', body['message'] ?? 'Could not place fruit lunch.');
      }
    } catch (e) {
      await _showInfoDialog('Error', 'Request failed: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ------------------ Food Lunch Order ------------------
  Future<void> _showFoodLunchOrderDialog() async {
    setState(() {
      foodLunchQuantity = 1;
      foodOrderType = null;
      foodRoomNumber = null;
      foodDeliveryTime = null;
    });

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Food Lunch Order'),
        content: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _quantitySelector(
                  value: foodLunchQuantity,
                  onChanged: (v) => setState(() => foodLunchQuantity = v),
                ),
                const SizedBox(height: 10),
                _orderTypeSelector(
                  value: foodOrderType,
                  onChanged: (v) => setState(() => foodOrderType = v),
                ),
                if (foodOrderType == 'cabin') ...[
                  const SizedBox(height: 10),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Room Number'),
                    onChanged: (val) => foodRoomNumber = val,
                  ),
                  const SizedBox(height: 10),
                  _timePickerRow(
                    label: 'Delivery Time',
                    time: foodDeliveryTime,
                    onPick: (t) => setState(() => foodDeliveryTime = t),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (!_validateFoodOrder()) return;
              Navigator.pop(context);
              if (foodOrderType == 'cabin') {
                await _placeFoodLunchOrder();
              } else {
                await _generateOrRegenerateQr();
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  bool _validateFoodOrder() {
    if (foodOrderType == null) {
      _showSnack('Please select order type');
      return false;
    }
    if (foodOrderType == 'cabin') {
      if (foodRoomNumber == null || foodRoomNumber!.trim().isEmpty) {
        _showSnack('Enter room number');
        return false;
      }
      if (foodDeliveryTime == null) {
        _showSnack('Select delivery time');
        return false;
      }
    }
    return true;
  }

  Future<void> _placeFoodLunchOrder() async {
    setState(() => isLoading = true);
    try {
      final deliveryTimeStr = foodDeliveryTime != null
          ? _format24Hour(foodDeliveryTime!)
          : null;

      final resp = await http.post(
        Uri.parse(_url('/api/food-lunch-orders/order-food-lunch')),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'employeeId': widget.employeeId,
          'name': widget.employeeName,
          'quantity': foodLunchQuantity,
          'orderType': foodOrderType,
          'roomNumber': foodRoomNumber,
          'deliveryTime': deliveryTimeStr,
          'date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        }),
      ).timeout(const Duration(seconds: 10));

      final body = jsonDecode(resp.body);
      if (resp.statusCode == 200 && body['success'] == true) {
        await _showInfoDialog('Success', body['message'] ?? 'Food lunch ordered.');
        setState(() {
          qrToken = null;
          qrExpiresAt = null;
        });
      } else {
        await _showInfoDialog('Failed', body['message'] ?? 'Could not place food lunch.');
      }
    } catch (e) {
      await _showInfoDialog('Error', 'Request failed: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ------------------ QR Handling ------------------
  Future<void> _generateOrRegenerateQr() async {
    setState(() => isLoading = true);
    try {
      final todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final resp = await http.post(
        Uri.parse(_url('/api/qr/generate-qr')),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'employeeId': widget.employeeId,
          'date': todayDate,
        }),
      ).timeout(const Duration(seconds: 10));

      final body = jsonDecode(resp.body);
      if (resp.statusCode == 200 && body['success'] == true) {
        setState(() {
          qrToken = body['qrToken'];
          qrExpiresAt = DateTime.parse(body['expiresAt']);
        });
        _startStatusPolling();
      } else {
        await _showInfoDialog('Failed', body['message'] ?? 'Could not generate QR.');
      }
    } catch (e) {
      await _showInfoDialog('Error', 'Request failed: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _startStatusPolling() {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _checkQrStatus();
    });
  }

  Future<void> _checkQrStatus() async {
    if (qrToken == null) return;

    if (qrExpiresAt != null && DateTime.now().isAfter(qrExpiresAt!)) {
      _statusTimer?.cancel();
      setState(() {
        qrToken = null;
        qrExpiresAt = null;
      });
      await _showInfoDialog('QR Expired', 'Your QR has expired. Please generate again.');
      return;
    }

    try {
      final resp = await http.post(
        Uri.parse(_url('/api/lunch/food-qr/status')),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'qrToken': qrToken}),
      ).timeout(const Duration(seconds: 10));

      final body = jsonDecode(resp.body);
      if (resp.statusCode == 200 && body['scanned'] == true) {
        _statusTimer?.cancel();
        setState(() {
          qrToken = null;
          qrExpiresAt = null;
        });
        await _showInfoDialog('Scanned', 'Your QR has been scanned and 1 coupon deducted.');
      }
    } catch (_) {
      // ignore polling errors
    }
  }

  Future<void> _cancelQr() async {
    if (qrToken == null) return;
    setState(() => isLoading = true);
    try {
      final resp = await http.post(
        Uri.parse(_url('/api/lunch/food-qr/cancel')),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'employeeId': widget.employeeId, 'qrToken': qrToken}),
      ).timeout(const Duration(seconds: 10));

      final body = jsonDecode(resp.body);
      if (resp.statusCode == 200 && body['success'] == true) {
        _statusTimer?.cancel();
        setState(() {
          qrToken = null;
          qrExpiresAt = null;
        });
        await _showInfoDialog('Cancelled', 'QR request cancelled.');
      } else {
        await _showInfoDialog('Failed', body['message'] ?? 'Could not cancel QR.');
      }
    } catch (e) {
      await _showInfoDialog('Error', 'Cancel failed: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ------------------ UI Helpers ------------------
  Widget _quantitySelector({required int value, required ValueChanged<int> onChanged}) {
    return Row(
      children: [
        const Text('Quantity:'),
        const SizedBox(width: 10),
        DropdownButton<int>(
          value: value,
          items: List.generate(10, (i) => i + 1)
              .map((e) => DropdownMenuItem(value: e, child: Text('$e')))
              .toList(),
          onChanged: (val) => onChanged(val ?? 1),
        ),
      ],
    );
  }

  Widget _orderTypeSelector({String? value, required ValueChanged<String?> onChanged}) {
    return Row(
      children: [
        const Text('Order Type:'),
        const SizedBox(width: 10),
        DropdownButton<String>(
          value: value,
          hint: const Text('Select'),
          items: ['dineIn', 'cabin']
              .map((e) => DropdownMenuItem(
              value: e, child: Text(e == 'dineIn' ? 'Dine In' : 'Order in Cabin')))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _timePickerRow({
    required String label,
    required TimeOfDay? time,
    required ValueChanged<TimeOfDay?> onPick,
  }) {
    return Row(
      children: [
        Text('$label: '),
        TextButton(
          onPressed: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            if (picked != null) onPick(picked);
          },
          child: Text(time == null ? 'Select Time' : time.format(context)),
        ),
      ],
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _format24Hour(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('HH:mm').format(dt);
  }

  Future<void> _showInfoDialog(String title, String message) {
    return showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expired = qrExpiresAt != null && DateTime.now().isAfter(qrExpiresAt!);
    return Scaffold(
      appBar: AppBar(title: const Text('Buy Lunch')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator()
              : SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.emoji_food_beverage),
                  label: const Text('Fruit Lunch'),
                  style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: _showFruitLunchOrderDialog,
                ),
                const SizedBox(height: 18),
                if (qrToken == null) ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.restaurant),
                    label: const Text('Food Lunch'),
                    style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    onPressed: _showFoodLunchOrderDialog,
                  ),
                ] else ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Regenerate QR'),
                    style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    onPressed: _generateOrRegenerateQr,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Show this QR to admin. It is valid for one scan only.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  if (qrExpiresAt != null)
                    Text(
                      'Expires at: ${DateFormat.yMd().add_jm().format(qrExpiresAt!)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(height: 8),
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(12),
                    child: QrImageView(
                      data: qrToken ?? '',
                      version: QrVersions.auto,
                      size: 200.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: expired ? null : _checkQrStatus,
                        icon: const Icon(Icons.check),
                        label: const Text('Waiting for admin scan'),
                        style: ElevatedButton.styleFrom(minimumSize: const Size(160, 40)),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: _cancelQr,
                        child: const Text('Cancel QR'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
