import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:rodent_control/constants/colors.dart';
import 'package:rodent_control/models/buttons.dart';
import 'package:rodent_control/screens/box_info.dart';
import 'package:rodent_control/screens/login.dart';
import 'package:rodent_control/screens/qr_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:rodent_control/screens/qr_scanner.dart';

class ScanOrManual extends StatefulWidget {
  const ScanOrManual({super.key});

  @override
  State<ScanOrManual> createState() => _ScanOrManual();
}

class _ScanOrManual extends State<ScanOrManual> {
  late double screenWidth;

  late double screenHeight;

  String manual = 'manual';
  // to get firebase datas
  final _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    screenHeight = MediaQuery.of(context).size.height;
    CollectionReference pestmanRef = _firestore.collection('pestman');

    Future<void> logoutUser() async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.clear();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
      );
    }

    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Container(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                logoutUser();
              },
              child: Text(
                'LOG OUT',
                style: TextStyle(
                    color: red,
                    fontWeight: FontWeight.bold,
                    fontSize: screenWidth * 0.06),
              ),
            ),
          )),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenHeight * 0.02),
        child: Column(
          children: <Widget>[
            Center(
                child: SizedBox(
              width: screenWidth * 0.62,
              height: screenWidth * 0.3,
              child: Image.asset(
                'lib/assets/widgets/rodentblack.png',
                fit: BoxFit.fill,
              ),
            )),
            SizedBox(
              height: screenHeight * 0.02,
            ),
            BlackButtonWidget(
                title: 'SCAN QR',
                onPress: () async {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  String company = prefs.getString('company') ?? 'company';
                   debugPrint('COMPANY NAME $company');
                  var hulyaRef = pestmanRef.doc(company);

                   debugPrint('COMPANY NAME  $company');
                  var response = await hulyaRef.get();
                  if (mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              QRCodeScannerApp(response: response)),
                    );
                  }
                },
                heightt: screenHeight,
                widtht: screenWidth),
            SizedBox(
              height: screenHeight * 0.02,
            ),
            BlackButtonWidget(
                title: 'ENTER MANUALLY',
                onPress: () async {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  String company = prefs.getString('company') ?? 'company';
                   debugPrint('COMPANY NAME $company');
                  var hulyaRef = pestmanRef.doc(company);
                   debugPrint('COMPANY NAME  $company');
                  var response = await hulyaRef.get();
                  dynamic mapp = response.data();
                   debugPrint(mapp.toString());

                  if (mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => BoxInfo(
                                manual: 'manual',
                                response: response,
                              )),
                    );
                  }
                },
                heightt: screenHeight,
                widtht: screenWidth),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          exit(0);
        },
        backgroundColor: black,
        tooltip: 'To close the app push this button',
        label: Text(
          'FINISH',
          style: TextStyle(color: white, fontSize: screenWidth * 0.065),
        ),
      ),
    );
  }
}
