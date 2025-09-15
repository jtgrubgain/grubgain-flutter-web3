import 'package:flutter/material.dart';
import 'package:flutter_paygateglobal/flutter_paygateglobal.dart';
import 'package:flutter_paygateglobal/paygate/config/paygate_config.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _phoneController = TextEditingController();
  bool _loading = false;
  bool _verifying = false;
  String _status = '';
  String _provider = 'MoovAfrica';
  double _amount = 1000;
  NewTransactionResponse? _transactionResponse;
  Transaction? _transaction;

  @override
  void initState() {
    super.initState();
    // Initialize with testing API key

    _phoneController.text = "9415897450";
    Paygate.init(apiKey: "test-api-key-12345678-1234-1234-1234-123456789012", apiVersion: PaygateVersion.v1);
  }

  void _pay() async {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Enter phone number")));
      print("Payment aborted: Phone number is empty");
      return;
    }

    setState(() {
      _loading = true;
      _status = 'Processing payment...';
      _transactionResponse = null;
      _transaction = null;
    });

    print("Initiating payment...");
    print("Phone: ${_phoneController.text}");
    print("Provider: $_provider");
    print("Amount: $_amount");

    try {
      final NewTransactionResponse response = await Paygate.payV1(
        phoneNumber: _phoneController.text,
        provider: _provider == "MoovAfrica" ? PaygateProvider.moovMoney : PaygateProvider.tmoney,
        amount: _amount,
        description: "Test Payment via Flutter PayGate Global",
      );

      print("Payment response received:");
      print("TX Reference: ${response.txReference}");
      print("Identifier: ${response.identifier}");
      print("Status: ${response.status}");
      print("Success: ${response.ok}");
      print("Exception (if any): ${response.exception}");

      setState(() {
        _loading = false;
        _transactionResponse = response;
        _status = 'Transaction Initiated. TX Ref: ${response.txReference}';
      });
    } catch (e, stackTrace) {
      print("Payment error caught: $e");
      print(stackTrace);

      setState(() {
        _loading = false;
        _status = 'Payment Error ❌: $e';
      });

      print(_status);
    }
  }

  void _verify() async {
    if (_transactionResponse == null) return;

    setState(() {
      _verifying = true;
      _status = 'Verifying transaction...';
    });

    try {
      final transaction = await _transactionResponse!.verify();
      setState(() {
        _verifying = false;
        _transaction = transaction;
        switch (transaction.status) {
          case TransactionStatus.done:
            _status = 'Payment Successful ✅';
            break;
          case TransactionStatus.waiting:
            _status = 'Payment Pending ⏳';
            break;
          case TransactionStatus.canceled:
            _status = 'Payment Failed ❌';
            break;
          default:
            _status = 'Unknown status';
        }
      });
    } catch (e) {
      setState(() {
        _verifying = false;
        _status = 'Verification Error ❌: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PayGate Global Payment'), elevation: 0, backgroundColor: Colors.blueAccent),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _provider,
                        items: ['MoovAfrica', 'TMoney'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (value) {
                          setState(() {
                            _provider = value!;
                          });
                        },
                        decoration: const InputDecoration(labelText: 'Select Provider', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: _amount.toString(),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Amount', prefixIcon: Icon(Icons.money), border: OutlineInputBorder()),
                        onChanged: (value) {
                          _amount = double.tryParse(value) ?? 0;
                        },
                      ),
                      const SizedBox(height: 20),
                      _loading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: _pay,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 50),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Pay Now', style: TextStyle(fontSize: 16)),
                            ),
                      const SizedBox(height: 16),
                      _transactionResponse != null
                          ? _verifying
                                ? const CircularProgressIndicator()
                                : ElevatedButton(
                                    onPressed: _verify,
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(double.infinity, 50),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    child: const Text('Verify Payment', style: TextStyle(fontSize: 16)),
                                  )
                          : const SizedBox.shrink(),
                      const SizedBox(height: 16),
                      Text(
                        _status,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _status.contains('Successful') ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
