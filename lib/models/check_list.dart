// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:rodent_control/constants/colors.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class CheckList extends StatefulWidget {
//   final double screenHeight;
//   final double screenWidth;
//   final Map<String, dynamic> values;
//   final String what;

//   const CheckList({
//     required this.screenHeight,
//     required this.screenWidth,
//     required this.values,
//     required this.what,
//   });

//   @override
//   _CheckList createState() => _CheckList(
//       screenHeight: screenHeight,
//       screenWidth: screenWidth,
//       values: values,
//       what: what);
// }

// class _CheckList extends State<CheckList> {
//   final double screenHeight;
//   final double screenWidth;
//   final Map<String, dynamic> values;
//   final String what;

//   _CheckList({
//     required this.screenHeight,
//     required this.screenWidth,
//     required this.values,
//     required this.what,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: screenHeight * 0.5,
//       width: screenWidth * 0.8,
//       child: Padding(
//         padding: EdgeInsets.all(screenWidth * 0.02),
//         child: Column(
//           children: [
//             Text(
//               what,
//               style: TextStyle(
//                   color: red,
//                   fontSize: screenWidth * 0.06,
//                   fontWeight: FontWeight.w700),
//             ),
//             SizedBox(
//               height: screenHeight * 0.02,
//             ),
//             ListView(
//               shrinkWrap: true,
//               children: values.keys.map((String key) {
//                 return CheckboxListTile(
//                   title: Text(
//                     key,
//                     style: TextStyle(
//                         color: black,
//                         fontSize: screenWidth * 0.05,
//                         fontWeight: FontWeight.w500),
//                   ),
//                   value: values[key],
//                   onChanged: (bool? value) async {
//                     setState(() {
//                       values[key] = value!;
//                       print(key);
//                     });
//                     final prefs = await SharedPreferences.getInstance();
//                     String encodedMap = json.encode(values);
//                     if (what == 'RODENT ACTIVITY') {
//                       prefs.setString('rodentactivity', encodedMap);
//                     } else if (what == 'BAIT REPLACEMENT') {
//                       prefs.setString('baitreplacement', encodedMap);
//                     } else {}
//                     print(encodedMap);
//                   },
//                 );
//               }).toList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// showCheckList(context, screenHeight, screenWidth, values, what) {
//   showDialog(
//     context: context,
//     builder: (context) {
//       return AlertDialog(
//         // title: Text("name wrong"),
//         // Retrieve the text which the user has entered by
//         // using the TextEditingController.
//         // content: Text(nameController.text),
//         actions: <Widget>[
//           CheckList(
//             values: values,
//             screenHeight: screenHeight,
//             screenWidth: screenWidth,
//             what: what,
//           ),
//           Center(
//             child: ElevatedButton(
//               style: ButtonStyle(
//                 minimumSize: MaterialStateProperty.resolveWith<Size?>(
//                   (Set<MaterialState> states) {
//                     return Size(screenWidth * 0.4,
//                         screenHeight * 0.05); // Use the component's default.
//                   },
//                 ),
//                 backgroundColor: MaterialStateProperty.resolveWith<Color?>(
//                   (Set<MaterialState> states) {
//                     if (states.contains(MaterialState.pressed)) {
//                       return null;
//                     }
//                     return red; // Use the component's default.
//                   },
//                 ),
//               ),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: Text(
//                 'OK',
//                 style: TextStyle(color: white, fontSize: screenWidth * 0.06),
//               ),
//             ),
//           ),
//         ],
//       );
//     },
//   );
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:rodent_control/constants/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CheckList extends StatefulWidget {
  final double screenHeight;
  final double screenWidth;
  final Map<String, dynamic> values;
  final String what;

  const CheckList({super.key, 
    required this.screenHeight,
    required this.screenWidth,
    required this.values,
    required this.what,
  });

  @override
  State<CheckList> createState() => _CheckList();
}

class _CheckList extends State<CheckList> {
  Map<String, int> _baitCount = {}; // Stores the bait count for each checked item

