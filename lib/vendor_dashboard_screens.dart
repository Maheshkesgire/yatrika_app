import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Define the enum outside of the class
enum RentalType { hourly, daily }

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

class ManageInventoryScreen extends StatefulWidget {
  const ManageInventoryScreen({super.key});

  @override
  State<ManageInventoryScreen> createState() => _ManageInventoryScreenState();
}

class _ManageInventoryScreenState extends State<ManageInventoryScreen> {
  final user = FirebaseAuth.instance.currentUser;

  // New method to toggle bike availability
  Future<void> _toggleAvailability(String bikeId, bool currentValue) async {
    try {
      await FirebaseFirestore.instance.collection('bikes').doc(bikeId).update({
        'is_available': !currentValue,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Bike status updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update bike status.')),
        );
      }
    }
  }

  Future<void> _addBike() async {
    final nameController = TextEditingController();
    final pricePerDayController = TextEditingController();
    final pricePerHourController = TextEditingController();
    final imageUrlController = TextEditingController(text: 'https://via.placeholder.com/150');

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add a New Bike'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Bike Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pricePerDayController,
                  decoration: const InputDecoration(labelText: 'Price per Day'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pricePerHourController,
                  decoration: const InputDecoration(labelText: 'Price per Hour'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: imageUrlController,
                  decoration: const InputDecoration(labelText: 'Image URL'),
                  readOnly: true,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && pricePerDayController.text.isNotEmpty && pricePerHourController.text.isNotEmpty) {
                  Navigator.of(context).pop({
                    'name': nameController.text,
                    'price_per_day': double.tryParse(pricePerDayController.text) ?? 0.0,
                    'price_per_hour': double.tryParse(pricePerHourController.text) ?? 0.0,
                    'is_available': true,
                    'image_url': imageUrlController.text,
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields.')),
                  );
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (result != null && user != null) {
      try {
        await FirebaseFirestore.instance.collection('bikes').add({
          'vendor_id': user?.uid,
          'name': result['name'],
          'price_per_day': result['price_per_day'],
          'price_per_hour': result['price_per_hour'],
          'is_available': result['is_available'],
          'image_url': result['image_url'],
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bike added successfully!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to add bike.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Center(child: Text('Please log in to manage inventory.'));
    }

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('bikes').where('vendor_id', isEqualTo: user?.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong.'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('No bikes added yet.', style: TextStyle(fontSize: 18)),
                  SizedBox(height: 10),
                  Text('Tap the + button to add your first bike.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          final bikes = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: bikes.length,
            itemBuilder: (context, index) {
              final bikeDoc = bikes[index];
              final bike = bikeDoc.data() as Map<String, dynamic>;
              final bool isAvailable = bike['is_available'] ?? true;

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Image.network(bike['image_url'] ?? 'https://via.placeholder.com/150', width: 60, fit: BoxFit.cover),
                  title: Text(bike['name'] ?? 'Bike', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Day: ₹${(bike['price_per_day'] ?? 0.0).toStringAsFixed(2)} | Hour: ₹${(bike['price_per_hour'] ?? 0.0).toStringAsFixed(2)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(isAvailable ? 'Available' : 'Unavailable',
                          style: TextStyle(
                            color: isAvailable ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          )),
                      Switch(
                        value: isAvailable,
                        onChanged: (bool value) {
                          _toggleAvailability(bikeDoc.id, isAvailable);
                        },
                        activeColor: Colors.green,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addBike,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Please log in to view bookings.'));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('bookings').where('vendor_id', isEqualTo: user.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Something went wrong.'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No bookings found.', style: TextStyle(fontSize: 18)));
        }

        final bookings = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final booking = bookings[index].data() as Map<String, dynamic>;
            final customerId = booking['customer_id'] as String;

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(customerId).get(),
              builder: (context, customerSnapshot) {
                if (customerSnapshot.connectionState == ConnectionState.waiting) {
                  return const ListTile(
                    title: Text('Loading customer details...'),
                    leading: CircularProgressIndicator(),
                  );
                }
                if (customerSnapshot.hasError || !customerSnapshot.hasData || !customerSnapshot.data!.exists) {
                  return const ListTile(
                    title: Text('Customer Not Found'),
                    subtitle: Text('Details unavailable'),
                  );
                }

                final customerData = customerSnapshot.data!.data() as Map<String, dynamic>;
                final customerName = customerData['name'] ?? customerData['email'] ?? 'Unknown User';
                final customerPhone = customerData['phone_number'] ?? 'N/A';

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text('Booked by: $customerName', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bike: ${booking['bike_name'] ?? 'N/A'}'),
                        Text('Contact: $customerPhone'),
                        Text('Rental Type: ${booking['rental_type'] ?? 'N/A'}'),
                        Text('Total Price: ₹${(booking['total_price'] ?? 0).toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}


class SubscriptionManagementScreen extends StatelessWidget {
  const SubscriptionManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Please log in.'));
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Something went wrong.'));
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text('No user data found.'));
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>?;
        final plan = userData?['subscription_plan'] ?? 'No Plan';
        final status = userData?['subscription_status'] ?? 'Inactive';

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Icon(Icons.subscriptions, size: 50, color: Colors.green),
                      const SizedBox(height: 10),
                      Text('Current Plan: ${plan.toUpperCase()}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Text('Status: ${status.toUpperCase()}', style: TextStyle(color: status == 'active' ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed('/subscription-plans');
                        },
                        child: const Text('Change Plan'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: const ListTile(
                  leading: Icon(Icons.history),
                  title: Text('Payment History'),
                  trailing: Icon(Icons.arrow_forward_ios),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}