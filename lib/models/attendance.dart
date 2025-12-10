import 'dart:convert';

class Attendance {
  String id;
  String type; // "Masuk" or "Pulang"
  DateTime timestamp;
  String note;

  Attendance({
    required this.id,
    required this.type,
    required this.timestamp,
    this.note = '',
  });

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'],
      type: map['type'],
      timestamp: DateTime.parse(map['timestamp']),
      note: map['note'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }

  String toJson() => json.encode(toMap());

  factory Attendance.fromJson(String source) =>
      Attendance.fromMap(json.decode(source));
}
