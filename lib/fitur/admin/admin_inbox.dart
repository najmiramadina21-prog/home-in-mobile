import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../widgets/common.dart';
import '../../widgets/report_tile.dart';
import '../penjaga/penjaga_logs.dart';
import 'admin_nav.dart';
import 'admin_request.dart';

class AdminInbox extends StatefulWidget {
  AdminInbox({super.key});
  @override
  State<AdminInbox> createState() => _AdminInboxState();
}

class _AdminInboxState extends State<AdminInbox> with SingleTickerProviderStateMixin {
  late final TabController tc;

  @override
  void initState() {
    super.initState();
    tc = TabController(length: 6, vsync: this, initialIndex: inboxTab.value.clamp(0, 5));
    inboxTab.value = 0;
  }

  @override
  void dispose() {
    tc.dispose();
    super.dispose();
  }

  Widget _reports(String role) {
    final l = S.reportsB.where((r) => r.byRole == role && r.type != 'log').toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      pageTitle(role == 'penghuni' ? 'Laporan dari Penghuni' : 'Laporan dari Penjaga', 'Keluhan, saran, fasilitas rusak, izin, dan lainnya'),
      if (l.isEmpty) emptyState('Belum ada laporan', Icons.inbox_outlined),
      for (final r in l) ReportTile(r, canReply: true),
    ]);
  }

  String _n(String t, int n) => n > 0 ? '$t ($n)' : t;

  @override
  Widget build(BuildContext context) {
    final newP = S.reportsB.where((r) => r.byRole == 'penghuni' && r.type != 'log' && r.status == 'Baru').length;
    final newG = S.reportsB.where((r) => r.byRole == 'penjaga' && r.type != 'log' && r.status == 'Baru').length;
    final lateToday = S.logsToday('', late: true);
    return Column(children: [
      Container(
        color: Colors.white,
        child: TabBar(controller: tc, isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
          Tab(text: _n('Sewa Baru', S.pendingCount('sewa'))),
          Tab(text: _n('Perpanjang', S.pendingCount('perpanjang'))),
          Tab(text: _n('Berhenti Sewa', S.pendingCount('berhenti'))),
          Tab(text: _n('Lap. Penghuni', newP)),
          Tab(text: _n('Lap. Penjaga', newG)),
          Tab(text: _n('Log Gerbang', lateToday)),
        ]),
      ),
      Expanded(
        child: TabBarView(controller: tc, children: [
          AdminRequests('sewa'),
          AdminRequests('perpanjang'),
          AdminRequests('berhenti'),
          _reports('penghuni'),
          _reports('penjaga'),
          GuardLogs(),
        ]),
      ),
    ]);
  }
}