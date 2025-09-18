import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardOverviewScreen extends StatelessWidget {
  const DashboardOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Please log in.'));
    }

    // Fetch data for metrics
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('bikes').where('vendor_id', isEqualTo: user.uid).snapshots(),
      builder: (context, bikesSnapshot) {
        if (bikesSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final totalBikes = bikesSnapshot.data?.docs.length ?? 0;

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('bookings').where('vendor_id', isEqualTo: user.uid).snapshots(),
          builder: (context, bookingsSnapshot) {
            if (bookingsSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final totalBookings = bookingsSnapshot.data?.docs.length ?? 0;
            final recentBookings = bookingsSnapshot.data?.docs
                .map((doc) => doc.data() as Map<String, dynamic>)
                .toList();

            double totalRevenue = 0;
            if (recentBookings != null) {
              for (var booking in recentBookings) {
                totalRevenue += (booking['total_price'] ?? 0);
              }
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Business at a Glance',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildMetricCard(context, 'Total Bikes', totalBikes.toString(), Icons.two_wheeler),
                      const SizedBox(width: 20),
                      _buildMetricCard(context, 'Total Bookings', totalBookings.toString(), Icons.menu_book),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildMetricCard(context, 'Total Revenue', '₹${totalRevenue.toStringAsFixed(2)}', Icons.payments, isLarge: true),
                  const SizedBox(height: 30),
                  Text(
                    'Upcoming Bookings',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  if (recentBookings!.isEmpty)
                    const Center(child: Text('No upcoming bookings.'))
                  else
                    _buildUpcomingBookings(context, recentBookings),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value, IconData icon, {bool isLarge = false}) {
    return Expanded(
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 36, color: Theme.of(context).primaryColor),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: isLarge
                    ? Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)
                    : Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingBookings(BuildContext context, List<Map<String, dynamic>> bookings) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: bookings.length > 3 ? 3 : bookings.length, // Show up to 3 recent bookings
        itemBuilder: (context, index) {
          final booking = bookings[index];
          final startDate = (booking['start_date'] as Timestamp).toDate();
          return Column(
            children: [
              _BookingTile(
                customerName: booking['customer_name'] ?? 'Unknown',
                bikeName: booking['bike_name'] ?? 'Bike',
                date: '${startDate.day}/${startDate.month} ${startDate.hour}:${startDate.minute}',
              ),
              if (index < bookings.length - 1) const Divider(height: 0),
            ],
          );
        },
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  final String customerName;
  final String bikeName;
  final String date;

  const _BookingTile({
    required this.customerName,
    required this.bikeName,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFFF5722),
        child: Icon(Icons.person, color: Colors.white),
      ),
      title: Text(customerName, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(bikeName),
      trailing: Text(date, style: const TextStyle(color: Colors.grey)),
    );
  }
}