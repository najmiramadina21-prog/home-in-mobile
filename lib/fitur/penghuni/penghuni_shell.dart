import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../widgets/common.dart';
import 'penghuni_home.dart';
import 'penghuni_kontrak.dart';
import 'penghuni_laporan.dart';
import 'penghuni_profil.dart';

class TenantShell extends StatelessWidget {
  const TenantShell({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: S,
        builder: (_, __) => AppShell(
          title: 'Home-in',
          subtitle: '${S.bName(S.me!.buildingId)} • ${S.me!.name.split(' ').first}',
          tabs: [
            (Icons.home_rounded, 'Beranda', TenantHome()),
            (Icons.receipt_long_rounded, 'Sewa', TenantContract()),
            (Icons.campaign_rounded, 'Lapor', TenantReports()),
            (Icons.person_rounded, 'Profil', TenantProfile()),
          ],
        ),
      );
}