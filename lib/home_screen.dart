import 'package:flutter/material.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:cloud_firestore/cloud_firestore.dart';



class Bike {

  final String id;

  final String name;

  final double pricePerDay;

  final double pricePerHour;

  final String imageUrl;

  final bool isAvailable; // New field to check status



  Bike({

    required this.id,

    required this.name,

    required this.pricePerDay,

    required this.pricePerHour,

    required this.imageUrl,

    required this.isAvailable, // Updated constructor

  });

}



class HomeScreen extends StatelessWidget {

  const HomeScreen({super.key});



  @override

  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;



    return Scaffold(

      appBar: AppBar(

        title: const Text('Yātrika'),

        leading: IconButton(

          icon: const Icon(Icons.person),

          onPressed: () {

            Navigator.of(context).pushNamed('/profile');

          },

        ),

        actions: [

          IconButton(

            icon: const Icon(Icons.logout),

            onPressed: () {

              FirebaseAuth.instance.signOut();

              Navigator.of(context).pushReplacementNamed('/auth');

            },

          ),

        ],

      ),

      body: StreamBuilder<QuerySnapshot>(

// REMOVED: The 'where' clause to show all bikes

        stream: FirebaseFirestore.instance.collection('bikes').snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {

            return const Center(child: CircularProgressIndicator());

          }

          if (snapshot.hasError) {

            return const Center(child: Text('Something went wrong.'));

          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {

            return const Center(child: Text('No bikes found.'));

          }



          final bikes = snapshot.data!.docs.map((doc) {

            final data = doc.data() as Map<String, dynamic>;

            return Bike(

              id: doc.id,

              name: data['name'] ?? 'Bike',

              pricePerDay: (data['price_per_day'] as num?)?.toDouble() ?? 0.0,

              pricePerHour: (data['price_per_hour'] as num?)?.toDouble() ?? 0.0,

              imageUrl: data['image_url'] ?? 'https://via.placeholder.com/150',

              isAvailable: data['is_available'] ?? true, // Get availability status

            );

          }).toList();



          return GridView.builder(

            padding: const EdgeInsets.all(16.0),

            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(

              crossAxisCount: 2,

              crossAxisSpacing: 16.0,

              mainAxisSpacing: 16.0,

              childAspectRatio: 0.75,

            ),

            itemCount: bikes.length,

            itemBuilder: (context, index) {

              final bike = bikes[index];

              return _buildBikeCard(context, bike);

            },

          );

        },

      ),

    );

  }



  Widget _buildBikeCard(BuildContext context, Bike bike) {

    return GestureDetector(

      onTap: bike.isAvailable

          ? () {

        Navigator.of(context).pushNamed('/bike-details', arguments: bike);

      }

          : null, // Disable tap if not available

      child: Card(

        shape: RoundedRectangleBorder(

          borderRadius: BorderRadius.circular(15.0),

        ),

        elevation: 6,

        child: Stack( // Use a Stack to layer the "Unavailable" text

          fit: StackFit.expand,

          children: [

            Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Expanded(

                  child: Hero(

                    tag: bike.id,

                    child: ClipRRect(

                      borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),

                      child: Image.network(

                        bike.imageUrl,

                        fit: BoxFit.cover,

                        width: double.infinity,

                      ),

                    ),

                  ),

                ),

                Padding(

                  padding: const EdgeInsets.all(12.0),

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Text(

                        bike.name,

                        style: const TextStyle(

                          fontWeight: FontWeight.bold,

                          fontSize: 16,

                        ),

                      ),

                      const SizedBox(height: 4),

                      Row(

                        children: [

                          Icon(Icons.access_time, size: 16, color: Colors.grey[700]),

                          const SizedBox(width: 4),

                          Text(

                            '₹${bike.pricePerHour.toStringAsFixed(0)}/hr',

                            style: TextStyle(

                              color: Colors.grey[700],

                              fontSize: 14,

                            ),

                          ),

                        ],

                      ),

                      const SizedBox(height: 2),

                      Row(

                        children: [

                          Icon(Icons.calendar_today, size: 16, color: Colors.grey[700]),

                          const SizedBox(width: 4),

                          Text(

                            '₹${bike.pricePerDay.toStringAsFixed(0)}/day',

                            style: TextStyle(

                              color: Colors.grey[700],

                              fontSize: 14,

                            ),

                          ),

                        ],

                      ),

                    ],

                  ),

                ),

              ],

            ),

            if (!bike.isAvailable) // Conditionally show the overlay

              Container(

                decoration: BoxDecoration(

                  color: Colors.black.withOpacity(0.5),

                  borderRadius: BorderRadius.circular(15.0),

                ),

                child: const Center(

                  child: Text(

                    'UNAVAILABLE',

                    style: TextStyle(

                      color: Colors.white,

                      fontWeight: FontWeight.bold,

                      fontSize: 18,

                    ),

                  ),

                ),

              ),

          ],

        ),

      ),

    );

  }

}