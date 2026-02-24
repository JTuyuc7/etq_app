// import 'package:freezed_annotation/freezed_annotation.dart';
//
// part 'query_params.freezed.dart';
// part 'query_params.g.dart';
//
// @unfreezed
// class QueryParams with _$QueryParams {
//   factory QueryParams({
//     @Default('geojson') String format,
//     required String startTime,
//     required String endTime,
//     required String minmagnitude,
//     required String orderby,
//     required String limit,
//     required String maxradiuskm,
//     required String latitude,
//     required String longitude,
//   }) = _QueryParams;
//
//   factory QueryParams.fromJson(Map<String, Object?> json) =>
//       _$QueryParamsFromJson(json);
// }

class QueryParams {
  final String format;
  final String starttime;
  final String endtime;
  final String minmagnitude;
  final String orderby;
  final String limit;
  final String maxradiuskm;
  final String latitude;
  final String longitude;

  QueryParams({
    this.format = 'geojson',
    required this.starttime,
    required this.endtime,
    required this.minmagnitude,
    required this.orderby,
    required this.limit,
    required this.maxradiuskm,
    required this.latitude,
    required this.longitude,
  });

  factory QueryParams.fromJson(Map<String, Object?> json) {
    return QueryParams(
      format: json['format'] as String? ?? 'geojson',
      starttime: json['startTime'] as String,
      endtime: json['endTime'] as String,
      minmagnitude: json['minmagnitude'] as String,
      orderby: json['orderby'] as String,
      limit: json['limit'] as String,
      maxradiuskm: json['maxradiuskm'] as String,
      latitude: json['latitude'] as String,
      longitude: json['longitude'] as String,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'format': format,
      'startTime': starttime,
      'endTime': endtime,
      'minmagnitude': minmagnitude,
      'orderby': orderby,
      'limit': limit,
      'maxradiuskm': maxradiuskm,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
