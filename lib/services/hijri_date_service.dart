import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HijriDateService {
  // Aladhan API for Hijri dates
  static const String _hijriApiUrl = 'http://api.aladhan.com/v1/gToH';

  // ✅ Public static method
  static Future<String> getHijriDate() async {
    try {
      final now = DateTime.now();
      final response = await http.get(Uri.parse(
          '$_hijriApiUrl?date=${DateFormat('dd-MM-yyyy').format(now)}'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final hijri = data['data']['hijri'];
        final day = hijri['day'];
        final month = hijri['month']['en'];
        final year = hijri['year'];

        return '$day $month $year ہجری';
      } else {
        return getMockHijriDate(now); // ✅ Public method call
      }
    } catch (e) {
      print('Error fetching Hijri date: $e');
      final now = DateTime.now();
      return getMockHijriDate(now); // ✅ Public method call
    }
  }

  // ✅ PUBLIC METHOD - underscore हटा दें
  static String getMockHijriDate(DateTime date) {
    // Simple fallback conversion
    final hijriMonths = [
      'محرم',
      'صفر',
      'ربیع الاول',
      'ربیع الثانی',
      'جمادی الاول',
      'جمادی الثانی',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذوالقعدہ',
      'ذوالحجہ'
    ];

    final hijriYear = date.year - 622;
    final monthIndex = date.month - 1;

    return '${date.day} ${hijriMonths[monthIndex]} $hijriYear ہجری';
  }

  static Future<String> getHijriDateForSpecificDate(DateTime date) async {
    try {
      final response = await http.get(Uri.parse(
          '$_hijriApiUrl?date=${DateFormat('dd-MM-yyyy').format(date)}'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final hijri = data['data']['hijri'];
        final day = hijri['day'];
        final month = hijri['month']['en'];
        final year = hijri['year'];

        return '$day $month $year ہجری';
      } else {
        return getMockHijriDate(date); // ✅ Public method call
      }
    } catch (e) {
      print('Error fetching Hijri date: $e');
      return getMockHijriDate(date); // ✅ Public method call
    }
  }
}
