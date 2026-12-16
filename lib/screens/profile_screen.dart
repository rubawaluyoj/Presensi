import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/app_store.dart';
import '../widgets/ui_components.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.store, super.key});
  final AppStore store;

  Future<void> _editProfile(BuildContext context) async {
    final nameController = TextEditingController(text: store.displayName);
    final usernameController = TextEditingController(text: store.username);
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah profil lokal'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama tampilan'), validator: (value) => value == null || value.trim().isEmpty ? 'Nama wajib diisi' : null),
            const SizedBox(height: 12),
            TextFormField(controller: usernameController, decoration: const InputDecoration(labelText: 'Username / NIP demo'), validator: (value) => value == null || value.trim().isEmpty ? 'Username wajib diisi' : null),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            await store.updateProfile(name: nameController.text, username: usernameController.text);
            if (dialogContext.mounted) Navigator.pop(dialogContext);
          }, child: const Text('Simpan')),
        ],
      ),
    );
    nameController.dispose();
    usernameController.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari demo?'),
        content: const Text('Sesi demo akan ditutup. Catatan lokal tetap tersimpan di perangkat.'),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Keluar'))],
      ),
    );
    if (confirmed == true) await store.logout();
  }

  @override
  Widget build(BuildContext context) {
    final firstLetter = store.displayName.trim().isEmpty
        ? 'T'
        : store.displayName.trim()[0].toUpperCase();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const Text(
            'Profil',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Informasi akun demo pada perangkat ini.',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 20),
          AppCard(
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColors.orange, AppColors.orangeDark],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.orange.withValues(alpha: .2),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      firstLetter,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 30,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  store.displayName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  store.username,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                const StatusPill(
                  text: 'MODE DEMO LOKAL',
                  color: AppColors.orange,
                ),
                const SizedBox(height: 15),
                OutlinedButton.icon(
                  onPressed: () => _editProfile(context),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Ubah profil'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionTitle(title: 'Ringkasan data lokal'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ProfileMetric(
                  label: 'Presensi',
                  value: '${store.attendance.length}',
                  icon: Icons.fingerprint_rounded,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _ProfileMetric(
                  label: 'Izin',
                  value: '${store.leaves.length}',
                  icon: Icons.event_available_outlined,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _ProfileMetric(
                  label: 'Catatan',
                  value: '${store.requests.length}',
                  icon: Icons.notes_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ProfileAction(
                  icon: Icons.info_outline_rounded,
                  title: 'Tentang aplikasi',
                  subtitle: 'Versi komunitas 1.0.0 · Mode lokal',
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'Tendik UAD Modern',
                    applicationVersion: '1.0.0',
                    applicationLegalese:
                        'Proyek rekonstruksi UI berbasis analisis APK. Bukan aplikasi resmi UAD.',
                  ),
                ),
                const Divider(height: 1, indent: 54),
                _ProfileAction(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privasi data demo',
                  subtitle: 'Catatan disimpan di perangkat ini',
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Privasi mode demo'),
                      content: const Text(
                        'Username demo, profil, catatan izin, agenda, dan presensi demo disimpan lokal menggunakan penyimpanan preferensi perangkat. Password tidak disimpan. Data tidak dikirim ke server UAD.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Mengerti'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            label: const Text(
              'Keluar dari mode demo',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

}

class _ProfileMetric extends StatelessWidget {
  const _ProfileMetric({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => AppCard(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13), child: Column(children: [Icon(icon, color: AppColors.orange, size: 19), const SizedBox(height: 7), Text(value, style: const TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w900)), Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 10))]));
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.ink, size: 19)),
        title: Text(title, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 12)),
        subtitle: Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 10)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
      );
}
