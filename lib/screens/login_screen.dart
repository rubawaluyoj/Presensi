import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/app_store.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.store, super.key});
  final AppStore store;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Tendik Demo');
  final _usernameController = TextEditingController(text: 'demo');
  final _passwordController = TextEditingController(text: 'demo123');
  bool _hidePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _enterDemo() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await widget.store.loginDemo(
      name: _nameController.text,
      username: _usernameController.text,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 230,
                    child: Stack(fit: StackFit.expand, children: [
                      Image.asset('assets/images/kampusuad.jpg', fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.ink.withValues(alpha: .18), AppColors.ink.withValues(alpha: .88)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 22,
                        child: Row(children: [
                          Container(
                            width: 58,
                            height: 58,
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
                            child: Image.asset('assets/images/logo-myuad.png', fit: BoxFit.contain),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('TENDIK UAD', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                            SizedBox(height: 4),
                            Text('Portal Tenaga Kependidikan', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ])),
                        ]),
                      ),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: Form(
                      key: _formKey,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Selamat datang', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.ink)),
                        const SizedBox(height: 7),
                        const Text('Masuk ke ruang kerja tenaga kependidikan.', style: TextStyle(color: AppColors.muted, fontSize: 14)),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(color: const Color(0xFFFFF5EF), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFFFE1D1))),
                          child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Icon(Icons.science_outlined, color: AppColors.orange, size: 20),
                            SizedBox(width: 10),
                            Expanded(child: Text('MODE DEMO LOKAL\nAplikasi ini belum terhubung ke autentikasi resmi UAD. Gunakan tombol masuk demo untuk mencoba layar dan alur lokal.', style: TextStyle(color: AppColors.ink, fontSize: 11.5, height: 1.45, fontWeight: FontWeight.w600))),
                          ]),
                        ),
                        const SizedBox(height: 19),
                        const _FieldLabel('Nama tampilan'),
                        const SizedBox(height: 7),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), hintText: 'Nama Anda'),
                          validator: (value) => value == null || value.trim().isEmpty ? 'Nama harus diisi' : null,
                        ),
                        const SizedBox(height: 15),
                        const _FieldLabel('Username / NIP (demo)'),
                        const SizedBox(height: 7),
                        TextFormField(
                          controller: _usernameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(prefixIcon: Icon(Icons.badge_outlined), hintText: 'Masukkan username'),
                          validator: (value) => value == null || value.trim().isEmpty ? 'Username harus diisi' : null,
                        ),
                        const SizedBox(height: 15),
                        const _FieldLabel('Password demo'),
                        const SizedBox(height: 7),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _hidePassword,
                          onFieldSubmitted: (_) => _enterDemo(),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline),
                            hintText: 'Masukkan password demo',
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _hidePassword = !_hidePassword),
                              icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            ),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Password demo harus diisi' : null,
                        ),
                        const SizedBox(height: 22),
                        FilledButton.icon(
                          onPressed: _isLoading ? null : _enterDemo,
                          icon: _isLoading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Masuk ke Mode Demo'),
                        ),
                        const SizedBox(height: 14),
                        const Center(child: Text('Build komunitas • Bukan aplikasi resmi UAD', style: TextStyle(color: AppColors.muted, fontSize: 11))),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Text(label, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 12));
}