  @override
  void initState() {
    super.initState();
    _initializeBaitCount();
  }

  void _initializeBaitCount() {
    // Initialize bait count for checked items
    setState(() {
      _baitCount = {
        for (var key in widget.values.keys) key: widget.values[key] == true ? 1 : 0
      };
    });
  }
  
  

  void _updateSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    String encodedMap = json.encode(widget.values);
    if (widget.what == 'RODENT ACTIVITY') {
      prefs.setString('rodentactivity', encodedMap);
    } else if (widget.what == 'BAIT REPLACEMENT') {
      prefs.setString('baitreplacement', encodedMap);
    }
  }

  void _updateBaitCountSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('baitcount', _baitCount.toString());
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.screenHeight * 0.6,
      width: widget.screenWidth * 0.8,
      child: Padding(
        padding: EdgeInsets.all(widget.screenWidth * 0.02),
        child: Column(
          children: [
            Text(
              widget.what,
              style: TextStyle(
                  color: red,
                  fontSize: widget.screenWidth * 0.06,
                  fontWeight: FontWeight.w700),
            ),
            SizedBox(height: widget.screenHeight * 0.02),

            // Checklist
            Expanded(
              child: ListView(
                shrinkWrap: true,
                children: widget.values.keys.map((String key) {
                  return Column(
                    children: [
                      CheckboxListTile(
                         title: Text(
                           key,
                           style: TextStyle(
                               color: black,
                               fontSize: widget.screenWidth * 0.05,
                               fontWeight: FontWeight.w500),
                         ),
                        value: widget.values[key],
                        onChanged: (bool? value) {
                          setState(() {
                            widget.values[key] = value!;
                            if (value) {
                              _baitCount[key] = 1; // Default to 1 when checked
                            } else {
                              _baitCount.remove(key); // Remove counter when unchecked
                            }
                          });
                          _updateSharedPreferences();
                        },
                      ),

                      // Counter appears only if the checkbox is checked
                       if (widget.values[key] == true && widget.what == 'BAIT REPLACEMENT')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Bait Used:",
                              style: TextStyle(
                                  fontSize: widget.screenWidth * 0.04,
                                  fontWeight: FontWeight.w500),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(Icons.remove, color: red),
                                  onPressed: () async {
                                    setState(() {
                                      if (_baitCount[key]! > 1) {
                                        _baitCount[key] = _baitCount[key]! - 1;
                                      }
                                      _updateBaitCountSharedPreferences();
                                    });
                                  },
                                ),
                                 Text(
                                   "${_baitCount[key]}",
                                   style: TextStyle(
                                       fontSize: widget.screenWidth * 0.05,
                                       fontWeight: FontWeight.bold),
                                 ),
                                IconButton(
                                  icon: const Icon(Icons.add, color: Colors.green),
                                  onPressed: () {
                                    setState(() {
                                      _baitCount[key] = _baitCount[key]! + 1;
                                      _updateBaitCountSharedPreferences();
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

showCheckList(context, screenHeight, screenWidth, values, what) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        actions: <Widget>[
          CheckList(
            values: values,
            screenHeight: screenHeight,
            screenWidth: screenWidth,
            what: what,
          ),
          Center(
            child: ElevatedButton(
              style: ButtonStyle(
                minimumSize: WidgetStateProperty.resolveWith<Size?>(
                  (Set<WidgetState> states) {
                    return Size(screenWidth * 0.4, screenHeight * 0.05);
                  },
                ),
                backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                  (Set<WidgetState> states) {
                    if (states.contains(WidgetState.pressed)) {
                      return null;
                    }
                    return red;
                  },
                ),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                final prefs = await SharedPreferences.getInstance();
                debugPrint('BAIT COUNT BAK');
                debugPrint(prefs.getString('baitcount'));
              },
              child: Text(
                'OK',
                style: TextStyle(color: white, fontSize: screenWidth * 0.06),
              ),
            ),
          ),
        ],
      );
    },
  );
}
