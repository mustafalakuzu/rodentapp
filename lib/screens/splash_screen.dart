import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rodent_control/screens/login.dart';
import 'package:rodent_control/screens/scan_manual.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    // TODO: implement createState
    return _SplashScreenState();
  }
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    startTimer();
    // LocationService().requestPermission();
  }

  late double screenWidth;

  late double screenHeight;

  @override
  Widget build(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    screenHeight = MediaQuery.of(context).size.height;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          
            child: SizedBox(

                          width: screenWidth * 0.9,
                          height: screenWidth * 0.4,
              child: Image.asset('lib/assets/widgets/rodentblack.png',
              fit: BoxFit.fill,)),
            
            // decoration: BoxDecoration(
            //   image: DecorationImage(
            //       image: AssetImage("lib/assets/widgets/rodentwhite.png"),
            //       fit: BoxFit.cover),
            // ),
          
        ),
      ),
    );
  }

  void startTimer() {
    Timer(const Duration(seconds: 1), () {
      navigateUser(); //It will redirect  after 3 seconds
    });
  }

  void navigateUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var status = prefs.getBool('isLoggedIn') ?? false;
    String company = prefs.getString('company') ?? '';
    debugPrint('IS LOGGED IN $status');
    debugPrint('COMPANY NAME $company');
    runApp(MaterialApp(
      home: status == true ? const ScanOrManual() : const Login(),
      debugShowCheckedModeBanner: false,
    ));
  }
}
