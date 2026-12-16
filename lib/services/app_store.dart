import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/records.dart';

/// Local demo state. This store never sends credentials or attendance to UAD.
class AppStore extends ChangeNotifier {
  static const _loggedInKey = 'demo.logged_in';
  static const _nameKey = 'demo.display_name';
  static const _usernameKey = 'demo.username';
  static const _attendanceKey = 'demo.attendance';
  static const _leaveKey = 'demo.leave';
  static const _requestKey = 'demo.requests';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  bool _initialized = false;
  bool _isLoggedIn = false;
  String _displayName = 'Tenaga Kependidikan';
  String _username = 'demo';
  List<AttendanceRecord> _attendance = [];
  List<LeaveRecord> _leaves = [];
  List<LocalRequest> _requests = [];

  bool get initialized => _initialized;
  bool get isLoggedIn => _isLoggedIn;
  String get displayName => _displayName;
  String get username => _username;
  List<AttendanceRecord> get attendance => List.unmodifiable(_attendance);
  List<LeaveRecord> get leaves => List.unmodifiable(_leaves);
  List<LocalRequest> get requests => List.unmodifiable(_requests);

  Future<void> initialize() async {
    _isLoggedIn = await _preferences.getBool(_loggedInKey) ?? false;
    _displayName = await _preferences.getString(_nameKey) ?? 'Tenaga Kependidikan';
    _username = await _preferences.getString(_usernameKey) ?? 'demo';
    _attendance = _decodeList(
      await _preferences.getStringList(_attendanceKey),
      AttendanceRecord.fromJson,
    );
    _leaves = _decodeList(
      await _preferences.getStringList(_leaveKey),
      LeaveRecord.fromJson,
    );
    _requests = _decodeList(
      await _preferences.getStringList(_requestKey),
      LocalRequest.fromJson,
    );
    _initialized = true;
    notifyListeners();
  }

  List<T> _decodeList<T>(
    List<String>? values,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (values == null) return <T>[];
    final result = <T>[];
    for (final value in values) {
      try {
        result.add(fromJson(jsonDecode(value) as Map<String, dynamic>));
      } catch (_) {
        // Ignore only the invalid local record; keep the rest of the data.
      }
    }
    return result;
  }

  Future<void> loginDemo({required String name, required String username}) async {
    _displayName = name.trim().isEmpty ? 'Tendik Demo' : name.trim();
    _username = username.trim();
    _isLoggedIn = true;
    await _preferences.setBool(_loggedInKey, true);
    await _preferences.setString(_nameKey, _displayName);
    await _preferences.setString(_usernameKey, _username);
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    await _preferences.setBool(_loggedInKey, false);
    notifyListeners();
  }

  bool get hasCheckedInToday => _todayRecords.any((record) => record.type == 'Masuk');
  bool get hasCheckedOutToday => _todayRecords.any((record) => record.type == 'Pulang');

  List<AttendanceRecord> get _todayRecords => _attendance
      .where((record) => isSameCalendarDay(record.timestamp, DateTime.now()))
      .toList()
    ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

  AttendanceRecord? get todayCheckIn {
    for (final record in _todayRecords) {
      if (record.type == 'Masuk') return record;
    }
    return null;
  }

  AttendanceRecord? get todayCheckOut {
    for (final record in _todayRecords.reversed) {
      if (record.type == 'Pulang') return record;
    }
    return null;
  }

  Future<void> addAttendance(AttendanceRecord record) async {
    if (record.type == 'Masuk' && hasCheckedInToday) {
      throw StateError('Presensi masuk hari ini sudah tercatat.');
    }
    if (record.type == 'Pulang' && (!hasCheckedInToday || hasCheckedOutToday)) {
      throw StateError('Presensi pulang belum dapat dicatat.');
    }
    _attendance.add(record);
    await _preferences.setStringList(
      _attendanceKey,
      _attendance.map((item) => jsonEncode(item.toJson())).toList(),
    );
    notifyListeners();
  }

  Future<void> addLeave(LeaveRecord record) async {
    _leaves.insert(0, record);
    await _preferences.setStringList(
      _leaveKey,
      _leaves.map((item) => jsonEncode(item.toJson())).toList(),
    );
    notifyListeners();
  }

  Future<void> addRequest(LocalRequest request) async {
    _requests.insert(0, request);
    await _preferences.setStringList(
      _requestKey,
      _requests.map((item) => jsonEncode(item.toJson())).toList(),
    );
    notifyListeners();
  }

  Future<void> updateProfile({required String name, required String username}) async {
    _displayName = name.trim().isEmpty ? _displayName : name.trim();
    _username = username.trim().isEmpty ? _username : username.trim();
    await _preferences.setString(_nameKey, _displayName);
    await _preferences.setString(_usernameKey, _username);
    notifyListeners();
  }

  int get attendanceThisMonth => _attendance.where((record) {
        final now = DateTime.now();
        return record.type == 'Masuk' &&
            record.timestamp.year == now.year &&
            record.timestamp.month == now.month;
      }).length;
}
