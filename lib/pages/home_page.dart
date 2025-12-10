// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:absensi_harian/models/attendance.dart';
import 'package:absensi_harian/services/local_storage.dart';
import 'package:absensi_harian/widgets/attendance_tile.dart';
import 'package:absensi_harian/pages/calendar_page.dart';
import 'package:absensi_harian/services/notification_service.dart';

class HomePage extends StatefulWidget {
  final LocalStorage storage;
  const HomePage({Key? key, required this.storage}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  List<Attendance> _list = [];
  bool _loading = true;
  late NotificationService _notifService;
  bool _reminderEnabled = false;
  TimeOfDay? _remindTime;

  // animation
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _notifService = NotificationService(widget.storage.prefs);
    _notifService.start(() {
      // show in-app SnackBar
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(const SnackBar(content: Text('Pengingat: Saatnya absen!')));
    });
    _reminderEnabled = _notifService.isEnabled;
    _remindTime = _notifService.scheduledTime;
    _load();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _notifService.stop();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await widget.storage.loadAttendances();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    setState(() {
      _list = list;
      _loading = false;
    });
  }

  String _dateKey(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

  bool _hasChecked(String type) {
    final todayKey = _dateKey(DateTime.now());
    return _list.any((a) => _dateKey(a.timestamp) == todayKey && a.type == type);
  }

  Future<void> _doAttend(String type) async {
    final now = DateTime.now();
    final id = widget.storage.newId();
    final att = Attendance(id: id, type: type, timestamp: now, note: '');
    await widget.storage.saveAttendance(att);
    await _load();
    final snack = type == 'Masuk' ? 'Berhasil absen masuk' : 'Berhasil absen pulang';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(snack)));
  }

  Future<void> _logout() async {
    await widget.storage.clearUser();
    Navigator.pushReplacementNamed(context, '/');
  }

  Widget _statsCard(String title, String value, IconData icon, {Color color = Colors.indigo}) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.all(10),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                const SizedBox(height: 6),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ])
            ],
          ),
        ),
      ),
    );
  }

  void _pickReminderTime() async {
    final picked = await showTimePicker(context: context, initialTime: _remindTime ?? TimeOfDay(hour: 7, minute: 0));
    if (picked != null) {
      setState(() => _remindTime = picked);
      await _notifService.setSchedule(enabled: _reminderEnabled, time: picked);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Pengingat diset ke ${picked.format(context)}')));
    }
  }

  Future<void> _toggleReminder(bool v) async {
    setState(() => _reminderEnabled = v);
    await _notifService.setSchedule(enabled: v, time: _remindTime);
    if (v) {
      _notifService.start(() {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengingat: Saatnya absen!')));
      });
    } else {
      _notifService.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatterDate = DateFormat.yMMMMd();
    final today = DateTime.now();
    // simple stat calculations
    final todayEntries = _list.where((a) => _dateKey(a.timestamp) == _dateKey(today)).toList();
    String masukTime = '-';
    String pulangTime = '-';
    if (todayEntries.any((e) => e.type == 'Masuk')) {
      final m = todayEntries.firstWhere((e) => e.type == 'Masuk');
      masukTime = DateFormat.Hm().format(m.timestamp);
    }
    if (todayEntries.any((e) => e.type == 'Pulang')) {
      final p = todayEntries.firstWhere((e) => e.type == 'Pulang');
      pulangTime = DateFormat.Hm().format(p.timestamp);
    }
    String kerja = '-';
    if (masukTime != '-' && pulangTime != '-') {
      final m = DateTime.parse(todayEntries.firstWhere((e) => e.type=='Masuk').timestamp.toIso8601String());
      final p = DateTime.parse(todayEntries.firstWhere((e) => e.type=='Pulang').timestamp.toIso8601String());
      final diff = p.difference(m);
      kerja = '${diff.inHours}j ${diff.inMinutes % 60}m';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Absensi'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          children: [
            // header + stats
            Row(children: [
              _statsCard('Jam Masuk', masukTime, Icons.login, color: Colors.green),
              const SizedBox(width: 8),
              _statsCard('Jam Pulang', pulangTime, Icons.exit_to_app, color: Colors.orange),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              _statsCard('Lama Kerja', kerja, Icons.schedule, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(children: [
                      const Icon(Icons.calendar_today, color: Colors.indigo),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Kalender', style: TextStyle(fontSize: 12, color: Colors.black54)),
                        const SizedBox(height: 6),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => CalendarPage(storage: widget.storage)));
                          },
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Buka Kalender'),
                        ),
                      ])
                    ]),
                  ),
                ),
              )
            ]),
            const SizedBox(height: 12),

            // Reminder controls
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.notifications),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('Pengingat absen (hanya saat app terbuka)')),
                    Text(_remindTime != null ? _remindTime!.format(context) : '--:--'),
                    const SizedBox(width: 8),
                    ElevatedButton(onPressed: _pickReminderTime, child: const Text('Set Waktu')),
                    const SizedBox(width: 8),
                    Switch(value: _reminderEnabled, onChanged: _toggleReminder),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Big animated action buttons
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Text(formatterDate.format(DateTime.now()), style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ScaleTransition(
                            scale: Tween(begin: 1.0, end: 1.06).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut)),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical:18)),
                              onPressed: _hasChecked('Masuk') ? null : () => _doAttend('Masuk'),
                              child: Text(_hasChecked('Masuk') ? 'Sudah Absen Masuk' : 'Absen Masuk'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ScaleTransition(
                            scale: Tween(begin: 1.0, end: 1.06).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut)),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical:18)),
                              onPressed: _hasChecked('Pulang') ? null : () => _doAttend('Pulang'),
                              child: Text(_hasChecked('Pulang') ? 'Sudah Absen Pulang' : 'Absen Pulang'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Status: Masuk(${_hasChecked('Masuk') ? "✓" : "—"})  Pulang(${_hasChecked('Pulang') ? "✓" : "—"})'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // history
            Expanded(
              child: Card(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _list.isEmpty
                        ? const Center(child: Text('Belum ada riwayat absensi'))
                        : ListView.builder(
                            itemCount: _list.length,
                            itemBuilder: (context, idx) {
                              final a = _list[idx];
                              return AttendanceTile(att: a);
                            },
                          ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
