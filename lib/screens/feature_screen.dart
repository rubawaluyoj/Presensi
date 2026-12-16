import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';

import '../app_theme.dart';
import '../models/records.dart';
import '../services/app_store.dart';
import '../services/location_service.dart';
import '../widgets/ui_components.dart';

enum TendikFeature { shift, monitoring, salary, leave, grades, news, statistics, location, agenda, overtime }

class FeatureScreen extends StatelessWidget {
  const FeatureScreen({required this.store, required this.feature, super.key});
  final AppStore store;
  final TendikFeature feature;

  String get _title => switch (feature) {
        TendikFeature.shift => 'Jadwal Shift',
        TendikFeature.monitoring => 'Monitoring Presensi',
        TendikFeature.salary => 'Gaji Tendik',
        TendikFeature.leave => 'Izin & Cuti',
        TendikFeature.grades => 'Nilai Tendik',
        TendikFeature.news => 'Berita & Informasi',
        TendikFeature.statistics => 'Statistik',
        TendikFeature.location => 'Lokasi Presensi',
        TendikFeature.agenda => 'Agenda',
        TendikFeature.overtime => 'Lembur',
      };

  @override
  Widget build(BuildContext context) {
    final Widget content = switch (feature) {
      TendikFeature.leave => _LeaveForm(store: store),
      TendikFeature.overtime => _LocalEntryForm(store: store, type: 'Lembur'),
      TendikFeature.agenda => _LocalEntryForm(store: store, type: 'Agenda'),
      TendikFeature.location => const _LocationPanel(),
      TendikFeature.monitoring => _MonitoringPanel(store: store),
      TendikFeature.statistics => _StatisticsPanel(store: store),
      TendikFeature.shift => const _StaticModulePanel(kind: TendikFeature.shift),
      TendikFeature.salary => const _StaticModulePanel(kind: TendikFeature.salary),
      TendikFeature.grades => const _StaticModulePanel(kind: TendikFeature.grades),
      TendikFeature.news => const _StaticModulePanel(kind: TendikFeature.news),
    };

    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: const Color(0xFFFFF4ED), borderRadius: BorderRadius.circular(13)),
            child: const Row(children: [
              Icon(Icons.science_outlined, color: AppColors.orange, size: 17),
              SizedBox(width: 8),
              Expanded(child: Text('Data demo / lokal — belum tersambung ke server UAD.', style: TextStyle(fontSize: 10.5, color: AppColors.ink, fontWeight: FontWeight.w600))),
            ]),
          ),
        ),
        Expanded(child: content),
      ]),
    );
  }
}

class _LeaveForm extends StatefulWidget {
  const _LeaveForm({required this.store});
  final AppStore store;

  @override
  State<_LeaveForm> createState() => _LeaveFormState();
}

