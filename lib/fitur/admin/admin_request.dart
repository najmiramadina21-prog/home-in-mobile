import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';

class AdminRequests extends StatelessWidget {
  final String kind;
  AdminRequests(this.kind, {super.key});

  static const _title = {
    'sewa': ('Pengajuan Sewa Calon Penghuni', 'Pengajuan masuk dari website Home-in (data contoh)', Icons.person_add_alt_1_rounded, kBlue),
    'perpanjang': ('Pengajuan Perpanjang Sewa', 'Diajukan oleh penghuni aktif', Icons.autorenew_rounded, kOrange),
    'berhenti': ('Pengajuan Berhenti Sewa', 'Penghuni mengajukan mengakhiri sewa', Icons.exit_to_app_rounded, kRed),
  };

  Future<void> _decide(BuildContext c, Req q, bool ok) async {
    final what = {'sewa': 'pengajuan sewa', 'perpanjang': 'perpanjangan sewa', 'berhenti': 'berhenti sewa'}[q.kind]!;
    final yes = await confirmBox(
      c,
      title: ok ? 'Setujui ${what[0].toUpperCase()}${what.substring(1)}?' : 'Tolak ${what[0].toUpperCase()}${what.substring(1)}?',
      message: ok
          ? 'Anda akan menyetujui $what dari ${q.name}.'
          : 'Anda akan menolak $what dari ${q.name}. Tindakan ini tidak dapat dibatalkan.',
      yes: ok ? 'Ya, Setujui' : 'Ya, Tolak',
      icon: ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
      color: ok ? kGreen : kRed,
    );
    if (!yes) return;
    final info = S.decide(q, ok);
    if (!c.mounted) return;
    if (ok && info != null) {
      infoBox(c, 'Berhasil', info);
    } else {
      snack(c, ok ? 'Pengajuan disetujui' : 'Pengajuan ditolak');
    }
  }

  Widget _row(IconData i, String t) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(children: [
          Icon(i, size: 15, color: Colors.black45),
          const SizedBox(width: 8),
          Expanded(child: Text(t, style: const TextStyle(fontSize: 12.5))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final meta = _title[kind]!;
    final list = S.reqsB.where((q) => q.kind == kind).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      pageTitle(meta.$1, meta.$2),
      if (list.isEmpty) emptyState('Belum ada pengajuan', meta.$3),
      for (final q in list)
        card(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(radius: 22, backgroundColor: meta.$4.withOpacity(.12), child: Icon(meta.$3, color: meta.$4)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(q.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  Text(kind == 'sewa' ? 'Calon penghuni • via website' : 'Penghuni aktif', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                ]),
              ),
              const SizedBox(width: 10),
              Pill(q.status, statusColor(q.status)),
            ]),
            const SizedBox(height: 6),
            _row(Icons.phone_rounded, q.phone),
            _row(Icons.email_rounded, q.email),
            _row(Icons.bed_rounded, '${S.room(q.roomId)?.name ?? '-'} • ${S.bName(q.buildingId)}'),
            if (kind != 'berhenti') _row(Icons.timelapse_rounded, 'Durasi: ${q.months} bulan'),
            _row(Icons.schedule_rounded, 'Diajukan ${dateLabel(q.at)}'),
            if (q.status == 'Menunggu') ...[
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: kRed, side: const BorderSide(color: kRed)),
                    onPressed: () => _decide(context, q, false),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: kGreen),
                    onPressed: () => _decide(context, q, true),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Setujui'),
                  ),
                ),
              ]),
            ],
          ]),
        ),
    ]);
  }
}