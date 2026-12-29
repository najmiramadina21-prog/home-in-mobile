import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'core/store.dart';
import 'core/api.dart';
import 'fitur/auth/login_screen.dart';
import 'fitur/auth/pilih_gedung.dart';
import 'fitur/admin/admin_shell.dart';
import 'fitur/penjaga/penjaga_shell.dart';
import 'fitur/penghuni/penghuni_shell.dart';

void main() => runApp(const HomeInApp());

class HomeInApp extends StatelessWidget {
  const HomeInApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Home-in',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        scrollBehavior: AppScroll(),
        scaffoldMessengerKey: messengerKey,
        home: ListenableBuilder(
          listenable: S,
          builder: (_, __) {
            final u = S.me;
            if (u == null) return const LoginPage();
            if (u.role == 'admin') return const AdminShell();
            // Hanya penjaga yang belum punya gedung memilih gedung. Penghuni memilihnya saat daftar.
            if (u.role == 'penjaga' && u.buildingId == null) return const BuildingPickPage();
            if (u.role == 'penjaga') return const GuardShell();
            return const TenantShell();
          },
        ),
      );
}