class _LeaveFormState extends State<_LeaveForm> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  String _category = 'Cuti';
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 3),
      helpText: isStart ? 'Pilih tanggal mulai' : 'Pilih tanggal selesai',
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isStart) {
        _start = selected;
        if (_end.isBefore(_start)) _end = _start;
      } else {
        _end = selected;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_end.isBefore(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tanggal selesai tidak boleh sebelum tanggal mulai.')));
      return;
    }
    setState(() => _saving = true);
    await widget.store.addLeave(LeaveRecord(
      category: _category,
      startDate: _start,
      endDate: _end,
      reason: _reasonController.text.trim(),
      createdAt: DateTime.now(),
    ));
    _reasonController.clear();
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengajuan disimpan secara lokal.')));
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      AppCard(child: Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Buat pengajuan', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink, fontSize: 16)),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(labelText: 'Jenis pengajuan', prefixIcon: Icon(Icons.category_outlined)),
            items: const ['Cuti', 'Sakit', 'Izin', 'Keperluan keluarga'].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
            onChanged: (value) => setState(() => _category = value ?? 'Cuti'),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _DateSelector(label: 'Mulai', value: dateFormat.format(_start), onTap: () => _pickDate(true))),
            const SizedBox(width: 10),
            Expanded(child: _DateSelector(label: 'Selesai', value: dateFormat.format(_end), onTap: () => _pickDate(false))),
          ]),
          const SizedBox(height: 14),
          TextFormField(
            controller: _reasonController,
            minLines: 3,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Alasan', hintText: 'Tuliskan alasan pengajuan...'),
            validator: (value) => value == null || value.trim().length < 5 ? 'Alasan minimal 5 karakter' : null,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _saving ? null : _submit, child: Text(_saving ? 'Menyimpan...' : 'Simpan Pengajuan Lokal')),
        ]),
      )),
      const SizedBox(height: 22),
      const SectionTitle(title: 'Riwayat pengajuan'),
      const SizedBox(height: 8),
      if (widget.store.leaves.isEmpty)
        const AppCard(child: EmptyState(title: 'Belum ada pengajuan', subtitle: 'Pengajuan demo yang dibuat akan tersimpan di sini.', icon: Icons.event_available_outlined))
      else
        ...widget.store.leaves.map((leave) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text(leave.category, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink))), const StatusPill(text: 'Tersimpan lokal', color: AppColors.blue)]),
                const SizedBox(height: 6),
                Text('${dateFormat.format(leave.startDate)} – ${dateFormat.format(leave.endDate)}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 6),
                Text(leave.reason, style: const TextStyle(color: AppColors.ink, fontSize: 13)),
              ])),
            )),
    ]);
  }
}

class _DateSelector extends StatelessWidget {
  const _DateSelector({required this.label, required this.value, required this.onTap});
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                const SizedBox(height: 5),
                Row(children: [
                  const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.orange),
                  const SizedBox(width: 6),
                  Expanded(child: Text(value, style: const TextStyle(color: AppColors.ink, fontSize: 11.5, fontWeight: FontWeight.w800))),
                ]),
              ],
            ),
          ),
        ),
      );
}

class _LocalEntryForm extends StatefulWidget {
  const _LocalEntryForm({required this.store, required this.type});
  final AppStore store;
  final String type;

  @override
  State<_LocalEntryForm> createState() => _LocalEntryFormState();
}

class _LocalEntryFormState extends State<_LocalEntryForm> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty || _description.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Judul dan keterangan harus diisi.')));
      return;
    }
    setState(() => _saving = true);
    await widget.store.addRequest(LocalRequest(title: _title.text.trim(), description: _description.text.trim(), createdAt: DateTime.now(), type: widget.type));
    _title.clear();
    _description.clear();
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.type} disimpan secara lokal.')));
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.store.requests.where((request) => request.type == widget.type).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Tambah ${widget.type.toLowerCase()}', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink, fontSize: 16)),
        const SizedBox(height: 14),
        TextField(controller: _title, decoration: InputDecoration(labelText: widget.type == 'Agenda' ? 'Nama agenda' : 'Judul lembur', prefixIcon: const Icon(Icons.edit_note_rounded))),
        const SizedBox(height: 12),
        TextField(controller: _description, minLines: 3, maxLines: 4, decoration: const InputDecoration(labelText: 'Keterangan', hintText: 'Tambahkan detail...')),
        const SizedBox(height: 14),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Menyimpan...' : 'Simpan ${widget.type} lokal')),
      ])),
      const SizedBox(height: 22),
      SectionTitle(title: 'Daftar ${widget.type.toLowerCase()}'),
      const SizedBox(height: 8),
      if (items.isEmpty)
        AppCard(child: EmptyState(title: 'Belum ada ${widget.type.toLowerCase()}', subtitle: 'Data yang dibuat akan tersimpan di perangkat.', icon: Icons.event_note_outlined))
      else
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink))), const StatusPill(text: 'Lokal', color: AppColors.blue)]),
                const SizedBox(height: 7),
                Text(item.description, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 7),
                Text(DateFormat('dd MMM yyyy • HH:mm').format(item.createdAt), style: const TextStyle(color: AppColors.muted, fontSize: 10)),
              ])),
            )),
    ]);
  }
}

