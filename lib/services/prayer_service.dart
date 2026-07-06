import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PRAYER SERVICE — Complete Backend with Hive Tracker
//
// getPrayerTimes()    → PrayerTimes?   real GPS + Adhan Karachi method
// getPrayerMap()      → Map<String,String>?  home_screen ke liye
// markPrayer()        → Hive mein today ka prayer toggle
// getTodayTracker()   → Map<String,bool>  { 'Fajr': true, ... }
// getTodayCount()     → int 0–5
// getNextPrayerTime() → DateTime?
// getNextPrayerName() → String
// ─────────────────────────────────────────────────────────────────────────────
class PrayerService {
  // ── Adhan + GPS ───────────────────────────────────────────────────────────
  Future<PrayerTimes?> getPrayerTimes() async {
    try {
      final pos = await _getPosition();
      if (pos == null) return null;
      final coords = Coordinates(pos.latitude, pos.longitude);
      final params = CalculationMethod.karachi.getParameters();
      params.madhab = Madhab.hanafi;
      return PrayerTimes.today(coords, params);
    } catch (e) {
      debugPrint('[PrayerService] getPrayerTimes: $e');
      return null;
    }
  }

  /// Formatted string map — home_screen _loadPrayers() uses this
  Future<Map<String, String>?> getPrayerMap() async {
    try {
      final pt = await getPrayerTimes();
      if (pt == null) return null;
      final fmt = DateFormat('h:mm a');
      return {
        'fajr': fmt.format(pt.fajr),
        'sunrise': fmt.format(pt.sunrise),
        'dhuhr': fmt.format(pt.dhuhr),
        'asr': fmt.format(pt.asr),
        'maghrib': fmt.format(pt.maghrib),
        'isha': fmt.format(pt.isha),
      };
    } catch (e) {
      debugPrint('[PrayerService] getPrayerMap: $e');
      return null;
    }
  }

  // ── Next / Current helpers ────────────────────────────────────────────────
  DateTime? getNextPrayerTime(PrayerTimes pt) =>
      pt.timeForPrayer(pt.nextPrayer());
  String getNextPrayerName(PrayerTimes pt) {
    final n = pt.nextPrayer().name;
    return n[0].toUpperCase() + n.substring(1);
  }

  Prayer getNextPrayerEnum(PrayerTimes pt) => pt.nextPrayer();
  Prayer getCurrentPrayerEnum(PrayerTimes pt) => pt.currentPrayer();

  // ── Hive Prayer Tracker ───────────────────────────────────────────────────
  // Box  : 'prayerTracker'
  // Key  : '2025-02-20_Fajr' → bool
  static const _boxName = 'prayerTracker';
  static const salahNames = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

  String _key(String prayer) {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}_$prayer';
  }

  Future<void> markPrayer(String name, bool done) async {
    try {
      final box = await Hive.openBox(_boxName);
      await box.put(_key(name), done);
    } catch (e) {
      debugPrint('[PrayerService] markPrayer: $e');
    }
  }

  Future<Map<String, bool>> getTodayTracker() async {
    try {
      final box = await Hive.openBox(_boxName);
      return {
        for (final p in salahNames)
          p: box.get(_key(p), defaultValue: false) as bool
      };
    } catch (_) {
      return {for (final p in salahNames) p: false};
    }
  }

  Future<int> getTodayCount() async {
    final t = await getTodayTracker();
    return t.values.where((v) => v).length;
  }

  // ── Legacy helpers (existing callers stay compatible) ─────────────────────
  Map<String, dynamic> getNextPrayer(PrayerTimes pt) {
    final now = DateTime.now();
    for (final p in [
      {'name': 'Fajr', 'time': pt.fajr},
      {'name': 'Dhuhr', 'time': pt.dhuhr},
      {'name': 'Asr', 'time': pt.asr},
      {'name': 'Maghrib', 'time': pt.maghrib},
      {'name': 'Isha', 'time': pt.isha},
    ]) {
      final t = p['time'] as DateTime;
      if (t.isAfter(now)) {
        final diff = t.difference(now);
        return {
          'name': p['name'],
          'time': t,
          'timeLeft': '${diff.inHours}h ${diff.inMinutes.remainder(60)}m',
          'formattedTime': DateFormat('h:mm a').format(t),
        };
      }
    }
    return {
      'name': 'Fajr',
      'time': now.add(const Duration(hours: 8)),
      'timeLeft': '—',
      'formattedTime': '5:15 AM'
    };
  }

  Map<String, dynamic> getLastPrayer(PrayerTimes pt) {
    final now = DateTime.now();
    for (final p in [
      {'name': 'Isha', 'time': pt.isha},
      {'name': 'Maghrib', 'time': pt.maghrib},
      {'name': 'Asr', 'time': pt.asr},
      {'name': 'Dhuhr', 'time': pt.dhuhr},
      {'name': 'Fajr', 'time': pt.fajr},
    ]) {
      final t = p['time'] as DateTime;
      if (t.isBefore(now)) {
        final diff = now.difference(t);
        return {
          'name': p['name'],
          'time': t,
          'endedAgo': '${diff.inHours}h ${diff.inMinutes.remainder(60)}m ago'
        };
      }
    }
    return {'name': 'Isha', 'time': pt.isha, 'endedAgo': 'Yesterday'};
  }

  // ── GPS ───────────────────────────────────────────────────────────────────
  Future<Position?> _getPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) return null;
      }
      if (perm == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low);
    } catch (_) {
      return null;
    }
  }
}
