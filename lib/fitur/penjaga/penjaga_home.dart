import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/report_tile.dart';
import 'penjaga_logs.dart';

class GuardDashboard extends StatelessWidget {
  GuardDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final shift = (now.hour >= 18 || now.hour < 6) ? 'Shift Malam' : 'Shift Siang';
    final news = S.anns.where((a) => a.kind == 'pengumuman' && (a.audience == 'semua' || a.audience == 'penjaga')).toList();
    final broken = S.reportsB.where((r) => r.type == 'rusak' && r.byRole == 'penghuni' && r.status != 'Selesai').toList();
    final logs = S.reportsB.where((r) => r.type == 'log').take(3).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      GradientHeader(
        gradient: const LinearGradient(colors: [kNavy, Color(0xFF1F6FD1)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Pill(shift, Colors.white),
              const SizedBox(height: 10),
              Text('Halo, ${S.me!.name}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('${S.bName(S.me!.buildingId)} • ${dayLabel(now)} • Jam malam 23:00', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
          Column(children: [
            const Icon(Icons.shield_rounded, color: Colors.white54, size: 44),
            Text(timeLabel(now), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
          ]),
        ]),
      ),
      Row(children: [
        statTile(Icons.login_rounded, '${S.logsToday('Masuk')}', 'Masuk Hari Ini', kGreen),
        const SizedBox(width: 10),
        statTile(Icons.logout_rounded, '${S.logsToday('Keluar')}', 'Keluar Hari Ini', kBlue),
      ]),
      Row(children: [
        statTile(Icons.groups_rounded, '${S.logsToday('Tamu')}', 'Tamu Hari Ini', const Color(0xFF00796B)),
        const SizedBox(width: 10),
        statTile(Icons.nightlight_round, '${S.logsToday('', late: true)}', 'Lewat Jam Malam', kRed),
      ]),
      sectionTitle('Pengumuman dari Pemilik'),
      if (news.isEmpty) card(child: const Text('Belum ada pengumuman', style: TextStyle(color: Colors.black54))),
      for (final a in news)
        card(
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.campaign_rounded, color: kBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(a.body, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 6),
                Text(dateLabel(a.at), style: const TextStyle(fontSize: 10, color: Colors.black45)),
              ]),
            ),
          ]),
        ),
      sectionTitle('Fasilitas Rusak dari Penghuni'),
      if (broken.isEmpty) card(child: const Text('Tidak ada laporan fasilitas rusak 👍', style: TextStyle(color: Colors.black54))),
      for (final r in broken) ReportTile(r, canProcess: true),
      sectionTitle('Aktivitas Terbaru'),
      if (logs.isEmpty) emptyState('Belum ada aktivitas', Icons.history_rounded),
      for (final r in logs) LogTile(r),
    ]);
  }
}