import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VendorPaymentScreen extends StatefulWidget {
  const VendorPaymentScreen({super.key});

  @override
  State<VendorPaymentScreen> createState() => _VendorPaymentScreenState();
}

class _VendorPaymentScreenState extends State<VendorPaymentScreen> {
  bool _isProcessing = false;

  Future<void> _processPayment(String? planName) async {
    setState(() {
      _isProcessing = true;
    });

    // Simulate a payment process
    await Future.delayed(const Duration(seconds: 2));

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Update Firestore to reflect the successful subscription
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'subscription_status': 'active',
          'subscription_plan': planName,
          'subscription_start_date': Timestamp.now(),
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Payment successful! Redirecting to dashboard.')),
          );
          Navigator.of(context).pushReplacementNamed('/vendor-dashboard');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment failed. Please try again.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access the arguments passed from the previous screen
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String? planName = args?['plan'];
    final double? amount = args?['amount'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.payment, size: 100, color: Colors.blue),
            const SizedBox(height: 20),
            Text(
              'You are about to pay for the ${planName?.toUpperCase() ?? 'Selected'} Plan',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Amount: ₹${amount?.toStringAsFixed(2) ?? '0.00'}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            if (_isProcessing)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: () => _processPayment(planName),
                child: const Text('Confirm Payment'),
              ),
          ],
        ),
      ),
    );
  }
}