import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:yatrika_app/firebase_options.dart';

// Import all screens for the application
import 'package:yatrika_app/splash_screen.dart';
import 'package:yatrika_app/onboarding_screen.dart';
import 'package:yatrika_app/auth_screen.dart';
import 'package:yatrika_app/home_screen.dart';
import 'package:yatrika_app/bike_details_screen.dart';
import 'package:yatrika_app/booking_screen.dart';
import 'package:yatrika_app/payment_screen.dart';
import 'package:yatrika_app/confirmation_screen.dart';
import 'package:yatrika_app/profile_screen.dart';
import 'package:yatrika_app/vendor_dashboard.dart';
import 'package:yatrika_app/vendor_registration_screen.dart';
import 'package:yatrika_app/subscription_plans.dart';
import 'package:yatrika_app/vendor_payment_screen.dart';
import 'package:yatrika_app/vendor_profile_screen.dart';

// The Bike class is needed for the onGenerateRoute, so we import the file that contains it.
import 'package:yatrika_app/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryOrange = Color(0xFFFF5722);
    const Color accentOrange = Color(0xFFFF9800);

    return MaterialApp(
      title: 'Yātrika',
      theme: ThemeData(
        primarySwatch: buildMaterialColor(primaryOrange),
        primaryColor: primaryOrange,
        hintColor: accentOrange,
        scaffoldBackgroundColor: const Color(0xFFFBFBFB),
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme.apply(
            bodyColor: const Color(0xFF333333),
            displayColor: primaryOrange,
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: primaryOrange,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: primaryOrange,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: primaryOrange,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: primaryOrange, width: 2),
          ),
          labelStyle: TextStyle(color: Colors.grey[600]),
          hintStyle: TextStyle(color: Colors.grey[400]),
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/auth': (context) => const AuthScreen(),
        '/home': (context) => const HomeScreen(),
        '/booking': (context) => const BookingScreen(),
        '/payment': (context) => const PaymentScreen(),
        '/confirmation': (context) => const ConfirmationScreen(),
        '/profile': (context) => const ProfileScreen(),

        // Vendor-specific routes
        '/vendor-dashboard': (context) => const VendorDashboard(),
        '/vendor-registration': (context) => const VendorRegistrationScreen(),
        '/subscription-plans': (context) => const SubscriptionPlansScreen(),
        '/vendor-payment': (context) => const VendorPaymentScreen(),
        '/vendor-profile': (context) => const VendorProfileScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/bike-details') {
          final args = settings.arguments as Bike;
          return MaterialPageRoute(
            builder: (context) {
              return BikeDetailsScreen(bike: args);
            },
          );
        }
        return null;
      },
    );
  }

  MaterialColor buildMaterialColor(Color color) {
    List strengths = <double>[.05];
    Map<int, Color> swatch = {};
    final int r = color.red, g = color.green, b = color.blue;
    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }
    for (var strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    }
    return MaterialColor(color.value, swatch);
  }
}