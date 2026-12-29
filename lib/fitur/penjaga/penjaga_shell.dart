import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../widgets/common.dart';
import 'penjaga_home.dart';
import 'penjaga_catat.dart';
import 'penjaga_logs.dart';
import 'penjaga_laporan.dart';

class GuardShell extends StatelessWidget {
  const GuardShell({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: S,
        builder: (_, __) => AppShell(
          title: 'Pos Penjagaan',
          subtitle: '${S.bName(S.me!.buildingId)} • ${S.me!.name}',
          tabs: [
            (Icons.space_dashboard_rounded, 'Dashboard', GuardDashboard()),
            (Icons.edit_note_rounded, 'Catat', GuardCatat()),
            (Icons.history_rounded, 'Riwayat', GuardLogs()),
            (Icons.report_rounded, 'Lapor', GuardReports()),
          ],
        ),
      );
}