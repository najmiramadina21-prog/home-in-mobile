import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';
import 'admin_fasilitas.dart';
import 'admin_gedung.dart';

void roomForm(BuildContext c, [Room? r]) {
  final n = TextEditingController(text: r?.name), f = TextEditingController(text: r?.floor ?? 'Lantai 1');
  final p = TextEditingController(text: r?.price.toString() ?? '');
  final sel = <String>{...?r?.fac};
  String? bid = r?.buildingId ?? S.curB ?? S.buildings.firstOrNull?.id;
  showForm(
    c,
    title: r == null ? 'Tambah Kamar' : 'Edit Kamar',
    subtitle: 'Isi data unit dan pilih fasilitasnya',
    icon: Icons.meeting_room_rounded,
    body: (set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          value: bid,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Gedung', prefixIcon: Icon(Icons.apartment_rounded, size: 20)),
          items: [for (final b in S.buildings) DropdownMenuItem(value: b.id, child: Text(b.name))],
          onChanged: (v) => set(() => bid = v),
        ),
      ),
      field(n, 'Nama kamar', icon: Icons.bed_rounded, hint: 'Deluxe Room A-101'),
      field(f, 'Lantai', icon: Icons.layers_rounded),
      field(p, 'Harga sewa / bulan (Rp)', icon: Icons.payments_rounded, type: TextInputType.number),
      formLabel('Fasilitas kamar'),
      if (S.facilities.isEmpty) const Text('Belum ada fasilitas. Tambahkan di tab Fasilitas.', style: TextStyle(color: Colors.black54, fontSize: 12)),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final x in S.facilities)
          FilterChip(
            avatar: Icon(facilityIcons[x.iconIdx], size: 16, color: sel.contains(x.id) ? Colors.white : kBlue),
            label: Text(x.name),
            selected: sel.contains(x.id),
            showCheckmark: false,
            selectedColor: kBlue,
            labelStyle: TextStyle(color: sel.contains(x.id) ? Colors.white : Colors.black87, fontSize: 12),
            onSelected: (v) => set(() => v ? sel.add(x.id) : sel.remove(x.id)),
          ),
      ]),
      const SizedBox(height: 8),
    ]),
    onSubmit: () {
      if (bid == null) return 'Tambahkan gedung terlebih dahulu di tab Gedung';
      if (n.text.trim().isEmpty) return 'Nama kamar wajib diisi';
      final price = int.tryParse(p.text.trim());
      if (price == null || price <= 0) return 'Harga harus berupa angka lebih dari 0';
      S.saveRoom(r, n.text.trim(), f.text.trim(), price, sel.toList(), bid);
      snack(c, r == null ? 'Kamar ditambahkan' : 'Kamar diperbarui');
      return null;
    },
  );
}

class AdminRooms extends StatelessWidget {
  AdminRooms({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 3,
        child: Column(children: [
          Container(
            color: Colors.white,
            child: TabBar(tabs: [
              Tab(text: 'Kamar (${S.roomsB.length})'),
              Tab(text: 'Fasilitas (${S.facilities.length})'),
              Tab(text: 'Gedung (${S.buildings.length})'),
            ]),
          ),
          Expanded(child: TabBarView(children: [_RoomList(), AdminFacilities(), AdminBuildings()])),
        ]),
      );
}

class _RoomList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final rooms = S.roomsB;
    return ListView(padding: const EdgeInsets.all(16), children: [
      titleWithAdd('Unit & Status Kamar', '${rooms.where((r) => r.free).length} kosong dari ${rooms.length} unit', 'Tambah', () => roomForm(context)),
      if (rooms.isEmpty) emptyState('Belum ada kamar di gedung ini', Icons.meeting_room_outlined),
      for (final r in rooms)
        card(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(gradient: kGrad, borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.bed_rounded, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text('${S.bName(r.buildingId)} • ${r.floor}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  Text('${rp(r.price)}/bln', style: const TextStyle(color: kBlue, fontWeight: FontWeight.w700, fontSize: 13)),
                ]),
              ),
              const SizedBox(width: 8),
              Pill(r.free ? 'Kosong' : 'Terisi', r.free ? kGreen : kOrange),
            ]),
            if (!r.free)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(children: [
                  const Icon(Icons.person_outline, size: 14, color: Colors.black54),
                  const SizedBox(width: 4),
                  Text(S.user(r.tenantId)?.name ?? '-', style: const TextStyle(fontSize: 12)),
                ]),
              ),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final id in r.fac)
                if (S.fac(id) != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(10)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(facilityIcons[S.fac(id)!.iconIdx], size: 13, color: kBlue),
                      const SizedBox(width: 4),
                      Text(S.fac(id)!.name, style: const TextStyle(fontSize: 11)),
                    ]),
                  ),
            ]),
            const Divider(height: 22),
            Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: () => roomForm(context, r), icon: const Icon(Icons.edit_rounded, size: 18), label: const Text('Edit'))),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: kRed, side: const BorderSide(color: kRed)),
                  icon: const Icon(Icons.delete_rounded, size: 18),
                  label: const Text('Hapus'),
                  onPressed: () async {
                    if (!r.free) return snack(context, 'Kamar masih ditempati, tidak bisa dihapus');
                    final ok = await confirmBox(context, title: 'Hapus Kamar?', message: '${r.name} akan dihapus permanen.', yes: 'Ya, Hapus', icon: Icons.delete_rounded, color: kRed);
                    if (ok) S.deleteRoom(r);
                  },
                ),
              ),
            ]),
          ]),
        ),
    ]);
  }
}