import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../widgets/common.dart';
import 'admin_nav.dart';
import 'admin_home.dart';
import 'admin_kamar.dart';
import 'admin_penghuni.dart';
import 'admin_inbox.dart';
import 'admin_keuangan.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: S,
        builder: (_, __) => AppShell(
          title: 'Home-in Admin',
          subtitle: '${S.me!.name} • ${S.curB == null ? 'Semua Gedung' : S.bName(S.curB)}',
          nav: adminTab,
          top: const BuildingBar(),
          tabs: [
            (Icons.dashboard_rounded, 'Beranda', AdminHome()),
            (Icons.apartment_rounded, 'Kamar', AdminRooms()),
            (Icons.people_alt_rounded, 'Penghuni', AdminTenants()),
            (Icons.inbox_rounded, 'Inbox', AdminInbox()),
            (Icons.bar_chart_rounded, 'Keuangan', AdminFinance()),
          ],
        ),
      );
}