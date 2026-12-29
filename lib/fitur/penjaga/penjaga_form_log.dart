import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';

/// Form catat aktivitas gerbang. Jika [edit] diisi, form yang SAMA dipakai untuk mengedit.
/// Saat edit, tanggal & jam otomatis mengikuti waktu saat disimpan (tanpa input).
void logForm(BuildContext c, String jenis, {Report? edit}) {
  final e = edit;
  final tenants = S.tenantsB.where((t) => t.roomId != null).toList();
  var j = (e != null && e.tag.isNotEmpty) ? e.tag : jenis;

  var quick = e?.fields['quick'] ?? '';
  var guestName = e?.fields['guest'] ?? '';
  var guests = int.tryParse(e?.fields['guests'] ?? '') ?? 1;
  var noteText = e?.fields['note'] ?? '';

  // Catatan lama (tanpa isian terstruktur) dibaca dari teksnya
  if (e != null && e.fields.isEmpty) {
    final extra = <String>[];
    for (final line in e.body.split('\n')) {
      final l = line.trim();
      if (l.isEmpty || l.startsWith('⚠')) continue;
      if (l.startsWith('Keterangan cepat:')) {
        quick = l.substring(17).trim();
      } else if (l.startsWith('Tamu:')) {
        final m = RegExp(r'^Tamu:\s*(.+?)\s*\((\d+) orang\)').firstMatch(l);
        if (m != null) {
          guestName = m.group(1)!;
          guests = int.parse(m.group(2)!);
        } else {
          guestName = l.substring(5).trim();
        }
      } else {
        extra.add(l);
      }
    }
    noteText = extra.join('\n');
  }

  AppUser? sel;
  if (e != null) {
    final id = e.fields['tenantId'];
    sel = tenants.where((t) => t.id == id).firstOrNull ?? tenants.where((t) => e.title.contains(t.name)).firstOrNull;
  }

  var day = DateTime.now();
  var time = TimeOfDay.now();
  Uint8List? photo = e?.photo;
  final guest = TextEditingController(text: guestName);
  final note = TextEditingController(text: noteText);

  showForm(
    c,
    title: e == null ? 'Catat Aktivitas Gerbang' : 'Edit Catatan Gerbang',
    subtitle: 'Pastikan data sesuai kondisi di lapangan',
    icon: e == null ? Icons.edit_note_rounded : Icons.edit_rounded,
    submit: e == null ? 'Simpan Log' : 'Simpan Perubahan',
    body: (set) {
      final ref = e == null ? time : TimeOfDay.now();
      final isLate = j != 'Tamu' && (ref.hour >= 23 || ref.hour < 5);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        formLabel('Jenis aktivitas'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final x in const [('Masuk', Icons.login_rounded), ('Keluar', Icons.logout_rounded), ('Tamu', Icons.groups_rounded)])
            ChoiceChip(
              avatar: Icon(x.$2, size: 18, color: j == x.$1 ? Colors.white : kBlue),
              label: Text(x.$1),
              selected: j == x.$1,
              showCheckmark: false,
              selectedColor: kBlue,
              labelStyle: TextStyle(color: j == x.$1 ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
              onSelected: (_) => set(() => j = x.$1),
            ),
        ]),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DropdownButtonFormField<AppUser>(
            value: sel,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: j == 'Tamu' ? 'Penghuni yang dikunjungi' : 'Penghuni',
              prefixIcon: const Icon(Icons.person_outline, size: 20),
            ),
            items: [
              for (final t in tenants)
                DropdownMenuItem(value: t, child: Text('${t.name} • ${S.room(t.roomId)?.name.split(' ').last ?? ''}', overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) => set(() => sel = v),
          ),
        ),
        if (j == 'Tamu') ...[
          field(guest, 'Nama tamu', icon: Icons.badge_outlined),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: const Color(0xFFF4F7FC), borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.groups_rounded, size: 20, color: kBlue),
              const SizedBox(width: 10),
              const Text('Jumlah tamu'),
              const Spacer(),
              IconButton(onPressed: () => set(() => guests = guests > 1 ? guests - 1 : 1), icon: const Icon(Icons.remove_circle_outline)),
              Text('$guests', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              IconButton(onPressed: () => set(() => guests++), icon: const Icon(Icons.add_circle, color: kBlue)),
            ]),
          ),
        ],
        // Tampilan baris tanggal & jam SAMA seperti form tambah.
        // Saat edit nilainya otomatis (waktu sekarang), tidak perlu input.
        if (e == null) ...[
          dateRow(c, 'Tanggal kejadian', day, (v) => set(() => day = v), last: DateTime.now()),
          timeRow(c, 'Waktu kejadian', time, (v) => set(() => time = v)),
        ] else ...[
          pickRow(Icons.event_rounded, 'Tanggal kejadian (otomatis)', dayLabel(DateTime.now()),
              () => snack(c, 'Tanggal & jam otomatis mengikuti waktu saat disimpan')),
          pickRow(Icons.schedule_rounded, 'Waktu kejadian (otomatis)', todLabel(TimeOfDay.now()),
              () => snack(c, 'Tanggal & jam otomatis mengikuti waktu saat disimpan')),
        ],
        if (isLate)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(14)),
            child: const Row(children: [
              Icon(Icons.warning_rounded, color: kRed),
              SizedBox(width: 10),
              Expanded(child: Text('Melewati jam malam (23:00 WIB). Log akan ditandai & dilaporkan ke pemilik.', style: TextStyle(color: kRed, fontSize: 12))),
            ]),
          ),
        formLabel('Catatan singkat (1 ketuk)'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final q in const ['Beli Makan', 'Kerja Shift', 'Pulang Kampung', 'Ojol / Kurir', 'Apotek'])
            ChoiceChip(
              label: Text(q, style: TextStyle(fontSize: 12, color: quick == q ? Colors.white : Colors.black87)),
              selected: quick == q,
              showCheckmark: false,
              selectedColor: kBlue,
              onSelected: (v) => set(() => quick = v ? q : ''),
            ),
        ]),
        const SizedBox(height: 14),
        field(note, 'Keterangan tambahan', icon: Icons.notes_rounded, lines: 2),
        photoField(c, photo, (v) => set(() => photo = v)),
      ]);
    },
    onSubmit: () {
      final s = sel;
      if (s == null) return 'Pilih penghuni terlebih dahulu';
      if (j == 'Tamu' && guest.text.trim().isEmpty) return 'Nama tamu wajib diisi';
      // Edit: tanggal & jam = saat disimpan. Tambah: sesuai pilihan penjaga.
      final at = e == null ? DateTime(day.year, day.month, day.day, time.hour, time.minute) : DateTime.now();
      final isLate = j != 'Tamu' && (at.hour >= 23 || at.hour < 5);
      final parts = [
        if (isLate) '⚠ Melewati jam malam (23:00).',
        if (j == 'Tamu') 'Tamu: ${guest.text.trim()} ($guests orang)',
        if (quick.isNotEmpty) 'Keterangan cepat: $quick',
        if (note.text.trim().isNotEmpty) note.text.trim(),
      ];
      final fields = <String, String>{
        'tenantId': s.id,
        'guest': j == 'Tamu' ? guest.text.trim() : '',
        'guests': '$guests',
        'quick': quick,
        'note': note.text.trim(),
      };
      final title = '$j • ${s.name}';
      if (e == null) {
        S.addReport('log', title, parts.join('\n'), late: isLate, tag: j, photo: photo, at: at, fields: fields);
        snack(c, 'Log $j berhasil dicatat');
      } else {
        S.updateReport(e,
            type: 'log', title: title, body: parts.join('\n'), fields: fields, photo: photo, late: isLate, tag: j, at: at);
        snack(c, 'Catatan diperbarui');
      }
      return null;
    },
  );
}