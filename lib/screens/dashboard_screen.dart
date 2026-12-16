import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_theme.dart';
import '../services/app_store.dart';
import '../widgets/ui_components.dart';
import 'feature_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({required this.store, required this.onOpenAttendance, super.key});

  final AppStore store;
  final VoidCallback onOpenAttendance;

  void _open(BuildContext context, TendikFeature feature) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FeatureScreen(store: store, feature: feature)));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now);
    final checkIn = store.todayCheckIn;
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.orange,
        onRefresh: () async => Future<void>.delayed(const Duration(milliseconds: 350)),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('TENDIK UAD', style: TextStyle(color: AppColors.orange, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                    const SizedBox(height: 3),
                    Text(day, style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
                  ])),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
                    child: const Icon(Icons.notifications_none_rounded, color: AppColors.ink),
                  ),
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Container(
                  height: 190,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(25)),
                  child: Stack(fit: StackFit.expand, children: [
                    Image.asset('assets/images/kampusuad.jpg', fit: BoxFit.cover),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [const Color(0xFF182238).withValues(alpha: .94), const Color(0xFF182238).withValues(alpha: .72), const Color(0xFF182238).withValues(alpha: .18)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 19,
                      top: 18,
                      right: 18,
                      child: Row(children: [
                        const Expanded(child: Text('RUANG KERJA\nTENAGA KEPENDIDIKAN', style: TextStyle(color: Colors.white70, fontSize: 9.5, letterSpacing: 1.2, fontWeight: FontWeight.w800, height: 1.4))),
                        Image.asset('assets/images/logo-uad-white.png', height: 34, fit: BoxFit.contain),
                      ]),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 18,
                      right: 18,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Halo,', style: TextStyle(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(store.displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.verified_user_outlined, color: Color(0xFFFFC5A8), size: 14),
                          const SizedBox(width: 6),
                          const Text('Mode demo lokal', style: TextStyle(color: Color(0xFFFFD7C5), fontSize: 11, fontWeight: FontWeight.w700)),
                          const Spacer(),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 17),
                        ]),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 19, 20, 0),
              sliver: SliverToBoxAdapter(
                child: AppCard(
                  padding: const EdgeInsets.all(17),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Expanded(child: Text('Presensi hari ini', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink, fontSize: 15))),
                      StatusPill(text: checkIn == null ? 'Belum presensi' : 'Sudah masuk', color: checkIn == null ? AppColors.orange : AppColors.green),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: _TimeBlock(icon: Icons.login_rounded, title: 'Jam masuk', value: checkIn == null ? '--:--' : DateFormat('HH:mm').format(checkIn.timestamp), color: AppColors.green)),
                      Container(width: 1, height: 44, color: AppColors.border),
                      Expanded(child: _TimeBlock(icon: Icons.logout_rounded, title: 'Jam pulang', value: store.todayCheckOut == null ? '--:--' : DateFormat('HH:mm').format(store.todayCheckOut!.timestamp), color: AppColors.orange)),
                    ]),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onOpenAttendance,
                        icon: const Icon(Icons.fingerprint_rounded),
                        label: const Text('Buka Presensi'),
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              sliver: SliverToBoxAdapter(child: const SectionTitle(title: 'Akses cepat')),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 11, 20, 0),
              sliver: SliverGrid.count(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.06,
                children: [
                  FeatureTile(title: 'Shift', subtitle: 'Jadwal kerja', icon: Icons.calendar_month_rounded, tint: AppColors.blue, onTap: () => _open(context, TendikFeature.shift)),
                  FeatureTile(title: 'Izin', subtitle: 'Pengajuan izin', icon: Icons.edit_calendar_rounded, tint: AppColors.teal, onTap: () => _open(context, TendikFeature.leave)),
                  FeatureTile(title: 'Gaji', subtitle: 'Informasi gaji', icon: Icons.account_balance_wallet_outlined, tint: AppColors.orange, onTap: () => _open(context, TendikFeature.salary)),
                  FeatureTile(title: 'Monitoring', subtitle: 'Rekap presensi', icon: Icons.query_stats_rounded, tint: AppColors.purple, onTap: () => _open(context, TendikFeature.monitoring)),
                  FeatureTile(title: 'Nilai', subtitle: 'Penilaian', icon: Icons.workspace_premium_outlined, tint: AppColors.green, onTap: () => _open(context, TendikFeature.grades)),
                  FeatureTile(title: 'Berita', subtitle: 'Informasi', icon: Icons.article_outlined, tint: const Color(0xFFCB7B34), onTap: () => _open(context, TendikFeature.news)),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 9),
              sliver: SliverToBoxAdapter(child: const SectionTitle(title: 'Ringkasan aktivitas')),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
              sliver: SliverToBoxAdapter(
                child: Row(children: [
                  Expanded(child: _SummaryCard(icon: Icons.check_circle_outline, label: 'Presensi bulan ini', value: '${store.attendanceThisMonth}', tint: AppColors.green)),
                  const SizedBox(width: 10),
                  Expanded(child: _SummaryCard(icon: Icons.description_outlined, label: 'Pengajuan lokal', value: '${store.leaves.length + store.requests.length}', tint: AppColors.blue)),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  const _TimeBlock({required this.icon, required this.title, required this.value, required this.color});
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        child: Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 19)),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: AppColors.muted, fontSize: 10.5)), const SizedBox(height: 3), Text(value, style: const TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w900))])),
        ]),
      );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.icon, required this.label, required this.value, required this.tint});
  final IconData icon;
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: tint.withValues(alpha: .11), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: tint, size: 20)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.ink)), Text(label, style: const TextStyle(fontSize: 10, color: AppColors.muted))])),
        ]),
      );
}
