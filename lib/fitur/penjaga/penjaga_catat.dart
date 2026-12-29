import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'penjaga_form_log.dart';
import 'penjaga_logs.dart';

class GuardCatat extends StatelessWidget {
  GuardCatat({super.key});

  Widget _action(BuildContext c, String t, String sub, IconData i, Color col) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [col, col.withOpacity(.78)]),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: col.withOpacity(.3), blurRadius: 12, offset: const Offset(0, 5))],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => logForm(c, t),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                CircleAvatar(radius: 26, backgroundColor: Colors.white24, child: Icon(i, color: Colors.white, size: 28)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Catat $t', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
                    Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ]),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ]),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final logs = S.reportsB.where((r) => r.type == 'log').take(5).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      pageTitle('Catat Aktivitas Gerbang', 'Pilih jenis aktivitas yang ingin dicatat'),
      _action(context, 'Masuk', 'Penghuni pulang ke kost', Icons.login_rounded, kGreen),
      _action(context, 'Keluar', 'Penghuni keluar dari kost', Icons.logout_rounded, kBlue),
      _action(context, 'Tamu', 'Kunjungan teman / keluarga', Icons.groups_rounded, const Color(0xFF00796B)),
      sectionTitle('Baru Dicatat'),
      if (logs.isEmpty) emptyState('Belum ada log', Icons.history_rounded),
      for (final r in logs) LogTile(r),
    ]);
  }
}