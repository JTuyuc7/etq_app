import 'package:ethq_app/providers/earthquake_provider.dart';
import 'package:ethq_app/screens/settings_page.dart';
import 'package:ethq_app/utils/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/radio_group.dart';

// class HomePage extends StatefulWidget {
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  // State<HomePage> createState() => _HomePageState();
  ConsumerState<HomePage> createState() => _HomePageState();
}

// class _HomePageState extends State<HomePage> {
class _HomePageState extends ConsumerState<HomePage> {
  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   final appProvider = Provider.of<AppProvider>(context, listen: false);
  //   appProvider.init();
  // }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final groupValue = orderFilterValues[ref.watch(orderFilterProvider)]!;
        return AlertDialog(
          title: const Text('Sort by'),
          content:
              // Consumer<AppProvider>(
              //   builder: (context, appProvider, child) =>
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RadioGroup(
                    value: 'magnitude',
                    // groupValue: appProvider.orderBy,
                    groupValue: groupValue,
                    label: 'Magnitude-Desc',
                    onChanged: (value) {
                      // appProvider.setOrderBy(value!);
                      Navigator.pop(context);
                      // ref.read(orderFilterProvider.notifier).state = OrderFilter.magnitude;
                      ref
                          .read(orderFilterProvider.notifier)
                          .update((state) => state = OrderFilter.magnitude);
                    },
                  ),
                  RadioGroup(
                    value: 'magnitude-asc',
                    // groupValue: appProvider.orderBy,
                    groupValue: groupValue,
                    label: 'Magnitude-Asc',
                    onChanged: (value) {
                      // appProvider.setOrderBy(value!);
                      Navigator.pop(context);
                      ref
                          .read(orderFilterProvider.notifier)
                          .update((state) => state = OrderFilter.magnitudeAsc);
                    },
                  ),
                  RadioGroup(
                    value: 'time',
                    // groupValue: appProvider.orderBy,
                    groupValue: groupValue,
                    label: 'Time-Desc',
                    onChanged: (value) {
                      // appProvider.setOrderBy(value!);
                      Navigator.pop(context);
                      ref
                          .read(orderFilterProvider.notifier)
                          .update((state) => state = OrderFilter.time);
                    },
                  ),
                  RadioGroup(
                    value: 'time-asc',
                    // groupValue: appProvider.orderBy,
                    groupValue: groupValue,
                    label: 'Time-Asc',
                    onChanged: (value) {
                      // appProvider.setOrderBy(value!);
                      Navigator.pop(context);
                      ref
                          .read(orderFilterProvider.notifier)
                          .update((state) => state = OrderFilter.timeAsc);
                    },
                  ),
                ],
              ),
          // ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final weather = ref.watch(weatherProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Earthquake Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: weather.when(
        data: (model) => ListView.builder(
          itemCount: model.features?.length ?? 0,
          itemBuilder: (context, index) {
            final earthquake = model.features?[index].properties;
            return ListTile(
              title: Text(
                earthquake?.place ?? earthquake?.title ?? 'Unknown location',
              ),
              subtitle: Text(
                getFormattedDateTime(
                  earthquake?.time ?? 0,
                  'EEE MMM dd yyyy hh:mm a',
                ),
              ),
              trailing: Chip(
                label: Text(
                  'M ${earthquake?.mag?.toStringAsFixed(1) ?? 'N/A'}',
                ),
                avatar: earthquake?.alert != null
                    ? CircleAvatar(
                        backgroundColor: getAlertColor(earthquake?.alert ?? ''),
                        child: const Icon(
                          Icons.warning,
                          color: Colors.white,
                          size: 16,
                        ),
                      )
                    : null,
              ),
            );
          },
        ),
        error: (error, trace) => Center(child: Text('Error: $error')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      // body: Consumer<AppProvider>(
      //   builder: (context, appProvider, child) =>
      //   appProvider.hasDataLoaded
      //       ? ListView.builder(
      //     itemCount: appProvider.earthquakeModel?.features?.length ?? 0,
      //     itemBuilder: (context, index) {
      //       final earthquake =
      //           appProvider.earthquakeModel?.features?[index].properties;
      //       return ListTile(
      //         title: Text(
      //           earthquake?.place ??
      //               earthquake?.title ??
      //               'Unknown location',
      //         ),
      //         subtitle: Text(
      //           getFormattedDateTime(
      //             earthquake?.time ?? 0,
      //             'EEE MMM dd yyyy hh:mm a',
      //           ),
      //         ),
      //         trailing: Chip(
      //           label: Text(
      //             'M ${earthquake?.mag?.toStringAsFixed(1) ?? 'N/A'}',
      //           ),
      //           avatar: earthquake?.alert != null
      //               ? CircleAvatar(
      //             backgroundColor: appProvider.getAlertColor(
      //                 earthquake?.alert ?? ''),
      //             child: Icon(
      //               Icons.warning,
      //               color: Colors.white,
      //               size: 16,
      //             ),
      //           )
      //               : null,
      //         ),
      //       );
      //     },
      //   )
      //       : Center(
      //     child: Column(
      //       mainAxisAlignment: MainAxisAlignment.center,
      //       children: [const CircularProgressIndicator()],
      //     ),
      //   ),
      // ),
    );
  }
}
