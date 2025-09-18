import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import for date formatting
import 'package:yatrika_app/home_screen.dart'; // To get the Bike model

enum RentalType { hourly, daily }

class BikeDetailsScreen extends StatefulWidget {
  final Bike bike;

  const BikeDetailsScreen({super.key, required this.bike});

  @override
  State<BikeDetailsScreen> createState() => _BikeDetailsScreenState();
}

class _BikeDetailsScreenState extends State<BikeDetailsScreen> {
  RentalType _selectedRentalType = RentalType.daily;
  int _duration = 1;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  static const Color primaryOrange = Color(0xFFF57C00);
  static const Color darkGray = Color(0xFF424242);
  static const Color lightGray = Color(0xFFEEEEEE);

  Future<void> _showDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _showTimePicker() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGray,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: darkGray),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: widget.bike.id,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Image.network(
                  widget.bike.imageUrl,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.bike.name,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: darkGray,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildPriceText(
                          '₹${widget.bike.pricePerDay.toStringAsFixed(0)}', 'per day', context),
                      _buildPriceText(
                          '₹${widget.bike.pricePerHour.toStringAsFixed(0)}', 'per hour', context),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Select Rental Type',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkGray),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<RentalType>(
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: primaryOrange,
                      selectedForegroundColor: Colors.white,
                      foregroundColor: darkGray,
                      side: const BorderSide(color: Colors.transparent),
                    ),
                    segments: const <ButtonSegment<RentalType>>[
                      ButtonSegment<RentalType>(
                        value: RentalType.hourly,
                        label: Text('Hourly'),
                        icon: Icon(Icons.access_time),
                      ),
                      ButtonSegment<RentalType>(
                        value: RentalType.daily,
                        label: Text('Daily'),
                        icon: Icon(Icons.calendar_today),
                      ),
                    ],
                    selected: {_selectedRentalType},
                    onSelectionChanged: (Set<RentalType> newSelection) {
                      setState(() {
                        _selectedRentalType = newSelection.first;
                        _duration = 1;
                      });
                    },
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Date',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkGray),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showDatePicker,
                        icon: const Icon(Icons.calendar_today, color: primaryOrange),
                        label: Text(
                          DateFormat('MMM dd, yyyy').format(_selectedDate),
                          style: const TextStyle(color: darkGray),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: lightGray,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Time',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkGray),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showTimePicker,
                        icon: const Icon(Icons.access_time, color: primaryOrange),
                        label: Text(
                          _selectedTime.format(context),
                          style: const TextStyle(color: darkGray),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: lightGray,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Select Duration',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkGray),
                  ),
                  const SizedBox(height: 10),
                  _buildDurationStepper(),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: () {
                      final double totalPrice = _calculateTotalPrice();
                      Navigator.of(context).pushNamed(
                        '/booking',
                        arguments: {
                          'bike': widget.bike,
                          'rental_type': _selectedRentalType.name,
                          'duration': _duration,
                          'total_price': totalPrice,
                          'start_date': _selectedDate.toIso8601String(),
                          'start_time': _selectedTime.format(context),
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryOrange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Book Now - Total: ₹${_calculateTotalPrice().toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceText(String price, String label, BuildContext context) {
    return Column(
      children: [
        Text(
          price,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: primaryOrange,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildDurationStepper() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () {
            if (_duration > 1) {
              setState(() {
                _duration--;
              });
            }
          },
          icon: const Icon(Icons.remove_circle),
          iconSize: 40,
          color: primaryOrange,
        ),
        const SizedBox(width: 15),
        Text(
          '$_duration ${_selectedRentalType.name.toUpperCase()}',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: darkGray),
        ),
        const SizedBox(width: 15),
        IconButton(
          onPressed: () {
            setState(() {
              _duration++;
            });
          },
          icon: const Icon(Icons.add_circle),
          iconSize: 40,
          color: primaryOrange,
        ),
      ],
    );
  }

  double _calculateTotalPrice() {
    return _selectedRentalType == RentalType.daily
        ? widget.bike.pricePerDay * _duration
        : widget.bike.pricePerHour * _duration;
  }
}