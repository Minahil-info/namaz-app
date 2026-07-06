import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DailyReminderService {
  static final List<Map<String, dynamic>> _urduReminders = [
    {
      'text': 'اللہ پر توکل کرو اور اپنے کاموں میں اللہ کی مدد طلب کرو۔',
      'source': 'قرآن 3:159',
      'type': 'آیت',
      'language': 'urdu'
    },
    {
      'text': 'بے شک ہر مشکل کے ساتھ آسانی ہے۔',
      'source': 'قرآن 94:6',
      'type': 'آیت',
      'language': 'urdu'
    },
    {
      'text': 'تم میں سے بہترین وہ ہے جو اپنے اہل خانہ کے لیے بہترین ہے۔',
      'source': 'سنن الترمذی',
      'type': 'حدیث',
      'language': 'urdu'
    },
    {
      'text':
          'علم حاصل کرنے کے لیے جو شخص راستہ اختیار کرتا ہے، اللہ اس کے لیے جنت کا راستہ آسان کر دیتا ہے۔',
      'source': 'صحیح مسلم',
      'type': 'حدیث',
      'language': 'urdu'
    },
    {
      'text': 'صبر کرو، بے شک اللہ صبر کرنے والوں کے ساتھ ہے۔',
      'source': 'قرآن 2:153',
      'type': 'آیت',
      'language': 'urdu'
    },
    {
      'text':
          'مومن کی حالت بہت حیرت انگیز ہے، اس کا ہر کام اس کے لیے بھلائی ہے۔',
      'source': 'صحیح مسلم',
      'type': 'حدیث',
      'language': 'urdu'
    },
  ];

  static Future<Map<String, dynamic>> getTodaysReminder() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      /// Date ko String me store kar rahe hain (SAFE)
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final lastShownDate = prefs.getString('lastReminderDate');

      if (lastShownDate != today) {
        final index = DateTime.now().day % _urduReminders.length;
        final reminder = _urduReminders[index];

        await prefs.setString('lastReminderDate', today);
        await prefs.setString(
          'lastReminder',
          jsonEncode(reminder),
        );

        return reminder;
      }

      final savedReminder = prefs.getString('lastReminder');
      if (savedReminder != null) {
        return jsonDecode(savedReminder);
      }

      return _urduReminders[0];
    } catch (e) {
      print('Error getting reminder: $e');
      return _urduReminders[0];
    }
  }
}
