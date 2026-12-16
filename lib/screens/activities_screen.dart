import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/app_store.dart';
import '../widgets/ui_components.dart';
import 'feature_screen.dart';

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({required this.store, super.key});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    const features = [
      _FeatureItem(TendikFeature.shift, 'Jadwal Shift', 'Lihat jadwal kerja', Icons.calendar_month_rounded, AppColors.blue),
      _FeatureItem(TendikFeature.monitoring, 'Monitoring', 'Rekap aktivitas presensi', Icons.query_stats_rounded, AppColors.purple),
      _FeatureItem(TendikFeature.salary, 'Gaji Tendik', 'Ringkasan gaji contoh', Icons.account_balance_wallet_outlined, AppColors.orange),
      _FeatureItem(TendikFeature.leave, 'Izin & Cuti', 'Buat pengajuan lokal', Icons.edit_calendar_rounded, AppColors.teal),
      _FeatureItem(TendikFeature.grades, 'Nilai', 'Ringkasan penilaian contoh', Icons.workspace_premium_outlined, AppColors.green),
      _FeatureItem(TendikFeature.news, 'Berita', 'Informasi contoh', Icons.article_outlined, Color(0xFFCB7B34)),
      _FeatureItem(TendikFeature.statistics, 'Statistik', 'Grafik aktivitas lokal', Icons.bar_chart_rounded, Color(0xFF4778C7)),
      _FeatureItem(TendikFeature.location, 'Lokasi', 'Periksa koordinat GPS', Icons.location_on_outlined, Color(0xFFCF5C75)),
      _FeatureItem(TendikFeature.agenda, 'Agenda', 'Catatan agenda pribadi', Icons.event_note_rounded, Color(0xFF6B80A0)),
      _FeatureItem(TendikFeature.overtime, 'Lembur', 'Catatan lembur lokal', Icons.more_time_rounded, Color(0xFF9070C8)),
    ];

    return SafeArea(
      child: Column(children: [
        const PageIntro(title: 'Layanan', subtitle: 'Pilih modul yang ingin Anda buka.'),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            itemCount: features.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 11, crossAxisSpacing: 11, childAspectRatio: 1.35),
            itemBuilder: (context, index) {
              final item = features[index];
              return FeatureTile(
                title: item.title,
                subtitle: item.subtitle,
                icon: item.icon,
                tint: item.tint,
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FeatureScreen(store: store, feature: item.feature))),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _FeatureItem {
  const _FeatureItem(this.feature, this.title, this.subtitle, this.icon, this.tint);
  final TendikFeature feature;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
}
