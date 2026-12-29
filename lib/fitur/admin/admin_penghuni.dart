import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';

void tenantForm(BuildContext c, [AppUser? t]) {
  final n = TextEditingController(text: t?.name), e = TextEditingController(text: t?.email);
  final h = TextEditingController(text: t?.phone), p = TextEditingController(), j = TextEditingController(text: t?.job);
  String? roomId = t?.roomId;
  String? bid = t?.buildingId ?? S.curB ?? S.buildings.firstOrNull?.id;
  DateTime since = t?.since ?? DateTime.now();
  DateTime end = S.room(t?.roomId)?.end ?? DateTime.now().add(const Duration(days: 365));
  showForm(
    c,
    title: t == null ? 'Tambah Penghuni' : 'Edit Penghuni',
    subtitle: 'Data akun dan kamar penghuni',
    icon: Icons.person_add_alt_1_rounded,
    body: (set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      field(n, 'Nama lengkap', icon: Icons.person_rounded),
      field(e, 'Email', icon: Icons.email_rounded, type: TextInputType.emailAddress),
      field(h, 'No. HP', icon: Icons.phone_rounded, type: TextInputType.phone),
      field(j, 'Pekerjaan / kampus', icon: Icons.work_rounded),
      field(p, t == null ? 'Password (min. 6 karakter)' : 'Password baru (kosongkan jika tidak diganti)', icon: Icons.lock_rounded, obscure: true),
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String?>(
          value: roomId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Kamar', prefixIcon: Icon(Icons.bed_rounded, size: 20)),
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('Tanpa kamar')),
            for (final r in S.rooms.where((r) => r.free || r.id == t?.roomId))
              DropdownMenuItem<String?>(value: r.id, child: Text('${S.bName(r.buildingId)} • ${r.name}', overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => set(() => roomId = v),
        ),
      ),
      if (roomId == null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DropdownButtonFormField<String?>(
            value: bid,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Gedung', prefixIcon: Icon(Icons.apartment_rounded, size: 20)),
            items: [for (final b in S.buildings) DropdownMenuItem<String?>(value: b.id, child: Text(b.name))],
            onChanged: (v) => set(() => bid = v),
          ),
        ),
      if (roomId != null) ...[
        dateRow(c, 'Tanggal mulai sewa', since, (v) => set(() => since = v)),
        dateRow(c, 'Tanggal sewa berakhir', end, (v) => set(() => end = v), first: since),
      ],
    ]),
    onSubmit: () {
      if (roomId != null && !end.isAfter(since)) return 'Tanggal berakhir harus setelah tanggal mulai';
      if (roomId == null && bid == null) return 'Pilih gedung penghuni';
      final err = S.saveTenant(t,
          name: n.text,
          email: e.text,
          phone: h.text,
          pass: p.text,
          roomId: roomId,
          job: j.text,
          since: roomId == null ? null : since,
          end: roomId == null ? null : end);
      if (err == null) snack(c, t == null ? 'Penghuni ditambahkan' : 'Data penghuni diperbarui');
      return err;
    },
  );
}

class AdminTenants extends StatefulWidget {
  AdminTenants({super.key});
  @override
  State<AdminTenants> createState() => _AdminTenantsState();
}

class _AdminTenantsState extends State<AdminTenants> {
  String q = '', f = 'Semua';
  static const filters = ['Semua', 'Lunas', 'Nunggak', 'Menunggu', 'Tanpa Kamar'];

