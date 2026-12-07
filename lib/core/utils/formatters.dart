import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final DateFormat _dateTimeFmt = DateFormat('yyyy/MM/dd  HH:mm');
  static final DateFormat _dateOnlyFmt = DateFormat('yyyy/MM/dd');
  static final NumberFormat _moneyFmt = NumberFormat('#,##0.00');

  static String money(num value, {String? currency}) {
    final unit = currency?.isNotEmpty == true ? currency! : 'sar'.tr;
    return '${_moneyFmt.format(value)} $unit';
  }

  static String dateTime(DateTime? dt) {
    if (dt == null) return '—';
    return _dateTimeFmt.format(dt.toLocal());
  }

  static String dateOnly(DateTime? dt) {
    if (dt == null) return '—';
    return _dateOnlyFmt.format(dt.toLocal());
  }

  static DateTime? parseTimestamp(dynamic raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    return DateTime.tryParse(raw.toString());
  }

  static double parseDouble(dynamic raw) {
    if (raw == null) return 0;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().trim()) ?? 0;
  }

  static int parseInt(dynamic raw) {
    if (raw == null) return 0;
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    return int.tryParse(raw.toString().trim()) ?? 0;
  }
}