class _LocationPanel extends StatefulWidget {
  const _LocationPanel();

  @override
  State<_LocationPanel> createState() => _LocationPanelState();
}

class _LocationPanelState extends State<_LocationPanel> {
  final _service = LocationService();
  Position? _position;
  bool _loading = false;
  String? _error;

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      _position = await _service.currentPosition();
    } catch (error) {
      _error = error.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 54, height: 54, decoration: BoxDecoration(color: AppColors.orange.withValues(alpha: .1), borderRadius: BorderRadius.circular(17)), child: const Icon(Icons.my_location_rounded, color: AppColors.orange, size: 26)),
          const SizedBox(height: 14),
          const Text('Periksa lokasi perangkat', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900, fontSize: 17)),
          const SizedBox(height: 6),
          const Text('Aplikasi meminta izin lokasi saat Anda menekan tombol. Koordinat hanya ditampilkan dan tidak dikirim ke server.', style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5)),
          const SizedBox(height: 15),
          FilledButton.icon(onPressed: _loading ? null : _load, icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.gps_fixed_rounded), label: Text(_loading ? 'Mencari GPS...' : 'Ambil lokasi sekarang')),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
          ],
          if (_position != null) ...[
            const SizedBox(height: 16),
            _LocationValue(label: 'Latitude', value: _position!.latitude.toStringAsFixed(7)),
            _LocationValue(label: 'Longitude', value: _position!.longitude.toStringAsFixed(7)),
            _LocationValue(label: 'Akurasi', value: '${_position!.accuracy.toStringAsFixed(1)} meter'),
          ],
        ])),
      ]);
}

class _LocationValue extends StatelessWidget {
  const _LocationValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 10), child: Row(children: [Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12))), Text(value, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 12))]));
}

class _MonitoringPanel extends StatelessWidget {
  const _MonitoringPanel({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final monthRecords = store.attendance.where((record) => record.timestamp.month == DateTime.now().month && record.timestamp.year == DateTime.now().year).toList();
    final checkIns = monthRecords.where((record) => record.type == 'Masuk').length;
    final checkOuts = monthRecords.where((record) => record.type == 'Pulang').length;
    final records = store.attendance.reversed.toList();
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      Row(children: [Expanded(child: _CountCard(label: 'Masuk bulan ini', value: '$checkIns', tint: AppColors.green)), const SizedBox(width: 10), Expanded(child: _CountCard(label: 'Pulang bulan ini', value: '$checkOuts', tint: AppColors.orange))]),
      const SizedBox(height: 20),
      const SectionTitle(title: 'Aktivitas presensi lokal'),
      const SizedBox(height: 8),
      if (records.isEmpty)
        const AppCard(child: EmptyState(title: 'Belum ada aktivitas', subtitle: 'Catat presensi demo untuk melihat ringkasan di sini.', icon: Icons.query_stats_rounded))
      else
        ...records.map((record) => Padding(padding: const EdgeInsets.only(bottom: 8), child: AppCard(padding: const EdgeInsets.all(14), child: Row(children: [Icon(record.type == 'Masuk' ? Icons.login_rounded : Icons.logout_rounded, color: record.type == 'Masuk' ? AppColors.green : AppColors.orange), const SizedBox(width: 10), Expanded(child: Text('Presensi ${record.type}', style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 12))), Text(DateFormat('dd MMM • HH:mm').format(record.timestamp), style: const TextStyle(color: AppColors.muted, fontSize: 10.5))])))),
    ]);
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.label, required this.value, required this.tint});
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: TextStyle(color: tint, fontSize: 25, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11))]));
}

