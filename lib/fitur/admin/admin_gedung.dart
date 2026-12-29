import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';

void buildingForm(BuildContext c, [Building? b]) {
  final n = TextEditingController(text: b?.name), a = TextEditingController(text: b?.address);
  showForm(
    c,
    title: b == null ? 'Tambah Gedung' : 'Edit Gedung',
    subtitle: 'Kost dapat memiliki beberapa gedung',
    icon: Icons.apartment_rounded,
    body: (set) => Column(children: [
      field(n, 'Nama gedung', icon: Icons.apartment_rounded, hint: 'Gedung C'),
      field(a, 'Alamat gedung', icon: Icons.location_on_rounded, lines: 2),
    ]),
    onSubmit: () {
      final err = S.saveBuilding(b, n.text, a.text);
      if (err == null) snack(c, b == null ? 'Gedung ditambahkan' : 'Gedung diperbarui');
      return err;
    },
  );
}

void guardForm(BuildContext c, [AppUser? g]) {
  final n = TextEditingController(text: g?.name), e = TextEditingController(text: g?.email);
  final h = TextEditingController(text: g?.phone), p = TextEditingController();
  String? bid = g?.buildingId ?? S.curB ?? S.buildings.firstOrNull?.id;
  showForm(
    c,
    title: g == null ? 'Tambah Penjaga' : 'Edit Penjaga',
    subtitle: 'Penjaga login ke gedung yang ditugaskan',
    icon: Icons.shield_rounded,
    body: (set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      field(n, 'Nama lengkap', icon: Icons.person_rounded),
      field(e, 'Email', icon: Icons.email_rounded, type: TextInputType.emailAddress),
      field(h, 'No. HP', icon: Icons.phone_rounded, type: TextInputType.phone),
      field(p, g == null ? 'Password (min. 6 karakter)' : 'Password baru (kosongkan jika tidak diganti)', icon: Icons.lock_rounded, obscure: true),
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: DropdownButtonFormField<String?>(
          value: bid,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Gedung tugas', prefixIcon: Icon(Icons.apartment_rounded, size: 20)),
          items: [for (final b in S.buildings) DropdownMenuItem<String?>(value: b.id, child: Text(b.name))],
          onChanged: (v) => set(() => bid = v),
        ),
      ),
    ]),
    onSubmit: () {
      final err = S.saveGuard(g, name: n.text, email: e.text, phone: h.text, pass: p.text, buildingId: bid);
      if (err == null) snack(c, g == null ? 'Penjaga ditambahkan' : 'Data penjaga diperbarui');
      return err;
    },
  );
}

class AdminBuildings extends StatelessWidget {
  AdminBuildings({super.key});

  Widget _mini(IconData i, String v, String l) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            Icon(i, size: 18, color: kBlue),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            Text(l, style: const TextStyle(fontSize: 10, color: Colors.black54)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        titleWithAdd('Kelola Gedung', 'Kelola gedung & penjaganya', 'Gedung', () => buildingForm(context)),
        if (S.buildings.isEmpty) emptyState('Belum ada gedung', Icons.apartment_outlined),
        for (final b in S.buildings)
          Builder(builder: (_) {
            final rooms = S.rooms.where((r) => r.buildingId == b.id).toList();
            final guards = S.guards.where((u) => u.buildingId == b.id).toList();
            return card(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(gradient: kGrad, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.apartment_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(b.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(b.address.isEmpty ? '-' : b.address, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    ]),
                  ),
                  if (S.curB == b.id) const Pill('Dipilih', kGreen),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  _mini(Icons.meeting_room_rounded, '${rooms.length}', 'Kamar'),
                  const SizedBox(width: 8),
                  _mini(Icons.people_rounded, '${rooms.where((r) => !r.free).length}', 'Terisi'),
                  const SizedBox(width: 8),
                  _mini(Icons.shield_rounded, '${guards.length}', 'Penjaga'),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 38)),
                    onPressed: () {
                      S.setBuilding(b.id);
                      snack(context, 'Mengelola data ${b.name}');
                    },
                    icon: const Icon(Icons.manage_search_rounded, size: 18),
                    label: const Text('Kelola Data'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 38)),
                    onPressed: () => buildingForm(context, b),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Edit'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 38), foregroundColor: kRed, side: const BorderSide(color: kRed)),
                    onPressed: () async {
                      final ok = await confirmBox(context, title: 'Hapus Gedung?', message: '${b.name} akan dihapus permanen.', yes: 'Ya, Hapus', icon: Icons.delete_rounded, color: kRed);
                      if (!ok) return;
                      final err = S.deleteBuilding(b);
                      if (err != null && context.mounted) snack(context, err);
                    },
                    icon: const Icon(Icons.delete_rounded, size: 18),
                    label: const Text('Hapus'),
                  ),
                ]),
              ]),
            );
          }),
        sectionTitle('Penjaga', trailing: addButton('Penjaga', () => guardForm(context))),
        if (S.guards.isEmpty) emptyState('Belum ada penjaga', Icons.shield_outlined),
        for (final g in S.guards)
          card(
            child: Row(children: [
              CircleAvatar(backgroundColor: kBlue.withOpacity(.12), child: const Icon(Icons.shield_rounded, color: kBlue)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(g.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text('${S.bName(g.buildingId)} • ${g.email}', style: const TextStyle(fontSize: 11.5, color: Colors.black54)),
                ]),
              ),
              IconButton(icon: const Icon(Icons.edit_rounded, color: kBlue), onPressed: () => guardForm(context, g)),
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: kRed),
                onPressed: () async {
                  final ok = await confirmBox(context, title: 'Hapus Penjaga?', message: 'Akun ${g.name} akan dihapus permanen.', yes: 'Ya, Hapus', icon: Icons.delete_rounded, color: kRed);
                  if (ok) S.deleteGuard(g);
                },
              ),
            ]),
          ),
      ]);
}