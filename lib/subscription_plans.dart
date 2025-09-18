import 'package:flutter/material.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  const SubscriptionPlansScreen({super.key});

  @override
  State<SubscriptionPlansScreen> createState() => _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  String? _selectedPlan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Plan'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Unlock your full potential as a vendor!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              _buildPlanCard(
                context,
                title: 'Basic Plan',
                price: '₹500',
                pricePeriod: 'per month',
                features: [
                  'List up to 5 bikes',
                  'Basic booking management',
                  'Standard support',
                  'Access to rental history',
                ],
                planName: 'basic',
                isPopular: false,
              ),
              const SizedBox(height: 30),
              _buildPlanCard(
                context,
                title: 'Pro Plan',
                price: '₹1500',
                pricePeriod: 'per month',
                features: [
                  'List up to 20 bikes',
                  'Advanced booking tools',
                  'Priority support',
                  'Detailed analytics dashboard',
                  'Rental history with reports',
                ],
                planName: 'pro',
                isPopular: true,
              ),
              const SizedBox(height: 40),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _selectedPlan != null
                      ? () {
                    Navigator.of(context).pushNamed('/vendor-payment', arguments: {
                      'plan': _selectedPlan,
                      'amount': _selectedPlan == 'basic' ? 500.0 : 1500.0,
                    });
                  }
                      : null,
                  child: const Text('Proceed to Payment'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(
      BuildContext context, {
        required String title,
        required String price,
        required String pricePeriod,
        required List<String> features,
        required String planName,
        required bool isPopular,
      }) {
    final isSelected = _selectedPlan == planName;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlan = planName;
        });
      },
      child: Card(
        elevation: isSelected ? 12 : 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: isSelected
              ? BorderSide(color: Theme.of(context).primaryColor, width: 3)
              : isPopular
              ? BorderSide(color: Theme.of(context).primaryColor, width: 3)
              : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isPopular)
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Most Popular',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isPopular ? Theme.of(context).primaryColor : Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: price,
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isPopular ? Theme.of(context).primaryColor : Colors.black,
                        ),
                      ),
                      TextSpan(
                        text: pricePeriod,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: features
                    .map(
                      (feature) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            feature,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}