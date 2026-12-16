import 'package:flutter_test/flutter_test.dart';
import 'package:tendik_uad_modern/models/records.dart';

void main() {
  group('AttendanceRecord', () {
    test('serializes and restores GPS attendance record', () {
      final timestamp = DateTime(2026, 12, 16, 8, 15);
      final record = AttendanceRecord(
        type: 'Masuk',
        timestamp: timestamp,
        latitude: -7.797068,
        longitude: 110.370529,
      );

      final restored = AttendanceRecord.fromJson(record.toJson());

      expect(restored.type, 'Masuk');
      expect(restored.timestamp, timestamp);
      expect(restored.latitude, -7.797068);
      expect(restored.longitude, 110.370529);
    });
  });

  group('isSameCalendarDay', () {
    test('ignores time but compares year month and day', () {
      expect(
        isSameCalendarDay(DateTime(2026, 12, 16, 7), DateTime(2026, 12, 16, 18)),
        isTrue,
      );
      expect(
        isSameCalendarDay(DateTime(2026, 12, 16), DateTime(2026, 12, 17)),
        isFalse,
      );
    });
  });
}
