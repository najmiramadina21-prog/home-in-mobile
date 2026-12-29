import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';

void facilityForm(BuildContext c, [Facility? f]) {
  final n = TextEditingController(text: f?.name), d = TextEditingController(text: f?.desc);
  var ic = f?.iconIdx ?? 0;
  showForm(
    c,
    title: f == null ? 'Tambah Fasilitas' : 'Edit Fasilitas',
    subtitle: 'Fasilitas dapat dipasang ke banyak kamar',
    icon: Icons.chair_rounded,
    body: (set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      field(n, 'Nama fasilitas', icon: Icons.label_rounded),
      field(d, 'Deskripsi singkat', icon: Icons.notes_rounded, lines: 2),
      formLabel('Pilih ikon'),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (var i = 0; i < facilityIcons.length; i++)
          GestureDetector(
            onTap: () => set(() => ic = i),
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: ic == i ? kBlue : kBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ic == i ? kBlue : Colors.transparent, width: 2),
              ),
              child: Icon(facilityIcons[i], color: ic == i ? Colors.white : kBlue),
            ),
          ),
      ]),
      const SizedBox(height: 8),
    ]),
    onSubmit: () {
      if (n.text.trim().isEmpty) return 'Nama fasilitas wajib diisi';
      S.saveFacility(f, n.text.trim(), ic, d.text.trim());
      snack(c, f == null ? 'Fasilitas ditambahkan' : 'Fasilitas diperbarui');
      return null;
    },
  );
}

class AdminFacilities extends StatelessWidget {
  AdminFacilities({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
          titleWithAdd('Master Fasilitas', 'Kelola daftar fasilitas', 'Tambah', () => facilityForm(context)),
        if (S.facilities.isEmpty) emptyState('Belum ada fasilitas', Icons.chair_outlined),
        for (final f in S.facilities)
          card(
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: kBlue.withOpacity(.1), borderRadius: BorderRadius.circular(14)),
                child: Icon(facilityIcons[f.iconIdx], color: kBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(f.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                  if (f.desc.isNotEmpty) Text(f.desc, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text('Dipakai di ${S.facilityUsage(f)} kamar', style: const TextStyle(fontSize: 11, color: kBlue, fontWeight: FontWeight.w600)),
                ]),
              ),
              IconButton(icon: const Icon(Icons.edit_rounded, color: kBlue), onPressed: () => facilityForm(context, f)),
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: kRed),
                onPressed: () async {
                  final ok = await confirmBox(context,
                      title: 'Hapus Fasilitas?',
                      message: '"${f.name}" akan dihapus dari ${S.facilityUsage(f)} kamar yang memakainya.',
                      yes: 'Ya, Hapus',
                      icon: Icons.delete_rounded,
                      color: kRed);
                  if (ok) S.deleteFacility(f);
                },
              ),
            ]),
          ),
      ]);
}