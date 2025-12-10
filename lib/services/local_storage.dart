import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/attendance.dart';

class LocalStorage {
  final SharedPreferences prefs;
  static const _keyUser = 'absensi_user';
  static const _keyAttendances = 'absensi_list';

  LocalStorage(this.prefs);

  // User simple storage (username,password)
  Future<void> saveUser(String username, String password) async {
    final map = {'username': username, 'password': password};
    await prefs.setString(_keyUser, json.encode(map));
  }

  Map<String, String>? getUser() {
    final s = prefs.getString(_keyUser);
    if (s == null) return null;
    final map = json.decode(s) as Map<String, dynamic>;
    return {'username': map['username'] as String, 'password': map['password'] as String};
  }

  Future<void> clearUser() async {
    await prefs.remove(_keyUser);
  }

  // Attendance
  Future<List<Attendance>> loadAttendances() async {
    final s = prefs.getStringList(_keyAttendances);
    if (s == null) return [];
    return s.map((e) => Attendance.fromJson(e)).toList();
  }

  Future<void> saveAttendance(Attendance att) async {
    final list = prefs.getStringList(_keyAttendances) ?? [];
    list.add(att.toJson());
    await prefs.setStringList(_keyAttendances, list);
  }

  Future<void> replaceAttendances(List<Attendance> list) async {
    final sList = list.map((e) => e.toJson()).toList();
    await prefs.setStringList(_keyAttendances, sList);
  }

  Future<void> resetTodayAbsensi() async {
  final now = DateTime.now();
  final today = DateFormat('yyyy-MM-dd').format(now);

  final data = prefs.getString('absensi') ?? '{}';
  final jsonData = json.decode(data);

  if (jsonData.containsKey(today)) {
    jsonData.remove(today);
    prefs.setString('absensi', json.encode(jsonData));
  }
}


  // ID sederhana pakai timestamp
  String newId() => DateTime.now().millisecondsSinceEpoch.toString();
}
