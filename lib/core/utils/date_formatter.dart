import 'package:intl/intl.dart';

String formatTime(DateTime dateTime) {
  return DateFormat('HH:mm').format(dateTime);
}

String formatDate(DateTime dateTime) {
  return DateFormat('dd.MM').format(dateTime);
}