import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/report_tile.dart';

class LogTile extends StatelessWidget {
  final Report r;
  const LogTile(this.r, {super.key});
  @override
  Widget build(BuildContext context) {
    final col = r.tag == 'Masuk' ? kGreen : r.tag == 'Keluar' ? kBlue : const Color(0xFF00796B);
    final ic = r.tag == 'Masuk' ? Icons.login_rounded : r.tag == 'Keluar' ? Icons.logout_rounded : Icons.groups_rounded;
    return card(
      color: r.late ? const Color(0xFFFFF3F3) : null,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: col.withOpacity(.12), borderRadius: BorderRadius.circular(14)),
          child: Icon(ic, color: col),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w800))),
              const SizedBox(width: 8),
              Text('${timeLabel(r.at)} WIB', style: const TextStyle(fontSize: 11, color: Colors.black45)),
            ]),
            if (r.body.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(r.body, style: const TextStyle(fontSize: 12.5, color: Colors.black54))),
            if (r.photo != null) Padding(padding: const EdgeInsets.only(top: 8), child: photoThumb(context, r.photo!)),
            if (r.late) const Padding(padding: EdgeInsets.only(top: 8), child: Pill('Lewat jam malam', kRed)),
            Padding(padding: const EdgeInsets.only(top: 6), child: Text(dayLabel(r.at), style: const TextStyle(fontSize: 10, color: Colors.black38))),
            if (S.canModify(r))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    onPressed: () => openEditReport(context, r),
                    icon: const Icon(Icons.edit_rounded, size: 16),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact, foregroundColor: kRed),
                    onPressed: () async {
                      final ok = await confirmBox(context,
                          title: 'Hapus Catatan?',
                          message: 'Catatan "${r.title}" akan dihapus permanen.',
                          yes: 'Ya, Hapus',
                          icon: Icons.delete_rounded,
                          color: kRed);
                      if (ok) S.deleteReport(r);
                    },
                    icon: const Icon(Icons.delete_rounded, size: 16),
                    label: const Text('Hapus'),
                  ),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

class GuardLogs extends StatefulWidget {
  GuardLogs({super.key});
  @override
  State<GuardLogs> createState() => _GuardLogsState();
}

class _GuardLogsState extends State<GuardLogs> {
  String q = '', f = 'Semua';
  @override
  Widget build(BuildContext context) {
    final s = q.toLowerCase();
    final l = S.reportsB.where((r) {
      if (r.type != 'log') return false;
      final okF = f == 'Semua' || (f == 'Lewat Jam Malam' ? r.late : r.tag == f);
      return okF && (s.isEmpty || r.title.toLowerCase().contains(s) || r.body.toLowerCase().contains(s));
    }).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    return ListView(padding: const EdgeInsets.all(16), children: [
      pageTitle('Riwayat Log Akses', 'Seluruh aktivitas gerbang yang tercatat'),
      TextField(
        onChanged: (v) => setState(() => q = v),
        decoration: const InputDecoration(hintText: 'Cari nama penghuni / tamu...', prefixIcon: Icon(Icons.search_rounded), fillColor: Colors.white),
      ),
      const SizedBox(height: 10),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final x in const ['Semua', 'Masuk', 'Keluar', 'Tamu', 'Lewat Jam Malam'])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(x),
                selected: f == x,
                showCheckmark: false,
                selectedColor: kBlue,
                labelStyle: TextStyle(color: f == x ? Colors.white : Colors.black87, fontSize: 12, fontWeight: FontWeight.w600),
                onSelected: (_) => setState(() => f = x),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 14),
      if (l.isEmpty) emptyState('Tidak ada log', Icons.history_rounded),
      for (final r in l) LogTile(r),
    ]);
  }
}