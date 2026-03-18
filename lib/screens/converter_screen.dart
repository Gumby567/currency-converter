import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _amountController = TextEditingController();

  double _currentRate = 1.00;
  double _result = 0.0;
  bool _isEurToUsd = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _refreshRate();
  }

  Future<void> _refreshRate() async {
    setState(() => _isLoading = true);
    try {
      String base = _isEurToUsd ? 'EUR' : 'USD';
      String target = _isEurToUsd ? 'USD' : 'EUR';
      double rate = await _apiService.fetchRate(base, target);
      setState(() {
        _currentRate = rate;
        _calculateConversion();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Could not update rates.')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _calculateConversion() {
    double input = double.tryParse(_amountController.text) ?? 0.0;
    setState(() {
      _result = input * _currentRate;
    });
  }

  void _toggleDirection() {
    setState(() {
      _isEurToUsd = !_isEurToUsd;
      _amountController.clear();
      _result = 0.0;
    });
    _refreshRate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Currency Pro'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            onPressed: _refreshRate,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEurToUsd ? "EUR to USD" : "USD to EUR",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Current Rate: 1.00 = ${_currentRate.toStringAsFixed(4)}",
              style: const TextStyle(color: Colors.grey, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Enter Amount (${_isEurToUsd ? "EUR" : "USD"})',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.attach_money),
              ),
              onChanged: (value) => _calculateConversion(),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _toggleDirection,
              icon: const Icon(Icons.swap_horiz),
              label: const Text("Switch Direction"),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.indigo.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text("Converted Amount", style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    "${_result.toStringAsFixed(2)} ${_isEurToUsd ? "USD" : "EUR"}",
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

