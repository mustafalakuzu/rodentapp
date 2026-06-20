// import 'package:flutter/material.dart';
// import 'package:qr_code_scanner/qr_code_scanner.dart';

// class QRCodeScannerApp extends StatefulWidget {
//   const QRCodeScannerApp({super.key});

//   @override
//   _QRCodeScannerAppState createState() => _QRCodeScannerAppState();
// }

// class _QRCodeScannerAppState extends State<QRCodeScannerApp> {
//   QRViewController? _controller;
//   final GlobalKey _qrKey = GlobalKey(debugLabel: 'QR');

//   @override
//   void dispose() {
//     _controller?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//         appBar: AppBar(
//           title: Text('QR Code Scanner'),
//         ),
//         body: Column(
//           children: [
//             Expanded(
//               flex: 5,
//               child: QRView(
//                 key: _qrKey,
//                 onQRViewCreated: _onQRViewCreated,
//               ),
//             ),
//             Expanded(
//               flex: 1,
//               child: Center(
//                 child: Text('Scan a QR code'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _onQRViewCreated(QRViewController controller) {
//     setState(() {
//       _controller = controller;
//       _controller?.scannedDataStream.listen((scanData) {
//         print('Scanned data: ${scanData.code}');
//         // Handle the scanned data as desired
//       });
//     });
//   }
// }

// // import 'package:flutter/material.dart';
// // import 'package:mobile_scanner/mobile_scanner.dart';

// // void main() {
// //   runApp(const MyApp());
// // }

// // class MyApp extends StatelessWidget {
// //   const MyApp({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       title: 'QR Code Scanner',
// //       theme: ThemeData(
// //         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
// //         useMaterial3: true,
// //       ),
// //       home: const MyHomePage(title: 'QR Code Scanner'),
// //     );
// //   }
// // }

// // class MyHomePage extends StatefulWidget {
// //   const MyHomePage({super.key});

// //   @override
// //   State<MyHomePage> createState() => _MyHomePageState();
// // }

// // class _MyHomePageState extends State<MyHomePage> {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: const Text('QR Scanner')),
// //       body: SizedBox(
// //         height: 400,
// //         child: MobileScanner(onDetect: (capture) {
// //           final List<Barcode> barcodes = capture.barcodes;
// //           for (final barcode in barcodes) {
// //             print(barcode.rawValue ?? "No Data found in QR");
// //           }
// //         }),
// //       ),
// //     );
// //   }
// // }

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:rodent_control/screens/box_info_qr.dart';

class QRCodeScannerApp extends StatefulWidget {
  final DocumentSnapshot<Object?> response;

  const QRCodeScannerApp({super.key, 
    required this.response,
  });

  @override
  State<QRCodeScannerApp> createState() => _QRCodeScannerAppState();
}

class _QRCodeScannerAppState extends State<QRCodeScannerApp> {

  QRViewController? controller;
  TextEditingController scannedCode = TextEditingController(text: 'QR Code');
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

  Future<void> onQRViewCreated(QRViewController controller) async {
    // CollectionReference pestmanRef = _firestore.collection('pestman');

    // var hulyaRef = pestmanRef.doc('hulya');
    // var response = await hulyaRef.get();
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      setState(() {
        scannedCode.text = scanData.code!;
      });
      debugPrint('AAAAAAAAAAAAAAAAA${scannedCode.text}');
      controller.pauseCamera();

      Future.delayed(const Duration(seconds: 1), () {
        if (scannedCode.text.isNotEmpty) {
          // Map<String, String> qrdata = scannedCode.text as Map<String, String>;
          Map qrdata = jsonDecode(scannedCode.text);
           debugPrint(qrdata['FARM'].toString());
           debugPrint(qrdata['SHED'].toString());
           debugPrint(qrdata['BOX'].toString());
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => BoxInfoQR(
                      manual: 'manual',
                      farmdata: qrdata['FARM'],
                      sheddata: qrdata['SHED'],
                      boxdata: qrdata['BOX'],
                      response: widget.response,
                    )),
          );
        }
      });
     }, onDone: () {
       debugPrint('FINISHED SCANNING');
     });
  }

  // @override
  // void dispose() {
  //   controller?.dispose();
  //   scannedCode.dispose();
  //   super.dispose();
  // }

  void onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
    debugPrint('_onPermissionSet $p');
    if (!p) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('no Permission')));
    }
  }

  Widget buildQrView(BuildContext context) {
    var scanArea = (MediaQuery.of(context).size.width < 400 ||
            MediaQuery.of(context).size.height < 400)
        ? MediaQuery.of(context).size.width * 0.8
        : MediaQuery.of(context).size.width * 0.7;

    return QRView(
      key: qrKey,
      onQRViewCreated: onQRViewCreated,
      overlay: QrScannerOverlayShape(
          borderColor: Colors.red,
          borderRadius: 10,
          borderLength: 30,
          borderWidth: 10,
          cutOutSize: scanArea),
      onPermissionSet: (ctrl, p) => onPermissionSet(context, ctrl, p),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
          appBar: AppBar(
            title: const Text('QR Code Scanner'),
          ),
          body: Container(
            padding: const EdgeInsets.all(10),
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: buildQrView(context),
          )),
    );
  }
}
