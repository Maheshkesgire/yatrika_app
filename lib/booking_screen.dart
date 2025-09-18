import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:yatrika_app/home_screen.dart';



class BookingScreen extends StatefulWidget {

  const BookingScreen({super.key});



  @override

  State<BookingScreen> createState() => _BookingScreenState();

}



class _BookingScreenState extends State<BookingScreen> {

  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();

  final _phoneController = TextEditingController();



  Future<void> _processBooking(

      Bike bike, String rentalType, int duration, double totalPrice) async {

// Validate form fields

    if (!_formKey.currentState!.validate()) {

      return;

    }



    setState(() {

      _isLoading = true;

    });



    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {

      setState(() {

        _isLoading = false;

      });

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text('You must be logged in to book a bike.')),

      );

      return;

    }



    try {

// Get vendor ID from the bike's data

      final bikeDoc = await FirebaseFirestore.instance.collection('bikes').doc(bike.id).get();

      final vendorId = bikeDoc.data()?['vendor_id'] ?? 'unknown_vendor';



// Save customer info to their user profile (for future use)

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({

        'name': _nameController.text.trim(),

        'phone_number': _phoneController.text.trim(),

      }, SetOptions(merge: true));



// Create the new booking document

      await FirebaseFirestore.instance.collection('bookings').add({

        'customer_id': user.uid,

        'vendor_id': vendorId,

        'bike_id': bike.id,

        'bike_name': bike.name,

        'rental_type': rentalType,

        'rental_duration': duration,

        'total_price': totalPrice,

        'start_date': Timestamp.now(),

        'end_date': Timestamp.fromMicrosecondsSinceEpoch(

            Timestamp.now().microsecondsSinceEpoch +

                (rentalType == 'daily' ? duration * 86400000000 : duration * 3600000000)

        ),

        'status': 'upcoming',

        'customer_name': _nameController.text.trim(), // Storing name directly in booking

        'customer_phone': _phoneController.text.trim(), // Storing phone directly in booking

      });



      if (mounted) {

        Navigator.of(context).pushReplacementNamed('/confirmation', arguments: {

          'bike_name': bike.name,

          'total_price': totalPrice,

        });

      }

    } catch (e) {

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(content: Text('Booking failed. Please try again.')),

        );

      }

    } finally {

      if (mounted) {

        setState(() {

          _isLoading = false;

        });

      }

    }

  }



  @override

  void dispose() {

    _nameController.dispose();

    _phoneController.dispose();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final bike = args['bike'] as Bike;

    final rentalType = args['rental_type'] as String;

    final duration = args['duration'] as int;

    final totalPrice = args['total_price'] as double;



    return Scaffold(

      appBar: AppBar(

        title: const Text('Confirm Booking'),

      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(24.0),

        child: Form(

          key: _formKey,

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

              Text(

                'Review Your Order',

                style: Theme.of(context).textTheme.headlineMedium?.copyWith(

                  fontWeight: FontWeight.bold,

                  color: Theme.of(context).primaryColor,

                ),

              ),

              const SizedBox(height: 20),

              Card(

                elevation: 4,

                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

                child: Padding(

                  padding: const EdgeInsets.all(20.0),

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Text(

                        bike.name,

                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),

                      ),

                      const SizedBox(height: 10),

                      _buildDetailRow('Rental Type:', rentalType.toUpperCase()),

                      _buildDetailRow('Duration:', '$duration $rentalType'),

                      _buildDetailRow('Total Price:', '₹${totalPrice.toStringAsFixed(2)}'),

                    ],

                  ),

                ),

              ),

              const SizedBox(height: 30),

              Text(

                'Your Details',

                style: Theme.of(context).textTheme.headlineSmall?.copyWith(

                  fontWeight: FontWeight.bold,

                  color: Theme.of(context).primaryColor,

                ),

              ),

              const SizedBox(height: 10),

              TextFormField(

                controller: _nameController,

                decoration: const InputDecoration(

                  labelText: 'Full Name',

                  prefixIcon: Icon(Icons.person),

                ),

                validator: (value) {

                  if (value == null || value.isEmpty) {

                    return 'Please enter your full name';

                  }

                  return null;

                },

              ),

              const SizedBox(height: 15),

              TextFormField(

                controller: _phoneController,

                decoration: const InputDecoration(

                  labelText: 'Phone Number',

                  prefixIcon: Icon(Icons.phone),

                ),

                keyboardType: TextInputType.phone,

                validator: (value) {

                  if (value == null || value.isEmpty) {

                    return 'Please enter your phone number';

                  }

                  return null;

                },

              ),

              const SizedBox(height: 30),

              if (_isLoading)

                const Center(child: CircularProgressIndicator())

              else

                ElevatedButton(

                  onPressed: () => _processBooking(bike, rentalType, duration, totalPrice),

                  child: const Text('Confirm Booking'),

                ),

            ],

          ),

        ),

      ),

    );

  }



  Widget _buildDetailRow(String label, String value) {

    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 8.0),

      child: Row(

        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),

          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

        ],

      ),

    );

  }

}