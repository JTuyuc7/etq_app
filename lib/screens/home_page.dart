import 'package:ethq_app/screens/settings_page.dart';
import 'package:ethq_app/utils/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/radio_group.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    appProvider.init();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Sort by'),
            content: Consumer<AppProvider>(
              builder: (context, appProvider, child) =>
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RadioGroup(
                        value: 'magnitude',
                        groupValue: appProvider.orderBy,
                        label: 'Magnitude-Desc',
                        onChanged: (value) {
                          appProvider.setOrderBy(value!);
                          Navigator.pop(context);
                        },
                      ),
                      RadioGroup(
                        value: 'magnitude-asc',
                        groupValue: appProvider.orderBy,
                        label: 'Magnitude-Asc',
                        onChanged: (value) {
                          appProvider.setOrderBy(value!);
                          Navigator.pop(context);
                        },
                      ),
                      RadioGroup(
                        value: 'time',
                        groupValue: appProvider.orderBy,
                        label: 'Time-Desc',
                        onChanged: (value) {
                          appProvider.setOrderBy(value!);
                          Navigator.pop(context);
                        },
                      ),
                      RadioGroup(
                        value: 'time-asc',
                        groupValue: appProvider.orderBy,
                        label: 'Time-Asc',
                        onChanged: (value) {
                          appProvider.setOrderBy(value!);
                          Navigator.pop(context);
                        },
                      )
                    ],
                  ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Earthquake Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            onPressed: _showFilterDialog,
          ),
          IconButton(onPressed: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsPage()));
          }, icon: const Icon(Icons.settings))
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) =>
        appProvider.hasDataLoaded
            ? ListView.builder(
          itemCount: appProvider.earthquakeModel?.features?.length ?? 0,
          itemBuilder: (context, index) {
            final earthquake =
                appProvider.earthquakeModel?.features?[index].properties;
            return ListTile(
              title: Text(
                earthquake?.place ??
                    earthquake?.title ??
                    'Unknown location',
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
                  backgroundColor: appProvider.getAlertColor(
                      earthquake?.alert ?? ''),
                  child: Icon(
                    Icons.warning,
                    color: Colors.white,
                    size: 16,
                  ),
                )
                    : null,
              ),
            );
          },
        )
            : Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [const CircularProgressIndicator()],
          ),
        ),
      ),
    );
  }
}
