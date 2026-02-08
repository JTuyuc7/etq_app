import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String getFormattedDateTime(num dt, [String dateTimeStr = 'yyyy-MM-dd']) =>
    DateFormat(
      dateTimeStr,
    ).format(DateTime.fromMillisecondsSinceEpoch(dt.toInt()));


void showSnackBarMsg(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}