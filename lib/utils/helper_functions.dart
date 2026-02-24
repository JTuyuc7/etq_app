import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:geocoding/geocoding.dart' as gc;

String getFormattedDateTime(num dt, [String dateTimeStr = 'yyyy-MM-dd']) =>
    DateFormat(
      dateTimeStr,
    ).format(DateTime.fromMillisecondsSinceEpoch(dt.toInt()));

void showSnackBarMsg(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Color getAlertColor(String? alert) {
  switch (alert) {
    case 'green':
      return CupertinoColors.systemGreen;
    case 'yellow':
      return CupertinoColors.systemYellow;
    case 'orange':
      return CupertinoColors.systemOrange;
    case 'red':
      return CupertinoColors.systemRed;
    default:
      return CupertinoColors.systemGrey;
  }
}

Future<String?> getCurrentCity(double latitude, double longitud) async {
  try {
    List<gc.Placemark> placemarks = await gc.placemarkFromCoordinates(
      latitude,
      longitud,
    );
    if (placemarks.isNotEmpty) {
      return placemarks.first.locality;
    }
    return null;
  } catch (e) {
    return null;
  }
}

Future<Position> determinePosition() async {
  bool serviceEnabled;
  LocationPermission permission;

  // Test if location services are enabled.
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    // Location services are not enabled don't continue
    // accessing the position and request users of the
    // App to enable the location services.
    return Future.error('Location services are disabled.');
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      // Permissions are denied, next time you could try
      // requesting permissions again (this is also where
      // Android's shouldShowRequestPermissionRationale
      // returned true. According to Android guidelines
      // your App should show an explanatory UI now.
      return Future.error('Location permissions are denied');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    // Permissions are denied forever, handle appropriately.
    return Future.error(
      'Location permissions are permanently denied, we cannot request permissions.',
    );
  }

  // When we reach here, permissions are granted and we can
  // continue accessing the position of the device.
  return await Geolocator.getCurrentPosition();
}
