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
import 'package:rodent_control/models/dropdown.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BoxInfo extends StatefulWidget {
  final String manual;
  final DocumentSnapshot<Object?> response;

  const BoxInfo({super.key, 
    required this.manual,
    required this.response,
  });

  @override
  State<StatefulWidget> createState() => _BoxInfo();
}

class _BoxInfo extends State<BoxInfo> {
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

    Map<String, dynamic> baitReplacementt = mapp['baitr'];

    // Initial Selected Value
    List<dynamic> shedss = mapp['shed'];
    String shed = shedss[0];

    // Initial Selected Value
    List<dynamic> boxss = mapp['box'];
    String box = boxss[0];

    // Initial Selected Value
    List<dynamic> farmss = mapp['farm'];
    String farm = farmss[0];

    String rodent = '';
    String baitrep = '';
    String rodeSwitch = '';
    String baitSwitch = '';
    Map<String, int> baitCount =
        {}; // Stores the bait count for each checked item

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
        baitrep = prefs.getString('baitcount')!;
        // prefs.getString('baitreplacement') ?? mapp['baitr'].toString();
      });
    }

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

      setState(() {
        baitCount = {
          for (var key in baitReplacementt.keys)
            key: baitReplacementt[key] == true ? 1 : 0
        };
      });
      prefs.setString('baitcount', baitCount.toString());
    }

    return Scaffold(
      // appBar: AppBar(
      //   title: Text(
      //     'RODENT CONTROL',
      //     style: TextStyle(
      //         color: Colors.red,
      //         fontWeight: FontWeight.bold,
      //         fontSize: screenWidth * 0.07),
      //   ),
      // ),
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
                  DropDown(
                      title: farm,
                      listt: farmss,
                      heightt: screenHeight,
                      widtht: screenWidth),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  DropDown(
                      title: shed,
                      listt: shedss,
                      heightt: screenHeight,
                      widtht: screenWidth),
                  SizedBox(
                    height: screenHeight * 0.02,
                  ),
                  DropDown(
                      title: box,
                      listt: boxss,
                      heightt: screenHeight,
                      widtht: screenWidth),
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
                          title: 'RODENT ACTIVITY',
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
                          title: 'BAIT REPLACEMENT',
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
                  //           // Text(_statusMessage),
                  //         ],
                  //       )
                  //     : Text(''),
                  // 'Location: \nLatitude: ${_locationData!.latitude}\nLongitude: ${_locationData!.longitude}'),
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
                                        '$name...$datec...$time...$farm...$shed...$box...$rodent...$baitrep...');
                                    // Location: Latitude: ${_locationData!.latitude} Longitude: ${_locationData!.longitude}

                                    debugPrint('${rodeSwitch}lkjhkjgh$baitSwitch');

                                    // Map<String, dynamic> pestadvance = {
                                    //   'DATE': datec,
                                    //   'TIME': time,
                                    //   'FARM': farm,
                                    //   'SHED': shed,
                                    //   'BOX': box,
                                    //   'RODENT ACTIVITY': rodent,
                                    //   'BAIT REPLACEMENT': baitrep
                                    // };

                                    if (farm.isEmpty ||
                                        shed.isEmpty ||
                                        box.isEmpty) {
                                      // Prompt the user to select these values or assign default values
                                      // e.g., show an error dialog or provide a default value
                                      debugPrint('BURDA BI SIKINTI VAR DA NE VAR?');
                                      return;
                                    }

                                    Map<String, dynamic> collect = {
                                      'FARM: $farm, SHED: $shed, BOX: $box':
                                          "DATE : $datec, TIME : $time, FARM : $farm, SHED : $shed, BOX : $box, RODENT ACTIVITY : $rodent, BAIT REPLACEMENT : $baitrep, worker:$name"
                                      // location: Latitude: ${_locationData!.latitude} Longitude: ${_locationData!.longitude}"
                                    };

                                    if (box.isEmpty) {
                                      // Handle this scenario: show an error, assign a default value, etc.
                                      return;
                                    }

                                    sendData(datec, collect);

                                    // await collectionRef.doc('$datec').set(collect);
                                    // // await collectionRef.doc('$datec').update(collect);
                                    debugPrint(
                                        'COLLECTION     ----   $datec, $farm, $shed, $box');

                                    resetSharedData();

                                    //                     S

                                    //                             prefs.setString('farm', 'FARM 1');
                                    // prefs.setString('shed', 'SHED 1');
                                    // prefs.setString('box', 'BOX 1');
                                    // prefs.setString('rodentactivity', 'Half baits consumed: false, All baits consumed: false, Partial activity: false');
                                    // prefs.setString('baitreplacement', 'Red blocks: false, Green blocks: false');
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