  @override
  Widget build(BuildContext context) {
    final all = S.tenantsB;
    final s = q.toLowerCase();
    final list = all.where((t) {
      final okQ = s.isEmpty ||
          t.name.toLowerCase().contains(s) ||
          t.email.toLowerCase().contains(s) ||
          (S.room(t.roomId)?.name.toLowerCase().contains(s) ?? false);
      return okQ && (f == 'Semua' || S.tenantStatus(t) == f);
    }).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      titleWithAdd('Kelola Penghuni', '${all.length} akun • ${S.curB == null ? 'Semua Gedung' : S.bName(S.curB)}', 'Tambah', () => tenantForm(context)),
      TextField(
        onChanged: (v) => setState(() => q = v),
        decoration: const InputDecoration(hintText: 'Cari nama, email, atau kamar...', prefixIcon: Icon(Icons.search_rounded), fillColor: Colors.white),
      ),
      const SizedBox(height: 10),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final x in filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('$x (${x == 'Semua' ? all.length : all.where((t) => S.tenantStatus(t) == x).length})'),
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
      if (list.isEmpty) emptyState('Penghuni tidak ditemukan', Icons.person_search_rounded),
      for (final t in list) _card(context, t),
    ]);
  }

  Widget _card(BuildContext c, AppUser t) {
    final r = S.room(t.roomId);
    final st = S.tenantStatus(t);
    final ps = S.paysOf(t.id)..sort((a, b) => b.period.compareTo(a.period));
    final last = ps.isEmpty ? null : ps.first;
    return card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 24, backgroundColor: kBlue.withOpacity(.12), child: Text(t.name[0], style: const TextStyle(color: kBlue, fontWeight: FontWeight.w900, fontSize: 18))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 2),
              Text(r == null ? 'Belum menempati kamar' : '${r.name} • ${S.bName(r.buildingId)}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
              Text(t.phone.isEmpty ? t.email : t.phone, style: const TextStyle(fontSize: 11, color: Colors.black45)),
            ]),
          ),
          const SizedBox(width: 12),
          Pill(st, statusColor(st)),
        ]),
        if (last != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.receipt_long_rounded, color: kBlue, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Tagihan ${last.month}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  Text(rp(last.amount), style: const TextStyle(fontWeight: FontWeight.w800)),
                ]),
              ),
              const SizedBox(width: 16),
              Pill(last.status, statusColor(last.status)),
            ]),
          ),
        ],
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (last?.status == 'Menunggu')
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: kGreen, minimumSize: const Size(0, 40)),
              onPressed: () => confirmPayment(c, last!),
              icon: const Icon(Icons.verified_rounded, size: 18),
              label: const Text('Konfirmasi Bayar'),
            ),
          if (st == 'Nunggak')
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: kOrange, minimumSize: const Size(0, 40)),
              onPressed: () => remindForm(c, t),
              icon: const Icon(Icons.notifications_active_rounded, size: 18),
              label: const Text('Ingatkan'),
            ),
          if (r != null)
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: kBlue, foregroundColor: Colors.white, minimumSize: const Size(0, 40)),
              onPressed: () async {
                final ok = await confirmBox(c, title: 'Buat Tagihan?', message: 'Tagihan sewa bulan ini sebesar ${rp(r.price)} akan dibuat untuk ${t.name}.', icon: Icons.receipt_long_rounded);
                if (!ok) return;
                final err = S.bill(t);
                if (c.mounted) snack(c, err ?? 'Tagihan berhasil dibuat');
              },
              icon: const Icon(Icons.receipt_long_rounded, size: 18, color: Colors.white),
              label: const Text('Buat Tagihan', style: TextStyle(color: Colors.white)),
            ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => tenantForm(c, t),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: const Text('Edit'),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40), foregroundColor: kRed, side: const BorderSide(color: kRed)),
            onPressed: () async {
              final ok = await confirmBox(c,
                  title: 'Hapus Penghuni?',
                  message: 'Akun ${t.name} beserta riwayat tagihannya akan dihapus permanen.',
                  yes: 'Ya, Hapus',
                  icon: Icons.delete_rounded,
                  color: kRed);
              if (ok) S.deleteTenant(t);
            },
            icon: const Icon(Icons.delete_rounded, size: 18),
            label: const Text('Hapus'),
          ),
        ]),
      ]),
    );
  }
}