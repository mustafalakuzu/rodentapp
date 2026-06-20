import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// import 'package:location/location.dart';
import 'package:rodent_control/constants/colors.dart';
import 'package:rodent_control/models/buttons.dart';
import 'package:lite_rolling_switch/lite_rolling_switch.dart';
import 'package:rodent_control/models/check_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BoxInfoQR extends StatefulWidget {
  final String manual;
  final String farmdata;
  final String sheddata;
  final String boxdata;
  final DocumentSnapshot<Object?> response;

  const BoxInfoQR({super.key, 
    required this.manual,
    required this.farmdata,
    required this.sheddata,
    required this.boxdata,
    required this.response,
  });

  @override
  State<StatefulWidget> createState() => _BoxInfoQR();
}

class _BoxInfoQR extends State<BoxInfoQR> {
  // ...existing code...

  late double screenWidth;

  late double screenHeight;

  DateTime now = DateTime.now();

  // to get firebase datas
  final _firestore = FirebaseFirestore.instance;

  late bool isInstructionViewRodent;
  late bool isInstructionViewBait;
  @override
  void initState() {
    isInstructionViewRodent = false;
    isInstructionViewBait = false;
    // _checkPermissions();
    super.initState();
  }

  // Future<void> _checkPermissions() async {
  //   setState(() {
  //     _statusMessage = 'Checking if location service is enabled...';
  //   });
  //   _serviceEnabled = await location.serviceEnabled();
  //   if (!_serviceEnabled) {
  //     setState(() {
  //       _statusMessage =
  //           'Location service is not enabled. Requesting service...';
  //     });
  //     _serviceEnabled = await location.requestService();
  //     if (!_serviceEnabled) {
  //       setState(() {
  //         _statusMessage = 'Location service is not enabled. Exiting...';
  //       });
  //       return;
  //     }
  //   }

  //   setState(() {
  //     _statusMessage = 'Checking location permission...';
  //   });
  //   _permissionGranted = await location.hasPermission();
  //   if (_permissionGranted == PermissionStatus.denied) {
  //     setState(() {
  //       _statusMessage =
  //           'Location permission is not granted. Requesting permission...';
  //     });
  //     _permissionGranted = await location.requestPermission();
  //     if (_permissionGranted != PermissionStatus.granted) {
  //       setState(() {
  //         _statusMessage = 'Location permission is not granted. Exiting...';
  //       });
  //       return;
  //     }
  //   }

  //   setState(() {
  //     _statusMessage = 'Fetching location...';
  //   });
  //   try {
  //     _locationData = await location.getLocation().timeout(
  //       Duration(seconds: 10),
  //       onTimeout: () {
  //         setState(() {
  //           _statusMessage = 'Fetching location timed out.';
  //         });
  //         throw TimeoutException('Fetching location timed out');
  //       },
  //     );
  //     setState(() {
  //       _statusMessage = 'Location fetched successfully!';
  //     });
  //     print('Location fetched: $_locationData');
  //   } catch (e) {
  //     setState(() {
  //       _statusMessage = 'Error fetching location: $e';
  //     });
  //     print('Error fetching location: $e');
  //   }

  //   setState(() {});
  // }

