import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'penghuni_pembayaran.dart';

class TenantHome extends StatelessWidget {
  TenantHome({super.key});

  @override
  Widget build(BuildContext context) {
    final me = S.me!;
    final room = S.room(me.roomId);
    final days = room?.end?.difference(DateTime.now()).inDays ?? 0;
    final progress = ((365 - days) / 365).clamp(0.0, 1.0).toDouble();
    final due = S.paysOf(me.id).where((p) => p.status == 'Nunggak').firstOrNull;
    final reminders = S.anns.where((a) => a.kind == 'pengingat' && a.to == me.id).toList();
    final news = S.anns.where((a) => a.kind == 'pengumuman' && (a.audience == 'semua' || a.audience == 'penghuni')).toList();

    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Halo, ${me.name.split(' ').first} 👋', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const Text('Selamat datang di Home-in', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 14),
      GradientHeader(
        child: room == null
            ? const Text('Anda belum menempati kamar. Hubungi pengelola kost untuk informasi lebih lanjut.', style: TextStyle(color: Colors.white))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${room.name} • ${S.bName(room.buildingId)}', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('$days', style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900, height: 1)),
                  const SizedBox(width: 6),
                  const Padding(padding: EdgeInsets.only(bottom: 6), child: Text('hari sisa masa sewa', style: TextStyle(color: Colors.white70))),
                ]),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation(Colors.white)),
                ),
                const SizedBox(height: 8),
                Text('Berakhir ${room.end == null ? '-' : dayLabel(room.end!)}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
      ),
      if (due != null)
        card(
          color: const Color(0xFFFFF3F3),
          child: Row(children: [
            const CircleAvatar(backgroundColor: Color(0x1FC62828), child: Icon(Icons.receipt_long_rounded, color: kRed)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Tagihan ${due.month}', style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(rp(due.amount), style: const TextStyle(color: kRed, fontWeight: FontWeight.w900, fontSize: 16)),
              ]),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kRed, minimumSize: const Size(0, 40)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentPage(due))),
              child: const Text('Bayar'),
            ),
          ]),
        ),
      if (room != null) ...[
        sectionTitle('Fasilitas Kamar Anda'),
        card(
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final id in room.fac)
              if (S.fac(id) != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(facilityIcons[S.fac(id)!.iconIdx], size: 16, color: kBlue),
                    const SizedBox(width: 6),
                    Text(S.fac(id)!.name, style: const TextStyle(fontSize: 12)),
                  ]),
                ),
          ]),
        ),
      ],
      sectionTitle('Pengingat'),
      if (reminders.isEmpty) card(child: const Text('Tidak ada pengingat', style: TextStyle(color: Colors.black54))),
      for (final a in reminders)
        card(
          color: const Color(0xFFFFF4E5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.notifications_active_rounded, color: kOrange),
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
      sectionTitle('Pengumuman'),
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
    ]);
  }
}