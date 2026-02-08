import 'package:ethq_app/utils/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Future<String?> selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (selectedDate != null) {
      return getFormattedDateTime(selectedDate.millisecondsSinceEpoch);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) => ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Text(
              'Time Settings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Start Time'),
                    subtitle: Text(
                      appProvider.startTime.isEmpty
                          ? 'Not set'
                          : appProvider.startTime,
                    ),
                    trailing: IconButton(
                      onPressed: () async {
                        final selected = await selectDate();
                        if (selected != null) {
                          appProvider.setStartTime(selected);
                        }
                      },
                      icon: Icon(Icons.calendar_today),
                    ),
                    // onTap: () async {
                    //
                    // },
                  ),
                  ListTile(
                    title: const Text('End Time'),
                    subtitle: Text(
                      appProvider.endTime.isEmpty
                          ? 'Not set'
                          : appProvider.endTime,
                    ),
                    trailing: IconButton(
                      onPressed: () async {
                        final selected = await selectDate();
                        if (selected != null) {
                          appProvider.setEndTime(selected);
                        }
                      },
                      icon: Icon(Icons.calendar_today),
                    ),
                    // onTap: () async {
                    //
                    // },
                  ),
                  ElevatedButton(
                    onPressed: () {
                      appProvider.getEarthquakeData();
                      showSnackBarMsg(
                        context,
                        'Time filter applied. Fetching data...',
                      );
                    },
                    child: const Text('Apply Time Filter'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),
            Text(
              'Location Settings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Card(
              child: SwitchListTile(
                title: Text(
                  appProvider.currentCity ?? 'Use Location (No city detected)',
                ),
                subtitle: appProvider.currentCity == null
                    ? null
                    : Text(
                        'Radius: ${appProvider.maxRadiusKm.toStringAsFixed(1)} km ${appProvider.currentCity}',
                      ),
                value: appProvider.shouldUseLocation,
                onChanged: (value) async {
                  EasyLoading.show(status: 'Updating location settings...');
                  await appProvider.setShouldUseLocation(value);
                  EasyLoading.dismiss();
                  // showSnackBarMsg(
                  //   context,
                  //   value
                  //       ? 'Location enabled. Fetching data...'
                  //       : 'Location disabled. Fetching data...',
                  // );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
