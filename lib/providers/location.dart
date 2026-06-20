

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:location/location.dart';

class LocationExample extends StatefulWidget {
  const LocationExample({super.key});

  @override
  State<LocationExample> createState() => _LocationExampleState();
}

class _LocationExampleState extends State<LocationExample> {
  Location location = Location();
  bool _serviceEnabled = false;
  PermissionStatus _permissionGranted = PermissionStatus.denied;
  LocationData? _locationData;
  String _statusMessage = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    setState(() {
      _statusMessage = 'Checking if location service is enabled...';
    });
    _serviceEnabled = await location.serviceEnabled();
    if (!_serviceEnabled) {
      setState(() {
        _statusMessage = 'Location service is not enabled. Requesting service...';
      });
      _serviceEnabled = await location.requestService();
      if (!_serviceEnabled) {
        setState(() {
          _statusMessage = 'Location service is not enabled. Exiting...';
        });
        return;
      }
    }

    setState(() {
      _statusMessage = 'Checking location permission...';
    });
    _permissionGranted = await location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      setState(() {
        _statusMessage = 'Location permission is not granted. Requesting permission...';
      });
      _permissionGranted = await location.requestPermission();
      if (_permissionGranted != PermissionStatus.granted) {
        setState(() {
          _statusMessage = 'Location permission is not granted. Exiting...';
        });
        return;
      }
    }

    setState(() {
      _statusMessage = 'Fetching location...';
    });
    try {
      _locationData = await location.getLocation().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          setState(() {
            _statusMessage = 'Fetching location timed out.';
          });
          throw TimeoutException('Fetching location timed out');
        },
      );
      setState(() {
        _statusMessage = 'Location fetched successfully!';
      });
      debugPrint('Location fetched: $_locationData');
    } catch (e) {
      setState(() {
        _statusMessage = 'Error fetching location: $e';
      });
      debugPrint('Error fetching location: $e');
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: _locationData == null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                Text(_statusMessage),
              ],
            )
          : Text(
              'Location: \nLatitude: ${_locationData!.latitude}\nLongitude: ${_locationData!.longitude}'),
    );
  }
}
