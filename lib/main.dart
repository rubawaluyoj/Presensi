import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app_theme.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';
  final store = AppStore();
  await store.initialize();
  runApp(TendikModernApp(store: store));
}

class TendikModernApp extends StatelessWidget {
  const TendikModernApp({required this.store, super.key});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Tendik UAD Modern',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: store.isLoggedIn ? HomeShell(store: store) : LoginScreen(store: store),
        );
      },
    );
  }
}
