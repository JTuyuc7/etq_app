import 'dart:convert';

import 'package:ethq_app/models/earthquake_model.dart';
import 'package:ethq_app/models/query_params.dart' as qp;
import 'package:http/http.dart' as http;

class WeatherRepository {
  final baseUrl = Uri.parse('https://earthquake.usgs.gov/fdsnws/event/1/query');

  Future<EarthquakeModel> getEarthquakeData(qp.QueryParams queryParameters) async {
    final uri = Uri.https(
      baseUrl.authority,
      baseUrl.path,
      queryParameters.toJson(),
    );
    print(uri.toString());
    print('Fetching earthquake data with parameters: $queryParameters');

    final response = await http.get(uri);

    final json = jsonDecode(response.body);
    print('Response received: $json');
    return EarthquakeModel.fromJson(json);
  }
}
