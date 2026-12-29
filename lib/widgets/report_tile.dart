import 'dart:typed_data';
import '../fitur/penjaga/penjaga_form_log.dart';
import 'package:flutter/material.dart';
import '../core/store.dart';
import '../core/theme.dart';
import 'common.dart';
import 'forms.dart';

/// Foto lampiran: ketuk untuk memperbesar.
Widget photoThumb(BuildContext c, Uint8List b) => GestureDetector(
      onTap: () => showDialog(
        context: c,
        builder: (_) => Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(12),
          child: InteractiveViewer(child: Image.memory(b)),
        ),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.memory(b, height: 150, width: double.infinity, fit: BoxFit.cover)),
    );

/// Membuka form edit yang sama dengan form tambah, sesuai jenis laporan.
void openEditReport(BuildContext c, Report r) {
  if (r.type == 'log') {
    logForm(c, r.tag.isEmpty ? 'Masuk' : r.tag, edit: r);
    return;
  }
  final keys = r.byRole == 'penjaga'
      ? const ['rusak', 'izin_malam', 'pelanggaran', 'lama_pergi']
      : const ['rusak', 'keluhan', 'saran', 'izin_malam', 'tamu', 'lama_pergi'];
  reportForm(c, keys, edit: r);
}

class ReportTile extends StatelessWidget {
  final Report r;
  final bool canReply, canProcess;
  const ReportTile(this.r, {super.key, this.canReply = false, this.canProcess = false});

  @override
  Widget build(BuildContext context) {
    final meta = typeMeta[r.type] ?? (Icons.report_rounded, kBlue);
    final mine = S.canModify(r);
    return card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: meta.$2.withOpacity(.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(meta.$1, color: meta.$2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 2),
              Text(reportTypes[r.type] ?? r.type, style: TextStyle(fontSize: 11, color: meta.$2, fontWeight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(width: 10),
          Pill(r.status, statusColor(r.status)),
        ]),
        if (r.body.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 10), child: Text(r.body, style: const TextStyle(color: Colors.black87, fontSize: 13))),
        if (r.photo != null) Padding(padding: const EdgeInsets.only(top: 10), child: photoThumb(context, r.photo!)),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.person_outline, size: 14, color: Colors.black45),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              '${r.by} (${r.byRole}) • ${r.buildingId == null ? '' : '${S.bName(r.buildingId)} • '}${dateLabel(r.at)}',
              style: const TextStyle(fontSize: 11, color: Colors.black45),
            ),
          ),
        ]),
        if (r.reply != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Tanggapan Pengelola', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: kBlue)),
              const SizedBox(height: 4),
              Text(r.reply!),
            ]),
          ),
                if ((canProcess && r.status == 'Baru') || (canReply && r.status != 'Selesai') || mine)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.end, children: [
              if (mine)
                OutlinedButton.icon(
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Edit'),
                  onPressed: () => openEditReport(context, r),
                ),
              if (mine)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: kRed, side: const BorderSide(color: kRed)),
                  icon: const Icon(Icons.delete_rounded, size: 18),
                  label: const Text('Hapus'),
                  onPressed: () async {
                    final ok = await confirmBox(context,
                        title: 'Hapus Laporan?',
                        message: 'Laporan "${r.title}" akan dihapus permanen.',
                        yes: 'Ya, Hapus',
                        icon: Icons.delete_rounded,
                        color: kRed);
                    if (ok) {
                      S.deleteReport(r);
                      if (context.mounted) snack(context, 'Laporan dihapus');
                    }
                  },
                ),
              if (canProcess && r.status == 'Baru')
                OutlinedButton.icon(
                  icon: const Icon(Icons.engineering_rounded, size: 18),
                  label: const Text('Tandai Diproses'),
                  onPressed: () async {
                    final ok = await confirmBox(context,
                        title: 'Tandai Diproses?', message: 'Laporan "${r.title}" akan ditandai sedang ditangani.', icon: Icons.engineering_rounded);
                    if (ok) S.setStatus(r, 'Diproses');
                  },
                ),
              if (canReply && r.status != 'Selesai')
                FilledButton.icon(
                  icon: const Icon(Icons.reply_rounded, size: 18),
                  label: const Text('Tanggapi'),
                  onPressed: () => replyForm(context, r),
                ),
            ]),
          ),
      ]),
    );
  }
}