class _StatisticsPanel extends StatelessWidget {
  const _StatisticsPanel({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final values = List<int>.generate(6, (index) {
      final month = DateTime(now.year, now.month - 5 + index);
      return store.attendance.where((record) => record.type == 'Masuk' && record.timestamp.year == month.year && record.timestamp.month == month.month).length;
    });
    final maxValue = values.fold<int>(1, (previous, value) => value > previous ? value : previous);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Presensi masuk · 6 bulan terakhir', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 18),
        ...List.generate(6, (index) {
          final month = DateTime(now.year, now.month - 5 + index);
          final monthLabel = DateFormat('MMM yyyy', 'id_ID').format(month);
          final value = values[index];
          return Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(children: [SizedBox(width: 70, child: Text(monthLabel, style: const TextStyle(color: AppColors.muted, fontSize: 10.5))), Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: value / maxValue, minHeight: 9, backgroundColor: const Color(0xFFF0F1F4), color: AppColors.orange))), const SizedBox(width: 10), SizedBox(width: 20, child: Text('$value', textAlign: TextAlign.end, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 11)))]));
        }),
        const SizedBox(height: 4),
        const Text('Grafik dihitung dari catatan demo lokal di perangkat ini.', style: TextStyle(color: AppColors.muted, fontSize: 10.5)),
      ])),
    ]);
  }
}

class _StaticModulePanel extends StatelessWidget {
  const _StaticModulePanel({required this.kind});
  final TendikFeature kind;

  @override
  Widget build(BuildContext context) {
    final entries = switch (kind) {
      TendikFeature.shift => [
          ('Hari ini', '08:00 – 16:00', 'Shift pagi'),
          ('Besok', '08:00 – 16:00', 'Shift pagi'),
          ('Lusa', 'Libur', 'Tidak ada jadwal'),
        ],
      TendikFeature.salary => [
          ('Gaji pokok', 'Rp 0', 'Nilai contoh — belum dari server'),
          ('Tunjangan', 'Rp 0', 'Nilai contoh — belum dari server'),
          ('Periode', DateFormat('MMMM yyyy', 'id_ID').format(DateTime.now()), 'Periode simulasi'),
        ],
      TendikFeature.grades => [
          ('Penilaian kinerja', 'Belum tersedia', 'Contoh tampilan penilaian'),
          ('Periode penilaian', '${DateTime.now().year}', 'Periode simulasi'),
          ('Status', 'Menunggu data', 'Hubungkan API resmi untuk data aktual'),
        ],
      TendikFeature.news => [
          ('Informasi kepegawaian', 'Pusat informasi', 'Konten contoh, bukan berita resmi UAD'),
          ('Pengumuman kampus', 'Belum ada data baru', 'Hubungkan API resmi untuk berita aktual'),
          ('Agenda universitas', 'Lihat agenda', 'Konten contoh'),
        ],
      _ => <(String, String, String)>[],
    };

    final subtitle = switch (kind) {
      TendikFeature.shift => 'Contoh jadwal kerja. Jadwal aktual harus dimuat dari API resmi.',
      TendikFeature.salary => 'Data keuangan tidak diambil dari server. Nilai berikut hanya placeholder.',
      TendikFeature.grades => 'Ringkasan penilaian sebagai placeholder sampai skema API tersedia.',
      TendikFeature.news => 'Daftar informasi contoh untuk menunjukkan struktur halaman.',
      _ => '',
    };

    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(switch (kind) { TendikFeature.shift => 'Jadwal kerja', TendikFeature.salary => 'Ringkasan penghasilan', TendikFeature.grades => 'Ringkasan penilaian', _ => 'Informasi terbaru' }, style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 11.5, height: 1.45)),
      ])),
      const SizedBox(height: 12),
      ...entries.map((entry) => Padding(padding: const EdgeInsets.only(bottom: 9), child: AppCard(child: Row(children: [Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.orange.withValues(alpha: .1), borderRadius: BorderRadius.circular(13)), child: Icon(switch (kind) { TendikFeature.shift => Icons.calendar_month_rounded, TendikFeature.salary => Icons.payments_outlined, TendikFeature.grades => Icons.workspace_premium_outlined, _ => Icons.article_outlined }, color: AppColors.orange)), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry.$1, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 12)), const SizedBox(height: 3), Text(entry.$3, style: const TextStyle(color: AppColors.muted, fontSize: 10.5))])), Text(entry.$2, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 11))])))),
    ]);
  }
}
