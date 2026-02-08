import 'dart:convert';

import 'package:ethq_app/models/earthquake_model.dart';
import 'package:ethq_app/utils/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as gc;

class AppProvider extends ChangeNotifier {
  final baseUrl = Uri.parse('https://earthquake.usgs.gov/fdsnws/event/1/query');

  Map<String, dynamic> queryParameters = {};
  double _maxRadiusKm = 500;
  double _latitude = 0.0;
  double _longitud = 0.0;

  String _startTime = '';
  String _endTime = '';
  String _orderBy = 'time';
  String? _currentCity;
  double _minMagnitude = 3.0;
  bool _shouldUseLocation = false;

  final double _maxRadiusThreshold = 20001.6;

  EarthquakeModel? earthquakeModel;

  // Getters
  double get maxRadiusKm => _maxRadiusKm;

  double get latitude => _latitude;

  double get longitud => _longitud;

  String get startTime => _startTime;

  String get endTime => _endTime;

  String get orderBy => _orderBy;

  String? get currentCity => _currentCity;

  double get minMagnitude => _minMagnitude;

  bool get shouldUseLocation => _shouldUseLocation;

  double get maxRadiusThreshold => _maxRadiusThreshold;

  bool get hasDataLoaded => earthquakeModel != null;

  // Setters
  void setOrderBy(String value) {
    _orderBy = value;
    // notifyListeners();
    _setQueryParameters();
    getEarthquakeData();
  }

  // Set the new time value
  void setStartTime(String value) {
    _startTime = value;
    notifyListeners();
    _setQueryParameters();
    // getEarthquakeData();
  }

  // Set the end time
  void setEndTime(String value) {
    _endTime = value;
    notifyListeners();
    _setQueryParameters();
    // getEarthquakeData();
  }

  Future<void> setShouldUseLocation(bool value) async {
    _shouldUseLocation = value;
    notifyListeners();

    if (value) {
      // If user enables location, we should fetch the location and update the parameters
      // For now, let's just set some dummy coordinates (e.g., San Francisco)
      // _latitude = 37.7749;
      // _longitud = -122.4194;

      final position = await _determinePosition();
      _latitude = position.latitude;
      _longitud = position.longitude;
      await _getCurrentCity();
      _maxRadiusKm = 500;
      _setQueryParameters();
      getEarthquakeData();
    }else {
      // Reset to default location (0,0) when location is disabled
      _latitude = 0.0;
      _longitud = 0.0;
      _currentCity = null;
      _maxRadiusKm = _maxRadiusThreshold;
      _setQueryParameters();
      getEarthquakeData();
    }

    _setQueryParameters();
    getEarthquakeData();
  }

  Future<void> _getCurrentCity() async {
    try {
      List<gc.Placemark> placemarks = await gc.placemarkFromCoordinates(
        _latitude,
        _longitud,
      );
      if (placemarks.isNotEmpty) {
        _currentCity = placemarks.first.locality;
        notifyListeners();
      }
    } catch (e) {
      print('Error fetching city name: $e');
    }
  }

  _setQueryParameters() {
    queryParameters = {
      'format': 'geojson',
      'starttime': _startTime,
      'endtime': _endTime,
      'minmagnitude': _minMagnitude.toString(),
      'orderby': _orderBy,
      'limit': '200',
      'latitude': '$_latitude',
      'longitude': '$_longitud',
      'maxradiuskm': '$_maxRadiusKm',
    };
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

  Future<void> getEarthquakeData() async {
    final uri = Uri.https(baseUrl.authority, baseUrl.path, queryParameters);
    print(uri.toString());
    print('Fetching earthquake data with parameters: $queryParameters');
    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        print('Response received: $json');
        earthquakeModel = EarthquakeModel.fromJson(json);
        print(
          'Earthquake data fetched successfully' + earthquakeModel.toString(),
        );
        notifyListeners();
      }
    } catch (e) {
      // Handle error
      print('Error fetching earthquake data: $e');
    }
  }

  void init() {
    _startTime = getFormattedDateTime(
      DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch,
    );
    _endTime = getFormattedDateTime(DateTime.now().millisecondsSinceEpoch);
    _maxRadiusKm = _maxRadiusThreshold;
    _setQueryParameters(); // Now this will have valid dates
    getEarthquakeData();
  }

  /// Determine the current position of the device.
  ///
  /// When the location services are not enabled or permissions
  /// are denied the `Future` will return an error.
  Future<Position> _determinePosition() async {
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
}
