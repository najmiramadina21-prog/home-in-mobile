import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';

class TenantProfile extends StatelessWidget {
  TenantProfile({super.key});

  Widget _row(IconData i, String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(i, size: 18, color: kBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l, style: const TextStyle(fontSize: 11, color: Colors.black54)),
              Text(v.isEmpty ? '-' : v, style: const TextStyle(fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
      );

  Widget _stat(String v, String l) => Expanded(
        child: Column(children: [
          Text(v, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
          Text(l, style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
      );

  void _edit(BuildContext c) {
    final me = S.me!;
    final n = TextEditingController(text: me.name), h = TextEditingController(text: me.phone);
    final j = TextEditingController(text: me.job), a = TextEditingController(text: me.address), e = TextEditingController(text: me.emergency);
    showForm(
      c,
      title: 'Edit Profil',
      subtitle: 'Perbarui data diri Anda',
      icon: Icons.manage_accounts_rounded,
      body: (set) => Column(children: [
        field(n, 'Nama lengkap', icon: Icons.person_rounded),
        field(h, 'No. HP', icon: Icons.phone_rounded, type: TextInputType.phone),
        field(j, 'Pekerjaan / kampus', icon: Icons.work_rounded),
        field(a, 'Alamat asal', icon: Icons.home_rounded, lines: 2),
        field(e, 'Kontak darurat', icon: Icons.emergency_rounded, hint: 'Nama • No. HP'),
      ]),
      onSubmit: () {
        if (n.text.trim().isEmpty) return 'Nama tidak boleh kosong';
        S.updateProfile(n.text.trim(), h.text.trim(), j.text.trim(), a.text.trim(), e.text.trim());
        snack(c, 'Profil diperbarui');
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = S.me!;
    final room = S.room(me.roomId);
    final months = me.since == null ? 0 : (DateTime.now().difference(me.since!).inDays / 30).floor();
    final paid = S.paysOf(me.id).where((p) => p.status == 'Lunas').length;
    final reports = S.reports.where(S.isMine).length;
    final admin = S.users.firstWhere((u) => u.role == 'admin');
    return ListView(padding: const EdgeInsets.all(16), children: [
      GradientHeader(
        child: Column(children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: Colors.white,
            child: Text(me.name[0], style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: kBlue)),
          ),
          const SizedBox(height: 10),
          Text(me.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('ID Penghuni: TNN-${me.id.toUpperCase().padLeft(6, '0')}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 8),
          Pill(room == null ? 'Belum ada kamar' : 'Penghuni Terverifikasi', Colors.white),
          const SizedBox(height: 16),
          Row(children: [_stat('$months', 'Bulan Tinggal'), _stat('$paid', 'Tagihan Lunas'), _stat('$reports', 'Laporan')]),
        ]),
      ),
      sectionTitle('Data Pribadi'),
      card(
        child: Column(children: [
          _row(Icons.email_rounded, 'Email', me.email),
          _row(Icons.phone_rounded, 'No. HP', me.phone),
          _row(Icons.work_rounded, 'Pekerjaan / kampus', me.job),
          _row(Icons.home_rounded, 'Alamat asal', me.address),
          _row(Icons.emergency_rounded, 'Kontak darurat', me.emergency),
        ]),
      ),
      sectionTitle('Data Kamar'),
      card(
        child: Column(children: [
          _row(Icons.apartment_rounded, 'Gedung', room == null ? '' : S.bName(room.buildingId)),
          _row(Icons.bed_rounded, 'Kamar', room?.name ?? ''),
          _row(Icons.layers_rounded, 'Lantai', room?.floor ?? ''),
          _row(Icons.payments_rounded, 'Tarif sewa', room == null ? '' : '${rp(room.price)} / bulan'),
          _row(Icons.event_rounded, 'Mulai tinggal', me.since == null ? '' : dayLabel(me.since!)),
          _row(Icons.event_available_rounded, 'Masa sewa berakhir', room?.end == null ? '' : dayLabel(room!.end!)),
          _row(Icons.chair_rounded, 'Fasilitas', room == null ? '' : room.fac.map((id) => S.fac(id)?.name ?? '').where((x) => x.isNotEmpty).join(', ')),
        ]),
      ),
      sectionTitle('Pengelola Kost'),
      card(
        child: Row(children: [
          const CircleAvatar(backgroundColor: Color(0x1F0057B8), child: Icon(Icons.support_agent_rounded, color: kBlue)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(admin.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(admin.phone, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
          const Pill('Responsif', kGreen),
        ]),
      ),
      const SizedBox(height: 4),
      FilledButton.icon(onPressed: () => _edit(context), icon: const Icon(Icons.edit_rounded, size: 18), label: const Text('Edit Profil')),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(foregroundColor: kRed, side: const BorderSide(color: kRed)),
        onPressed: () => askLogout(context),
        icon: const Icon(Icons.logout_rounded, size: 18),
        label: const Text('Keluar Akun'),
      ),
      const SizedBox(height: 16),
    ]);
  }
}