import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:rodent_control/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const SplashScreen());
}

// ignore: must_be_immutable
