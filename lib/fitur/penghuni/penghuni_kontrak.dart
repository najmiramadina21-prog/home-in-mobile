import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';
import 'penghuni_pembayaran.dart';

class TenantContract extends StatelessWidget {
  TenantContract({super.key});

  void _extendForm(BuildContext c) {
    var m = '6 bulan';
    showForm(
      c,
      title: 'Ajukan Perpanjangan Sewa',
      subtitle: 'Pengajuan akan dikonfirmasi pemilik kost',
      icon: Icons.autorenew_rounded,
      submit: 'Ajukan',
      body: (set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        formLabel('Pilih durasi perpanjangan'),
        chipRow(const ['3 bulan', '6 bulan', '12 bulan'], m, (v) => set(() => m = v)),
        const SizedBox(height: 14),
        const Text('Setelah diajukan, status akan menjadi "Menunggu konfirmasi pemilik kost" sampai disetujui.', style: TextStyle(fontSize: 12, color: Colors.black54)),
      ]),
      onSubmit: () {
        S.request('perpanjang', months: int.parse(m.split(' ').first));
        snack(c, 'Pengajuan perpanjangan dikirim');
        return null;
      },
    );
  }

  Widget _waiting(String text) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(top: 12),
        decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: kOrange)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: kOrange, fontWeight: FontWeight.w700, fontSize: 13))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final me = S.me!;
    final room = S.room(me.roomId);
    final extend = S.pendingReq(me.id, 'perpanjang');
    final stop = S.pendingReq(me.id, 'berhenti');
    final pays = S.paysOf(me.id)..sort((a, b) => b.period.compareTo(a.period));
    final myReqs = S.reqs.where((q) => q.tenantId == me.id).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      pageTitle('Kontrak & Pembayaran', 'Kelola sewa kamar dan tagihan Anda'),
      if (room == null) card(child: const Text('Belum ada kontrak aktif.')),
      if (room != null)
        card(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(gradient: kGrad, borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.bed_rounded, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(room.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text('${room.floor} • ${rp(room.price)}/bulan', style: const TextStyle(color: kBlue, fontWeight: FontWeight.w700, fontSize: 13)),
                ]),
              ),
              const SizedBox(width: 8),
              const Pill('Kontrak Aktif', kGreen),
            ]),
            const Divider(height: 24),
            Row(children: [
              const Icon(Icons.event_available_rounded, size: 18, color: Colors.black54),
              const SizedBox(width: 8),
              Text('Berakhir: ${room.end == null ? '-' : dayLabel(room.end!)}'),
            ]),
            if (extend != null) _waiting('Perpanjangan ${extend.months} bulan menunggu konfirmasi pemilik kost'),
            if (stop != null) _waiting('Pengajuan berhenti sewa menunggu konfirmasi pemilik kost'),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: (extend != null || stop != null) ? null : () => _extendForm(context),
                  icon: const Icon(Icons.autorenew_rounded, size: 18),
                  label: const Text('Perpanjang'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: kRed, side: BorderSide(color: (extend != null || stop != null) ? Colors.black12 : kRed)),
                  onPressed: (extend != null || stop != null)
                      ? null
                      : () async {
                          final ok = await confirmBox(context,
                              title: 'Ajukan Berhenti Sewa?',
                              message: 'Pengajuan akan dikirim ke pemilik kost untuk dikonfirmasi.',
                              yes: 'Ya, Ajukan',
                              icon: Icons.exit_to_app_rounded,
                              color: kRed);
                          if (ok) {
                            S.request('berhenti');
                            if (context.mounted) snack(context, 'Pengajuan berhenti sewa dikirim');
                          }
                        },
                  icon: const Icon(Icons.exit_to_app_rounded, size: 18),
                  label: const Text('Berhenti'),
                ),
              ),
            ]),
          ]),
        ),
      if (myReqs.isNotEmpty) ...[
        sectionTitle('Status Pengajuan'),
        for (final q in myReqs)
          card(
            child: Row(children: [
              Icon(q.kind == 'perpanjang' ? Icons.autorenew_rounded : Icons.exit_to_app_rounded, color: kBlue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(q.kind == 'perpanjang' ? 'Perpanjang ${q.months} bulan' : 'Berhenti sewa', style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(dateLabel(q.at), style: const TextStyle(fontSize: 11, color: Colors.black45)),
                ]),
              ),
              const SizedBox(width: 10),
              Pill(q.status == 'Menunggu' ? 'Menunggu konfirmasi' : q.status, statusColor(q.status)),
            ]),
          ),
      ],
      sectionTitle('Tagihan & Riwayat Pembayaran'),
      if (pays.isEmpty) emptyState('Belum ada tagihan', Icons.receipt_long_outlined),
      for (final p in pays)
        card(
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Sewa ${p.month}', style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(rp(p.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                if (p.status == 'Menunggu') const Text('Menunggu konfirmasi pemilik', style: TextStyle(fontSize: 11, color: kOrange)),
              ]),
            ),
            const SizedBox(width: 10),
            Pill(p.status, statusColor(p.status)),
            if (p.status == 'Nunggak') ...[
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 38), padding: const EdgeInsets.symmetric(horizontal: 14)),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentPage(p))),
                child: const Text('Bayar'),
              ),
            ],
          ]),
        ),
    ]);
  }
}