  @override
  Widget build(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    screenHeight = MediaQuery.of(context).size.height;
    // var response = await hulyaRef.get();
    dynamic mapp = widget.response.data();
    // print(mapp);

    String time = DateFormat.jms().format(DateTime.now());

    DateTime date = DateTime(now.year, now.month, now.day);

    Map<String, dynamic> rodentActivityy = mapp['rodenta'];

    // Map<String, bool> rodentActivity = {
    //   'Partial activity': false,
    //   'Half baits consumed': false,
    //   'All baits consumed': false,
    // };

    Map<String, dynamic> baitReplacementt = mapp['baitr'];

    // Map<String, bool> baitReplacement = {
    //   'Blue blocks': false,
    //   'Red blocks': false,
    //   'Green blocks': false,
    // };

    // Initial Selected Value
    List<dynamic> shedss = mapp['shed'];
    String shed = shedss[0];

    // // List of items in our dropdown menu
    // var sheds = [
    //   'SHED 1',
    //   'SHED 2',
    //   'SHED 3',
    //   'SHED 4',
    //   'SHED 5',
    // ];

    // Initial Selected Value
    List<dynamic> boxss = mapp['box'];
    String box = boxss[0];

    // // List of items in our dropdown menu
    // var boxs = [
    //   'BOX 1',
    //   'BOX 2',
    //   'BOX 3',
    //   'BOX 4',
    //   'BOX 5',
    // ];

    // Initial Selected Value
    List<dynamic> farmss = mapp['farm'];
    String farm = farmss[0];

    // // List of items in our dropdown menu
    // var farms = ['FARM 1', 'FARM 2'];

    String rodent = '';
    String baitrep = '';
    String rodeSwitch = '';
    String baitSwitch = '';

    void sharedPref() async {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        // farm = prefs.getString('FARM') ?? farmss[0];
        farm = prefs.getString('FARM') ?? 'FARM 1';
        // shed = prefs.getString('SHED') ?? shedss[0];
        shed = prefs.getString('SHED') ?? 'SHED 1';
        // box = prefs.getString('BOX') ?? boxss[0];
        box = prefs.getString('BOX') ?? 'BOX 1';
        rodent =
            prefs.getString('rodentactivity') ?? mapp['rodenta'].toString();
        baitrep =
            prefs.getString('baitreplacement') ?? mapp['baitr'].toString();
      });
    }

    // void rodeSwitchstate(bool state) async {
    //   final prefs = await SharedPreferences.getInstance();
    //   setState(() {
    //     prefs.setString('rodeSwitch', state.toString());
    //   });
    // }

    // void baitSwitchstate(bool state) async {
    //   final prefs = await SharedPreferences.getInstance();
    //   setState(() {
    //     prefs.setString('baitSwitch', state.toString());
    //   });
    // }

    // void switchState() async {
    //   final prefs = await SharedPreferences.getInstance();
    //   setState(() {
    //     baitSwitch = prefs.getString('baitSwitch') ?? '';
    //     rodeSwitch = prefs.getString('rodeSwitch') ?? '';
    //   });
    // }

    sharedPref();

    Future<void> sendData(String documentId, var data) async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String company = prefs.getString('company') ?? 'company';
      debugPrint('COMPANY NAME $company');
      DocumentReference docRef = _firestore.collection(company).doc(documentId);

      try {
        DocumentSnapshot docSnapshot = await docRef.get();

        if (docSnapshot.exists) {
          // Document exists, use update method
          await docRef.update(data);
          debugPrint('Document updated successfully.');
        } else {
          // Document does not exist, use set method
          await docRef.set(data);
          debugPrint('Document created successfully.');
        }
      } catch (e) {
        debugPrint('Error sending data: $e');
      }
    }

    resetSharedData() async {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      prefs.setString('FARM', 'FARM 1');
      prefs.setString('SHED', 'SHED 1');
      prefs.setString('BOX', 'BOX 1');
      prefs.setString('rodentactivity',
          '{"Half baits consumed":false,"All baits consumed":false,"Partial activity":false}');
      prefs.setString(
          'baitreplacement', '{"Red blocks": false, "Green blocks": false}');
    }

    return Scaffold(
      appBar: AppBar(
        title: SizedBox(
          height: screenHeight * 0.0001,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenHeight * 0.02),
        child: SingleChildScrollView(
          child: Stack(
            children: <Widget>[
              Column(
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
                  TextInfo(
                    title: widget.farmdata,
                    heightt: screenHeight * 0.05,
                    widtht: screenWidth * 0.8,
                  ),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  TextInfo(
                    title: widget.sheddata,
                    heightt: screenHeight * 0.05,
                    widtht: screenWidth * 0.8,
                  ),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  TextInfo(
                    title: widget.boxdata,
                    heightt: screenHeight * 0.05,
                    widtht: screenWidth * 0.8,
                  ),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  TextInfo(
                    title: date.toString().replaceAll("00:00:00.000", ""),
                    heightt: screenHeight * 0.05,
                    widtht: screenWidth * 0.8,
                  ),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  TextInfo(
                    title: time,
                    heightt: screenHeight * 0.05,
                    widtht: screenWidth * 0.8,
                  ),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        TextInfo(
                          title: 'RODENT\nACTIVITY',
                          heightt: screenHeight * 0.08,
                          widtht: screenWidth * 0.6,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 0),
                          child: LiteRollingSwitch(
                            value: false,
                            width: screenWidth * 0.25,
                            textOn: 'YES',
                            textOff: 'NO',
                            colorOn: green,
                            colorOff: red,
                            iconOn: Icons.check,
                            iconOff: Icons.close,
                            textOffColor: white,
                            textOnColor: white,
                            animationDuration:
                                const Duration(milliseconds: 300),
                            onChanged: (bool state) async {
                              if (state == true) {
                                showCheckList(
                                    context,
                                    screenHeight,
                                    screenWidth,
                                    rodentActivityy,
                                    'RODENT ACTIVITY');
                              }
                              final prefs =
                                  await SharedPreferences.getInstance();
                              String encodedMaprode =
                                  json.encode(rodentActivityy);

                              setState(() {
                                isInstructionViewRodent = state;
                                Global.shared.isInstructionView = state;
                                state = !state;
                                debugPrint(isInstructionViewRodent.toString());
                                prefs.setString(
                                    'rodentactivity', encodedMaprode);
                              });
                              // print('turned ${(state) ? 'on' : 'off'}');
                            },
                            onDoubleTap: () {},
                            onSwipe: () {},
                            onTap: () {},
                          ),
                        )
                      ]),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        TextInfo(
                          title: 'BAIT\nREPLACEMENT',
                          heightt: screenHeight * 0.08,
                          widtht: screenWidth * 0.6,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 0),
                          child: LiteRollingSwitch(
                            value: false,
                            width: screenWidth * 0.25,
                            textOn: 'YES',
                            textOff: 'NO',
                            colorOn: green,
                            colorOff: red,
                            iconOn: Icons.check,
                            iconOff: Icons.close,
                            textOffColor: white,
                            textOnColor: white,
                            animationDuration:
                                const Duration(milliseconds: 300),
                            onChanged: (bool state) async {
                              if (state == true) {
                                showCheckList(
                                    context,
                                    screenHeight,
                                    screenWidth,
                                    baitReplacementt,
                                    'BAIT REPLACEMENT');
                              }

                              final prefs =
                                  await SharedPreferences.getInstance();
                              String encodedMapbait =
                                  json.encode(baitReplacementt);

                              setState(() {
                                isInstructionViewBait = state;
                                Global.shared.isInstructionView = state;
                                state = !state;
                                 debugPrint(isInstructionViewBait.toString());
                                prefs.setString(
                                    'baitreplacement', encodedMapbait);
                              });
                              // print('turned ${(state) ? 'on' : 'off'}' +
                              //     state.toString());
                            },
                            onDoubleTap: () {},
                            onSwipe: () {},
                            onTap: () {},
                          ),
                        )
                      ]),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  // _locationData == null
                  //     ? Column(
                  //         mainAxisAlignment: MainAxisAlignment.center,
                  //         children: [
                  //           CircularProgressIndicator(
                  //             color: red,
                  //           ),
                  //           SizedBox(height: 20),
                  //           Text(_statusMessage),
                  //         ],
                  //       )
                  //     : Text(
                  //         'Location: \nLatitude: ${_locationData!.latitude}\nLongitude: ${_locationData!.longitude}'),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  Center(
                    child: ElevatedButton(
                      style: ButtonStyle(
                        minimumSize: WidgetStateProperty.resolveWith<Size?>(
                          (Set<WidgetState> states) {
                            return Size(
                                screenWidth * 0.7,
                                screenHeight *
                                    0.05); // Use the component's default.
                          },
                        ),
                        backgroundColor:
                            WidgetStateProperty.resolveWith<Color?>(
                          (Set<WidgetState> states) {
                            if (states.contains(WidgetState.pressed)) {
                              return null;
                            }
                            return red; // Use the component's default.
                          },
                        ),
                      ),
                      onPressed: () async {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text(
                                  "BEFORE SAVE \nBE SURE ALL INFORMATIONS ARE RIGHT"),
                              // Retrieve the text which the user has entered by
                              // using the TextEditingController.
                              // content: Text(nameController.text),
                              actions: <Widget>[
                                ElevatedButton(
                                  child: const Text('CANCEL'),
                                  onPressed: () async {
                                    Navigator.of(context).pop();
                                  },
                                ),
                                ElevatedButton(
                                  child: const Text('SAVE'),
                                  onPressed: () async {
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pop();

                                    String datec = date
                                        .toString()
                                        .replaceAll("00:00:00.000", "");

                                    debugPrint(
                                        'WHAT NE OLDU?$isInstructionViewRodent');
                                    debugPrint(
                                        'WHAT NE OLDU?$isInstructionViewBait');

                                    SharedPreferences prefs =
                                        await SharedPreferences.getInstance();
                                    String? name = prefs.getString('name');

                                    debugPrint(
                                        '$name...$datec...$time...$farm...$shed...${widget.boxdata}...$rodent...$baitrep...');
                                    // Location: Latitude: ${_locationData!.latitude} Longitude: ${_locationData!.longitude}

                                    debugPrint('${rodeSwitch}lkjhkjgh$baitSwitch');

                                    // Map<String, dynamic> pestadvance = {
                                    //   'DATE': datec,
                                    //   'TIME': time,
                                    //   'FARM': farmdata,
                                    //   'SHED': sheddata,
                                    //   'BOX': boxdata,
                                    //   'RODENT ACTIVITY': rodent,
                                    //   'BAIT REPLACEMENT': baitrep
                                    // };

                                    // await collectionRef.doc(time).set(pestadvance);

                                    if (farm.isEmpty ||
                                        shed.isEmpty ||
                                        box.isEmpty) {
                                      // Prompt the user to select these values or assign default values
                                      // e.g., show an error dialog or provide a default value
                                      debugPrint('BURDA BI SIKINTI VAR DA NE VAR?');
                                      return;
                                    }

                                    Map<String, dynamic> collect = {
                                      'FARM: $farm, SHED: $shed, BOX: ${widget.boxdata}':
                                          "DATE : $datec, TIME : $time, FARM : $farm, SHED : $shed, BOX : ${widget.boxdata}, RODENT ACTIVITY : $rodent, BAIT REPLACEMENT : $baitrep worker:$name"
                                      // , location: Latitude: ${_locationData!.latitude} Longitude: ${_locationData!.longitude}"
                                    };

                                    if (widget.boxdata.isEmpty) {
                                      // Handle this scenario: show an error, assign a default value, etc.
                                      return;
                                    }

                                    sendData(datec, collect);

                                    // await collectionRef.doc('$datec').set(collect);
                                    // // await collectionRef.doc('$datec').update(collect);
                                    debugPrint(
                                        'COLLECTION     ----   $datec, $farm, $shed, $box');

                                    resetSharedData();
                                  },
                                ),
                              ],
                            );
                          },
                        );
                      },
                      child: Text(
                        'SAVE',
                        style: TextStyle(
                            color: white, fontSize: screenWidth * 0.06),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Global {
  static final shared = Global();
  bool isInstructionView = false;
}
