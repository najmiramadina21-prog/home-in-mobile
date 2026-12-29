import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';
import 'admin_nav.dart';

class AdminHome extends StatelessWidget {
  AdminHome({super.key});

  void _go(int tab, {int inbox = 0, String fin = 'Semua'}) {
    inboxTab.value = inbox;
    financeFilter.value = fin;
    adminTab.value = tab;
  }

  Widget _todo(IconData i, int n, String l, Color c, VoidCallback onTap) => Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              Stack(clipBehavior: Clip.none, children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.withOpacity(.12), borderRadius: BorderRadius.circular(16)),
                  child: Icon(i, color: c),
                ),
                if (n > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: CircleAvatar(radius: 10, backgroundColor: kRed, child: Text('$n', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                  ),
              ]),
              const SizedBox(height: 6),
              Text(l, style: const TextStyle(fontSize: 10), textAlign: TextAlign.center),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final late = S.tenantsB.where((t) => S.tenantStatus(t) == 'Nunggak').toList();
    final payWait = S.paymentsB.where((p) => p.status == 'Menunggu').length;
    final newP = S.reportsB.where((r) => r.byRole == 'penghuni' && r.type != 'log' && r.status == 'Baru').length;
    final newG = S.reportsB.where((r) => r.byRole == 'penjaga' && r.type != 'log' && r.status == 'Baru').length;
    final gedung = S.curB == null ? 'Semua Gedung' : S.bName(S.curB);
    return ListView(padding: const EdgeInsets.all(16), children: [
      GradientHeader(
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Selamat datang, ${S.me!.name}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('Pengelola Utama • $gedung', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
          const Icon(Icons.apartment_rounded, color: Colors.white54, size: 48),
        ]),
      ),
      Row(children: [
        statTile(Icons.meeting_room_rounded, '${S.roomsB.length}', 'Unit Kamar', kBlue),
        const SizedBox(width: 10),
        statTile(Icons.key_rounded, '${S.roomsB.where((r) => r.free).length}', 'Kamar Kosong', kGreen),
      ]),
      Row(children: [
        statTile(Icons.people_rounded, '${S.tenantsB.where((t) => t.roomId != null).length}', 'Penghuni Aktif', kBlue),
        const SizedBox(width: 10),
        statTile(Icons.warning_rounded, '${late.length}', 'Menunggak', kRed),
      ]),
      sectionTitle('Perlu Dikonfirmasi'),
      card(
        pad: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Row(children: [
          _todo(Icons.payments_rounded, payWait, 'Pembayaran', kGreen, () => _go(4, fin: 'Menunggu')),
          _todo(Icons.person_add_alt_1_rounded, S.pendingCount('sewa'), 'Sewa Baru', kBlue, () => _go(3, inbox: 0)),
          _todo(Icons.autorenew_rounded, S.pendingCount('perpanjang'), 'Perpanjang', kOrange, () => _go(3, inbox: 1)),
          _todo(Icons.mark_email_unread_rounded, newP + newG, 'Laporan', kRed, () => _go(3, inbox: (newP == 0 && newG > 0) ? 4 : 3)),
        ]),
      ),
      sectionTitle('Perlu Perhatian'),
      if (late.isEmpty) card(child: const Text('Tidak ada tunggakan 🎉')),
      for (final t in late)
        card(
          child: Row(children: [
            CircleAvatar(backgroundColor: kBlue.withOpacity(.12), child: Text(t.name[0], style: const TextStyle(color: kBlue, fontWeight: FontWeight.bold))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('${S.room(t.roomId)?.name ?? '-'} • ${S.bName(t.buildingId)}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ]),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: kOrange, minimumSize: const Size(0, 38), padding: const EdgeInsets.symmetric(horizontal: 12)),
              onPressed: () => remindForm(context, t),
              icon: const Icon(Icons.notifications_active_rounded, size: 16),
              label: const Text('Ingatkan'),
            ),
          ]),
        ),
      sectionTitle('Pengumuman', trailing: addButton('Buat', () => announceForm(context))),
      if (S.anns.where((a) => a.kind == 'pengumuman').isEmpty) emptyState('Belum ada pengumuman', Icons.campaign_outlined),
      for (final a in S.anns.where((a) => a.kind == 'pengumuman'))
        card(
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.campaign_rounded, color: kBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(a.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(a.body, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 8),
                Row(children: [
                  Pill('Untuk: ${a.audience}', kBlue),
                  const SizedBox(width: 8),
                  Text(dateLabel(a.at), style: const TextStyle(fontSize: 10, color: Colors.black45)),
                ]),
              ]),
            ),
              Column(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.edit_rounded, color: kBlue),
                  tooltip: 'Edit',
                  onPressed: () => announceForm(context, edit: a),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline, color: kRed),
                  tooltip: 'Hapus',
                  onPressed: () async {
                    final ok = await confirmBox(context, title: 'Hapus Pengumuman?', message: '"${a.title}" akan dihapus dari aplikasi penghuni & penjaga.', yes: 'Ya, Hapus', icon: Icons.delete_rounded, color: kRed);
                    if (ok) S.deleteAnn(a);
                  },
                ),
            ]),
          ]),
        ),
    ]);
  }
}