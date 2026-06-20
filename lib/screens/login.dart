import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rodent_control/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:rodent_control/screens/scan_manual.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
          // initialRoute: '/',
          // routes: {
          //   // When navigating to the "/" route, build the FirstScreen widget.
          //   '/': (context) => Login(),
          //   // When navigating to the "/second" route, build the SecondScreen widget.
          //   '/scanormanual': (context) => ScanOrManual(),
          // },
          debugShowCheckedModeBanner: false,
          // home: Login()
        );
  }
}

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _Login();
}

class _Login extends State<Login> {
  late double screenWidth;

  late double screenHeight;

  press() {}

  TextEditingController nameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final _formKeyP = GlobalKey<FormState>();

  // // String user = 'hulya';
  // // String password = 'hulyaa';
  // // void loginCheck() {
  // //   if (user == 'hulya' && password == 'hulyaa') {
  // //     Navigator.push(
  // //         context, MaterialPageRoute(builder: (context) => ScanOrManual()));
  // //   }
  // // }

  @override
  void dispose() {
    nameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  final _firestore = FirebaseFirestore.instance;

  login() async {
    CollectionReference loginRef = _firestore.collection('login');
    var userIDRef = loginRef.doc('userIDpassword');
    var response = await userIDRef.get();
    dynamic mapp = response.data();
    debugPrint('HELOOOO $mapp[0]');
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    login();
  }

  bool _obscureText = true;

  // Toggles the password show status
  void _toggle() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    screenHeight = MediaQuery.of(context).size.height;
    //get data from firebase with collection reference
    CollectionReference loginRef = _firestore.collection('login');
    var userIDRef = loginRef.doc('userIDpassword');
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(screenHeight * 0.02),
        child: Column(
          children: <Widget>[

            SizedBox(height: screenHeight * 0.1),
            Center(
                        child: SizedBox(
                          width: screenWidth * 0.62,
                          height: screenWidth * 0.3,
                          child: Image.asset('lib/assets/widgets/rodentblack.png',
                                        fit: BoxFit.fill,
                                        
                                                
                                              ),
                        )),
            Text(
              'LOGIN',
              style: TextStyle(
                  color: black,
                  fontWeight: FontWeight.w600,
                  fontSize: screenWidth * 0.06),
            ),
            SizedBox(height: screenHeight * 0.02),
            Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(screenWidth * 0.05),
                    color: black),
                //color: black,
                margin: EdgeInsets.all(screenWidth * 0.04),
                padding: EdgeInsets.all(screenWidth * 0.04),
                height: screenHeight * 0.1,
                width: screenWidth * 0.9,
                child: TextField(
                    key: _formKey,
                    controller: nameController,
                    style: TextStyle(color: white),
                    cursorColor: white,
                    decoration: InputDecoration(
                      hintStyle:
                          TextStyle(fontWeight: FontWeight.w300, color: white),
                      hoverColor: white,
                      focusColor: white,
                      labelStyle: TextStyle(color: white),
                      labelText: 'USER ID',
                    ))),
            Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(screenWidth * 0.05),
                    color: black),
                //color: black,
                margin: EdgeInsets.all(screenWidth * 0.04),
                padding: EdgeInsets.all(screenWidth * 0.04),
                height: screenHeight * 0.1,
                width: screenWidth * 0.9,
                child: TextField(
                  key: _formKeyP,
                  obscureText: _obscureText,
                  controller: passwordController,
                  style: TextStyle(color: white),
                  cursorColor: white,
                  decoration: InputDecoration(
                    suffixIcon: IconButton(
                      icon: Icon(
                        // Based on passwordVisible state choose the icon
                        _obscureText ? Icons.visibility_off : Icons.visibility,
                        color: Theme.of(context).primaryColorDark,
                      ),
                      onPressed: () {
                        // Update the state i.e. toogle the state of passwordVisible variable
                        _toggle();
                      },
                    ),
                    hintStyle:
                        TextStyle(fontWeight: FontWeight.w300, color: white),
                    hoverColor: black,
                    focusColor: black,
                    labelStyle: TextStyle(color: white),
                    labelText: 'PASSWORD',
                  ),
                )),
            ElevatedButton(
              style: ButtonStyle(
                minimumSize: WidgetStateProperty.resolveWith<Size?>(
                  (Set<WidgetState> states) {
                    return Size(screenWidth * 0.6,
                        screenHeight * 0.06); // Use the component's default.
                  },
                ),
                backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                  (Set<WidgetState> states) {
                    if (states.contains(WidgetState.pressed)) {
                      return null;
                    }
                    return red; // Use the component's default.
                  },
                ),
              ),
              onPressed: () async {
                // LocationService().getCurrentLocation();
                // Navigator.push(context,
                //     MaterialPageRoute(builder: (context) => MyAppJson()));
                debugPrint('11111111111111');

                var response = await userIDRef.get();
                debugPrint('22222222222222');

                dynamic mapp = response.data();
                debugPrint('333333333333333$mapp');
                // if (mapp(mapp[nameController.text.isNotEmpty] ==
                //     passwordController.text.toString())) {
                debugPrint('333333333333333${mapp[nameController.text][0]}');
                
                if (mapp[nameController.text][0].toString() ==
                    passwordController.text.toString()) {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  prefs.setBool("isLoggedIn", true);
                  prefs.setString("name",nameController.text);
                  prefs.setString("company", mapp[nameController.text][1].toString());
                  if (mounted) {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => const ScanOrManual()));
                  }
                } else {
                  debugPrint('deneme');
                  if (mounted) {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text("LOGIN INFORMATION IS INCORRECT"),
                          // Retrieve the text which the user has entered by
                          // using the TextEditingController.
                          // content: Text(nameController.text),
                          actions: <Widget>[
                            ElevatedButton(
                              child: const Text('TRY AGAIN'),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                            )
                          ],
                        );
                      },
                    );
                  }                }

                // final isValid = _formKey.currentState!.validate();
                // await auth
                //     .handleSignInEmail(
                //         nameController.text, passwordController.text)
                //     .then((value) {
                //   Navigator.push(context,
                //       MaterialPageRoute(builder: (context) => ScanOrManual()));
                // }).catchError((e) =>
                //         // ignore: invalid_return_type_for_catch_error
                //         showDialog(
                //           context: context,
                //           builder: (context) {
                //             return AlertDialog(
                //               title: Text("name wrong"),
                //               // Retrieve the text which the user has entered by
                //               // using the TextEditingController.
                //               content: Text(nameController.text),
                //               actions: <Widget>[
                //                 ElevatedButton(
                //                   child: new Text('OK'),
                //                   onPressed: () {
                //                     Navigator.of(context).pop();
                //                   },
                //                 )
                //               ],
                //             );
                //           },
                //         ));
              },
              child: Text(
                'ENTER',
                style: TextStyle(color: white, fontSize: screenWidth * 0.07),
              ),
            )
            /*ElevatedButton(
                onPressed: () {
                  // TODO: Handle login functionality here
                },
                child: Text('ENTER'),
              ),*/
          ],
        ),
      ),
    );
  }
}
