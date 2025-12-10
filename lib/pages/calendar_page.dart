// lib/pages/calendar_page.dart
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:absensi_harian/models/attendance.dart';
import 'package:absensi_harian/services/local_storage.dart';

class CalendarPage extends StatefulWidget {
  final LocalStorage storage;
  const CalendarPage({Key? key, required this.storage}) : super(key: key);

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  Map<DateTime, List<Attendance>> _events = {};
  DateTime _focused = DateTime.now();
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _load() async {
    final list = await widget.storage.loadAttendances();
    final map = <DateTime, List<Attendance>>{};
    for (final a in list) {
      final key = _dateOnly(a.timestamp);
      map.putIfAbsent(key, () => []).add(a);
    }
    setState(() {
      _events = map;
    });
  }

  List<Attendance> _getEventsForDay(DateTime day) {
    return _events[_dateOnly(day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat.yMMMMd();
    return Scaffold(
      appBar: AppBar(title: const Text('Kalender Absensi')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focused,
              selectedDayPredicate: (d) => _selected != null && isSameDay(d, _selected),
              eventLoader: _getEventsForDay,
              onDaySelected: (selected, focused) {
                setState(() {
                  _selected = selected;
                  _focused = focused;
                });
              },
              calendarStyle: const CalendarStyle(
                markerDecoration: BoxDecoration(color: Colors.indigo, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Detail: ${_selected != null ? fmt.format(_selected!) : 'Pilih tanggal'}'),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _selected == null
                  ? const Center(child: Text('Pilih tanggal untuk melihat riwayat'))
                  : FutureBuilder(
                      future: Future.value(_getEventsForDay(_selected!)),
                      builder: (context, snapshot) {
                        final list = snapshot.data as List<Attendance>? ?? [];
                        if (list.isEmpty) return const Center(child: Text('Tidak ada absensi'));
                        list.sort((a,b)=>b.timestamp.compareTo(a.timestamp));
                        return ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, i) {
                            final a = list[i];
                            return ListTile(
                              leading: CircleAvatar(child: Text(a.type[0])),
                              title: Text('${a.type} — ${DateFormat.Hm().format(a.timestamp)}'),
                              subtitle: Text(DateFormat.yMMMd().format(a.timestamp)),
                            );
                          },
                        );
                      },
                    ),
            )
          ],
        ),
      ),
    );
  }
}
