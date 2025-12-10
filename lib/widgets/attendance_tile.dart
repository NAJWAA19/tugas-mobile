import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/attendance.dart';

class AttendanceTile extends StatelessWidget {
  final Attendance att;
  const AttendanceTile({Key? key, required this.att}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final time = DateFormat.Hm().format(att.timestamp);
    final date = DateFormat.yMMMd().format(att.timestamp);
    final color = att.type == 'Masuk' ? Colors.green : Colors.orange;
    return ListTile(
      leading: CircleAvatar(child: Text(att.type[0]), backgroundColor: color),
      title: Text('${att.type} — $time'),
      subtitle: Text(date + (att.note.isNotEmpty ? ' · ${att.note}' : '')),
    );
  }
}
