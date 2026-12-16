import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_theme.dart';
import '../models/records.dart';
import '../services/app_store.dart';
import '../services/location_service.dart';
import '../widgets/ui_components.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({required this.store, super.key});
  final AppStore store;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _locationService = LocationService();
  bool _busy = false;

  Future<void> _record() async {
    final type = widget.store.hasCheckedInToday ? 'Pulang' : 'Masuk';
    if (type == 'Pulang' && widget.store.hasCheckedOutToday) return;
    setState(() => _busy = true);
    try {
      final position = await _locationService.currentPosition();
      await widget.store.addAttendance(AttendanceRecord(
        type: type,
        timestamp: DateTime.now(),
        latitude: position.latitude,
        longitude: position.longitude,
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Presensi $type tersimpan di perangkat (mode demo).')),
      );
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat mengambil lokasi: $message')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkedIn = widget.store.hasCheckedInToday;
    final checkedOut = widget.store.hasCheckedOutToday;
    final canRecord = !checkedOut;
    final records = widget.store.attendance.reversed.toList();
    return SafeArea(
      child: Column(children: [
        const PageIntro(title: 'Presensi', subtitle: 'Catat waktu dan lokasi ke perangkat ini.'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.ink, Color(0xFF303F5B)]),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Expanded(child: Text('STATUS HARI INI', style: TextStyle(color: Colors.white70, letterSpacing: 1.2, fontSize: 10, fontWeight: FontWeight.w800))),
                    StatusPill(text: checkedOut ? 'Selesai' : checkedIn ? 'Sedang bekerja' : 'Belum masuk', color: checkedOut ? AppColors.green : checkedIn ? AppColors.blue : AppColors.orange),
                  ]),
                  const SizedBox(height: 19),
                  Row(children: [
                    Expanded(child: _AttendanceTime(label: 'Masuk', value: widget.store.todayCheckIn == null ? '--:--' : DateFormat('HH:mm').format(widget.store.todayCheckIn!.timestamp), icon: Icons.login_rounded)),
                    Container(width: 1, height: 44, color: Colors.white24),
                    Expanded(child: _AttendanceTime(label: 'Pulang', value: widget.store.todayCheckOut == null ? '--:--' : DateFormat('HH:mm').format(widget.store.todayCheckOut!.timestamp), icon: Icons.logout_rounded)),
                  ]),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _busy || !canRecord ? null : _record,
                      style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.ink, disabledBackgroundColor: Colors.white24, disabledForegroundColor: Colors.white70),
                      icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(checkedIn ? Icons.logout_rounded : Icons.fingerprint_rounded),
                      label: Text(_busy ? 'Mengambil lokasi...' : checkedOut ? 'Presensi hari ini selesai' : checkedIn ? 'Catat Presensi Pulang' : 'Catat Presensi Masuk'),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              AppCard(
                color: const Color(0xFFFFF8F3),
                child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.info_outline_rounded, color: AppColors.orange),
                  SizedBox(width: 10),
                  Expanded(child: Text('Mode demo: waktu dan koordinat GPS hanya disimpan di perangkat. Data ini tidak dikirim ke server UAD dan bukan bukti presensi resmi.', style: TextStyle(fontSize: 11.5, color: AppColors.ink, height: 1.45))),
                ]),
              ),
              const SizedBox(height: 22),
              const SectionTitle(title: 'Riwayat lokal'),
              const SizedBox(height: 7),
              if (records.isEmpty)
                const AppCard(child: EmptyState(title: 'Belum ada riwayat', subtitle: 'Catatan presensi demo akan muncul di sini.', icon: Icons.fingerprint_rounded))
              else
                ...records.map((record) => Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: AppCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          Container(width: 40, height: 40, decoration: BoxDecoration(color: (record.type == 'Masuk' ? AppColors.green : AppColors.orange).withValues(alpha: .1), borderRadius: BorderRadius.circular(14)), child: Icon(record.type == 'Masuk' ? Icons.login_rounded : Icons.logout_rounded, color: record.type == 'Masuk' ? AppColors.green : AppColors.orange)),
                          const SizedBox(width: 11),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Presensi ${record.type}', style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 13)), const SizedBox(height: 3), Text('${DateFormat('dd MMM yyyy • HH:mm').format(record.timestamp)}  ·  ${record.latitude.toStringAsFixed(5)}, ${record.longitude.toStringAsFixed(5)}', style: const TextStyle(color: AppColors.muted, fontSize: 10.5))])),
                          const StatusPill(text: 'Lokal', color: AppColors.blue),
                        ]),
                      ),
                    )),
            ],
          ),
        ),
      ]),
    );
  }
}

class _AttendanceTime extends StatelessWidget {
  const _AttendanceTime({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9),
        child: Row(children: [
          Icon(icon, color: const Color(0xFFFFB58F), size: 21),
          const SizedBox(width: 9),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)), const SizedBox(height: 3), Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900))]),
        ]),
      );
}
