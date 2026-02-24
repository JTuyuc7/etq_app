import 'package:ethq_app/models/query_params.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../repositories/weather_repository.dart';
import '../utils/helper_functions.dart';

enum OrderFilter { magnitude, magnitudeAsc, time, timeAsc }

const orderFilterValues = {
  OrderFilter.magnitude: 'magnitude',
  OrderFilter.magnitudeAsc: 'magnitude-asc',
  OrderFilter.time: 'time',
  OrderFilter.timeAsc: 'time-asc',
};

final orderFilterProvider = StateProvider<OrderFilter>(
  (ref) => OrderFilter.time,
);

// final cityProvider = Provider<String?>((ref) => null);
final cityProvider = StateProvider<String?>((ref) => null);

// final shouldUseLocationProvider = Provider<bool>((ref) => false);
final shouldUseLocationProvider = StateProvider<bool>((ref) => false);

final shouldShowLoadingBarProvider = StateProvider<bool>((ref) => false);

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return WeatherRepository();
});

final weatherProvider =  FutureProvider((ref) {
  final queryParams = ref.watch(queryParamsProvider);
  final repository = ref.watch(weatherRepositoryProvider);
  return repository.getEarthquakeData(queryParams);
});

class QueryParamsProvider extends Notifier<QueryParams> {
  @override
  QueryParams build() {
    final startTime = getFormattedDateTime(
      DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch,
    );
    final endTime = getFormattedDateTime(DateTime.now().millisecondsSinceEpoch);

    final orderFilter = ref.watch(orderFilterProvider);

    return QueryParams(
      starttime: startTime,
      endtime: endTime,
      minmagnitude: '3.0',
      orderby: orderFilterValues[orderFilter]!,
      limit: '100',
      maxradiuskm: '20001.6',
      latitude: '0.0',
      longitude: '0.0',
    );
  }

  void setStartTime(String date) {
    // state = state.copyWith(starttime: date);
    state = QueryParams(
      starttime: date,
      endtime: state.endtime,
      minmagnitude: state.minmagnitude,
      orderby: state.orderby,
      limit: state.limit,
      maxradiuskm: state.maxradiuskm,
      latitude: state.latitude,
      longitude: state.longitude,
    );
  }

  void setEndTime(String date) {
    state = QueryParams(
      starttime: state.starttime,
      endtime: date,
      minmagnitude: state.minmagnitude,
      orderby: state.orderby,
      limit: state.limit,
      maxradiuskm: state.maxradiuskm,
      latitude: state.latitude,
      longitude: state.longitude,
    );
  }

  Future<void> setLocation(bool value) async {
    ref.read(shouldUseLocationProvider.notifier).state = value;

    if (value) {
      ref.read(shouldShowLoadingBarProvider.notifier).state = true;
      final location = await determinePosition();
      ref.read(cityProvider.notifier).state = await getCurrentCity(
        location.latitude,
        location.longitude,
      );
      ref.read(shouldShowLoadingBarProvider.notifier).state = false;

      state = QueryParams(
        starttime: state.starttime,
        endtime: state.endtime,
        minmagnitude: state.minmagnitude,
        orderby: state.orderby,
        limit: state.limit,
        maxradiuskm: '500',
        latitude: location.latitude.toString(),
        longitude: location.longitude.toString(),
      );
    } else {
      state = QueryParams(
        starttime: state.starttime,
        endtime: state.endtime,
        minmagnitude: state.minmagnitude,
        orderby: state.orderby,
        limit: state.limit,
        maxradiuskm: state.maxradiuskm,
        latitude: '0.0',
        longitude: '0.0',
      );
    }

    // state = state.copyWith(shouldUseLocation: value);
    // if (value) {
    //   final location = await getCurrentLocation();
    //   if (location != null) {
    //     state = state.copyWith(
    //       latitude: location.latitude.toString(),
    //       longitude: location.longitude.toString(),
    //     );
    //   }
    // } else {
    //   state = state.copyWith(
    //     latitude: '0.0',
    //     longitude: '0.0',
    //   );
    // }
  }
}

final queryParamsProvider = NotifierProvider<QueryParamsProvider, QueryParams>(
  () => QueryParamsProvider(),
);
