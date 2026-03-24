import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmmate/firebase_options.dart';
import 'package:farmmate/src/pages/Home_pages/Buyer_HomeScreen/Buyer_Main_Home.dart';
import 'package:farmmate/src/pages/Home_pages/Farmers_HomeScreen/Farmers_Main_Home.dart';
import 'package:farmmate/src/pages/Landing_pages/welcome.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FarmMateApp());
}

class FarmMateApp extends StatelessWidget {
  const FarmMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: const TextTheme(
          bodyMedium: TextStyle(
              color: Color.fromRGBO(0, 0, 0, 1.0),
              fontFamily: "Poppins-SemiBold"),
          bodySmall: TextStyle(
              fontSize: 12,
              color: Color.fromRGBO(255, 255, 255, 1.0),
              fontFamily: "Poppins-SemiBold"),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            elevation: const MaterialStatePropertyAll(11),
            backgroundColor: const MaterialStatePropertyAll(
                Color.fromRGBO(51, 114, 51, 1.0)),
          ),
        ),
      ),
      home: const SplashScreen(), // Start with SplashScreen
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(milliseconds: 1000)); // splash delay
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // User is already logged in — check their role from Firestore
      final farmerDoc = await FirebaseFirestore.instance
          .collection('CropMain')
          .where('FarmerUID', isEqualTo: user.uid)
          .limit(1)
          .get();
      if (!mounted) return;
      if (farmerDoc.docs.isNotEmpty) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const FarmersMainHome()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BuyerMainHome()),
        );
      }
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const welcome()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              'FarmMate',
              style: TextStyle(
                fontSize: 32,
                color: Color.fromRGBO(51, 114, 51, 1.0),
                fontFamily: 'Poppins-SemiBold',
              ),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(
              color: Color.fromRGBO(51, 114, 51, 1.0),
            ),
          ],
        ),
      ),
    );
  }
}
