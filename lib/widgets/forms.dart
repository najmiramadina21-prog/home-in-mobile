import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/store.dart';
import '../core/theme.dart';
import 'common.dart';

Widget field(TextEditingController c, String label,
        {IconData? icon, TextInputType? type, int lines = 1, bool obscure = false, String? hint}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: type,
        maxLines: lines,
        obscureText: obscure,
        decoration: InputDecoration(labelText: label, hintText: hint, prefixIcon: icon == null ? null : Icon(icon, size: 20)),
      ),
    );

Widget formLabel(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 2),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
    );

Widget chipRow(List<String> opts, String sel, void Function(String) on) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in opts)
          ChoiceChip(
            label: Text(o),
            selected: o == sel,
            showCheckmark: false,
            selectedColor: kBlue,
            labelStyle: TextStyle(color: o == sel ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
            onSelected: (_) => on(o),
          ),
      ],
    );

// ================= Pemilih tanggal & jam =================
Widget pickRow(IconData i, String label, String value, VoidCallback onTap, {bool filled = true}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: const Color(0xFFF4F7FC),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(children: [
              Icon(i, size: 20, color: kBlue),
              const SizedBox(width: 10),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
              const SizedBox(width: 8),
              Text(value, style: TextStyle(fontWeight: FontWeight.w800, color: filled ? Colors.black87 : Colors.black38)),
              const Icon(Icons.chevron_right_rounded, color: Colors.black38),
            ]),
          ),
        ),
      ),
    );

/// Kalender pemilih tanggal.
Widget dateRow(BuildContext c, String label, DateTime? v, void Function(DateTime) on, {DateTime? first, DateTime? last}) =>
    pickRow(Icons.event_rounded, label, v == null ? 'Pilih tanggal' : dayLabel(v), () async {
      final now = DateTime.now();
      final f = first ?? DateTime(now.year - 2);
      var init = v ?? now;
      if (init.isBefore(f)) init = f;
      final d = await showDatePicker(
        context: c,
        initialDate: init,
        firstDate: f,
        lastDate: last ?? DateTime(now.year + 5),
        helpText: label.toUpperCase(),
      );
      if (d != null) on(d);
    }, filled: v != null);

/// Jam bulat (dial) pemilih jam.
Widget timeRow(BuildContext c, String label, TimeOfDay? v, void Function(TimeOfDay) on) =>
    pickRow(Icons.schedule_rounded, label, v == null ? 'Pilih jam' : todLabel(v), () async {
      final t = await showTimePicker(
        context: c,
        initialTime: v ?? TimeOfDay.now(),
        initialEntryMode: TimePickerEntryMode.dial,
        helpText: label.toUpperCase(),
        builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true), child: w!),
      );
      if (t != null) on(t);
    }, filled: v != null);

// ================= Foto =================
Future<Uint8List?> pickPhoto(BuildContext c) async {
  final src = await showDialog<ImageSource>(
    context: c,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Tambah Foto', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Row(children: [
            for (final o in const [(ImageSource.camera, Icons.photo_camera_rounded, 'Kamera'), (ImageSource.gallery, Icons.photo_library_rounded, 'Galeri')])
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.pop(ctx, o.$1),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(18)),
                    child: Column(children: [
                      Icon(o.$2, size: 34, color: kBlue),
                      const SizedBox(height: 8),
                      Text(o.$3, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
          ]),
        ]),
      ),
    ),
  );
  if (src == null) return null;
  try {
    final x = await ImagePicker().pickImage(source: src, imageQuality: 70, maxWidth: 1280);
    return x == null ? null : await x.readAsBytes();
  } catch (_) {
    if (c.mounted) snack(c, 'Tidak dapat mengakses kamera / galeri');
    return null;
  }
}

Widget photoField(BuildContext c, Uint8List? v, void Function(Uint8List?) on) {
  if (v == null) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () async {
            final p = await pickPhoto(c);
            if (p != null) on(p);
          },
          icon: const Icon(Icons.add_a_photo_rounded, size: 18),
          label: const Text('Tambah Foto'),
        ),
      ),
    );
  }
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Stack(children: [
      ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.memory(v, height: 150, width: double.infinity, fit: BoxFit.cover)),
      Positioned(
        top: 6,
        right: 6,
        child: CircleAvatar(
          radius: 15,
          backgroundColor: Colors.black54,
          child: IconButton(padding: EdgeInsets.zero, icon: const Icon(Icons.close, size: 16, color: Colors.white), onPressed: () => on(null)),
        ),
      ),
    ]),
  );
}

// ================= Dialog form di tengah layar =================
Future<void> showForm(
  BuildContext c, {
  required String title,
  String? subtitle,
  required IconData icon,
  Color color = kBlue,
  required Widget Function(StateSetter set) body,
  String submit = 'Simpan',
  required String? Function() onSubmit,
}) {
  String? err;
  return showDialog(
    context: c,
    builder: (_) => StatefulBuilder(
      builder: (ctx, set) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 460, maxHeight: MediaQuery.of(ctx).size.height * .86),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              decoration: BoxDecoration(gradient: LinearGradient(colors: [color, color.withOpacity(.72)])),
              child: Row(children: [
                CircleAvatar(backgroundColor: Colors.white24, child: Icon(icon, color: Colors.white)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    if (subtitle != null) Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ]),
                ),
              ]),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  body(set),
                  if (err != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(12)),
                      child: Row(children: [
                        const Icon(Icons.error_outline, color: kRed, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(err!, style: const TextStyle(color: kRed, fontSize: 12))),
                      ]),
                    ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal'))),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: color),
                    onPressed: () {
                      final e = onSubmit();
                      if (e == null) {
                        Navigator.pop(ctx);
                      } else {
                        set(() => err = e);
                      }
                    },
                    child: Text(submit),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    ),
  );
}

// ================= Grid pilihan jenis laporan (dipakai penghuni & penjaga) =================
Widget reportGrid(BuildContext c, List<String> keys) => GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.25,
      children: [
        for (final k in keys)
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            elevation: 1.5,
            shadowColor: const Color(0x330057B8),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => reportForm(c, keys, initial: k),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: typeMeta[k]!.$2.withOpacity(.12), borderRadius: BorderRadius.circular(14)),
                      child: Icon(typeMeta[k]!.$1, color: typeMeta[k]!.$2),
                    ),
                    const Spacer(),
                    const Icon(Icons.add_circle_outline_rounded, color: Colors.black26),
                  ]),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(reportTypes[k]!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    Text(typeDesc[k] ?? '', style: const TextStyle(fontSize: 10.5, color: Colors.black54), maxLines: 2),
                  ]),
                ]),
              ),
            ),
          ),
      ],
    );

// ================= Form Pengumuman (admin) =================
// ================= Form Pengumuman (admin): buat & edit =================
void announceForm(BuildContext c, {Ann? edit}) {
  final t = TextEditingController(text: edit?.title ?? '');
  final b = TextEditingController(text: edit?.body ?? '');
  var aud = edit?.audience ?? 'semua';
  showForm(
    c,
    title: edit == null ? 'Buat Pengumuman' : 'Edit Pengumuman',
    subtitle: 'Tampil di aplikasi penghuni & penjaga',
    icon: edit == null ? Icons.campaign_rounded : Icons.edit_rounded,
    submit: edit == null ? 'Terbitkan' : 'Simpan Perubahan',
    body: (set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      field(t, 'Judul pengumuman', icon: Icons.title_rounded),
      field(b, 'Isi pengumuman', icon: Icons.notes_rounded, lines: 4),
      formLabel('Tujuan pengumuman'),
      chipRow(const ['Semua', 'Penghuni', 'Penjaga'], aud[0].toUpperCase() + aud.substring(1), (v) => set(() => aud = v.toLowerCase())),
      const SizedBox(height: 8),
    ]),
    onSubmit: () {
      if (t.text.trim().isEmpty || b.text.trim().isEmpty) return 'Judul dan isi pengumuman wajib diisi';
      if (edit == null) {
        S.announce(t.text.trim(), b.text.trim(), audience: aud);
        snack(c, 'Pengumuman diterbitkan');
      } else {
        S.updateAnn(edit, t.text.trim(), b.text.trim(), aud);
        snack(c, 'Pengumuman diperbarui');
      }
      return null;
    },
  );
}

// ================= Form Pengingat tagihan (admin -> penghuni) =================
void remindForm(BuildContext c, AppUser t) {
  final room = S.room(t.roomId);
  final m = TextEditingController(
      text: 'Halo ${t.name}, tagihan sewa ${room?.name ?? ''} belum dibayar. Mohon segera melakukan pembayaran. Terima kasih.');
  showForm(
    c,
    title: 'Kirim Pengingat',
    subtitle: 'Untuk ${t.name}',
    icon: Icons.notifications_active_rounded,
    color: kOrange,
    submit: 'Kirim Pengingat',
    body: (set) => field(m, 'Isi pengingat', icon: Icons.notes_rounded, lines: 5),
    onSubmit: () {
      if (m.text.trim().isEmpty) return 'Isi pengingat wajib diisi';
      S.announce('Pengingat Pembayaran', m.text.trim(), kind: 'pengingat', audience: 'penghuni', to: t.id);
      snack(c, 'Pengingat terkirim ke ${t.name}');
      return null;
    },
  );
}

// ================= Form Tanggapan laporan (admin) =================
void replyForm(BuildContext c, Report r) {
  final m = TextEditingController();
  showForm(
    c,
    title: 'Tanggapi Laporan',
    subtitle: reportTypes[r.type],
    icon: Icons.reply_rounded,
    color: kGreen,
    submit: 'Kirim Tanggapan',
    body: (set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(r.title, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text('Dari ${r.by}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
          if (r.body.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(r.body, style: const TextStyle(fontSize: 12))),
        ]),
      ),
      field(m, 'Tulis tanggapan Anda', icon: Icons.edit_rounded, lines: 4),
    ]),
    onSubmit: () {
      if (m.text.trim().isEmpty) return 'Tanggapan tidak boleh kosong';
      S.reply(r, m.text.trim());
      snack(c, 'Tanggapan terkirim');
      return null;
    },
  );
}

// ================= Form Laporan (penghuni & penjaga) =================
// ================= Form Laporan (tambah & edit, penghuni & penjaga) =================
void reportForm(BuildContext c, List<String> keys, {String? initial, Report? edit}) {
  var type = edit?.type ?? initial ?? keys.first;
  var urg = edit?.fields['Urgensi'] ?? 'Sedang';
  Uint8List? photo = edit?.photo;
  final legacy = edit != null && edit.fields.isEmpty && edit.detail.isEmpty;
  final t = TextEditingController(text: edit?.title ?? '');
  final b = TextEditingController(text: edit == null ? '' : (legacy ? edit.body : edit.detail));
  final txt = <String, TextEditingController>{};
  final dates = <String, DateTime>{};
  final times = <String, TimeOfDay>{};
  final chips = <String, String>{};

  if (edit != null) {
    for (final s in typeFields.values.expand((e) => e)) {
      final v = edit.fields[s.label];
      if (v == null) continue;
      if (s.kind == 'date') {
        final d = DateTime.tryParse(v);
        if (d != null) dates[s.label] = d;
      } else if (s.kind == 'time') {
        final p = v.split(':');
        if (p.length == 2) times[s.label] = TimeOfDay(hour: int.tryParse(p[0]) ?? 0, minute: int.tryParse(p[1]) ?? 0);
      } else if (s.kind == 'chips') {
        chips[s.label] = v;
      } else {
        txt[s.label] = TextEditingController(text: v);
      }
    }
  }

  Widget spec(FSpec s, StateSetter set) {
    switch (s.kind) {
      case 'date':
        return dateRow(c, s.label, dates[s.label], (v) => set(() => dates[s.label] = v),
            first: s.label == 'Tanggal pulang' ? dates['Tanggal pergi'] : null);
      case 'time':
        return timeRow(c, s.label, times[s.label], (v) => set(() => times[s.label] = v));
      case 'chips':
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          formLabel(s.label),
          chipRow(s.opts, chips[s.label] ?? s.opts.first, (v) => set(() => chips[s.label] = v)),
          const SizedBox(height: 14),
        ]);
      default:
        return field(txt.putIfAbsent(s.label, () => TextEditingController()), s.label, icon: Icons.chevron_right_rounded);
    }
  }

  showForm(
    c,
    title: edit == null ? 'Buat Laporan' : 'Edit Laporan',
    subtitle: edit == null ? 'Laporan diteruskan ke pengelola kost' : 'Ubah data laporan Anda',
    icon: edit == null ? Icons.edit_note_rounded : Icons.edit_rounded,
    submit: edit == null ? 'Kirim Laporan' : 'Simpan Perubahan',
    body: (set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      formLabel('Jenis laporan'),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final k in keys)
          ChoiceChip(
            avatar: Icon(typeMeta[k]!.$1, size: 18, color: type == k ? Colors.white : typeMeta[k]!.$2),
            label: Text(reportTypes[k]!),
            selected: type == k,
            showCheckmark: false,
            selectedColor: typeMeta[k]!.$2,
            labelStyle: TextStyle(color: type == k ? Colors.white : Colors.black87, fontSize: 12, fontWeight: FontWeight.w600),
            onSelected: (_) => set(() => type = k),
          ),
      ]),
      const SizedBox(height: 16),
      field(t, 'Judul laporan', icon: Icons.title_rounded),
      for (final s in typeFields[type] ?? const <FSpec>[]) spec(s, set),
      if (type == 'rusak') ...[
        formLabel('Tingkat urgensi'),
        chipRow(const ['Rendah', 'Sedang', 'Tinggi'], urg, (v) => set(() => urg = v)),
        const SizedBox(height: 14),
      ],
      field(b, 'Keterangan detail', icon: Icons.notes_rounded, lines: 3),
      photoField(c, photo, (v) => set(() => photo = v)),
    ]),
    onSubmit: () {
      if (t.text.trim().isEmpty) return 'Judul laporan wajib diisi';
      final lines = <String>[];
      final fields = <String, String>{};
      for (final s in typeFields[type] ?? const <FSpec>[]) {
        switch (s.kind) {
          case 'date':
            final d = dates[s.label];
            if (d == null) return 'Pilih ${s.label.toLowerCase()}';
            lines.add('${s.label}: ${dayLabel(d)}');
            fields[s.label] = d.toIso8601String().substring(0, 10);
            break;
          case 'time':
            final tm = times[s.label];
            if (tm == null) return 'Pilih ${s.label.toLowerCase()}';
            lines.add('${s.label}: ${todLabel(tm)}');
            fields[s.label] = todLabel(tm);
            break;
          case 'chips':
            final v = chips[s.label] ?? s.opts.first;
            lines.add('${s.label}: $v');
            fields[s.label] = v;
            break;
          default:
            final v = (txt[s.label]?.text ?? '').trim();
            if (v.isNotEmpty) {
              lines.add('${s.label}: $v');
              fields[s.label] = v;
            }
        }
      }
      if (type == 'lama_pergi') {
        final go = dates['Tanggal pergi'], back = dates['Tanggal pulang'];
        if (go != null && back != null && back.isBefore(go)) return 'Tanggal pulang tidak boleh sebelum tanggal pergi';
      }
      if (type == 'rusak') {
        lines.add('Urgensi: $urg');
        fields['Urgensi'] = urg;
      }
      final detail = b.text.trim();
      if (detail.isNotEmpty) lines.add(detail);
      if (edit == null) {
        S.addReport(type, t.text.trim(), lines.join('\n'), photo: photo, detail: detail, fields: fields);
        snack(c, 'Laporan berhasil dikirim');
      } else {
        S.updateReport(edit,
            type: type, title: t.text.trim(), body: lines.join('\n'), detail: detail, fields: fields, photo: photo);
        snack(c, 'Laporan diperbarui');
      }
      return null;
    },
  );
}

// ================= Form Edit Laporan (penjaga & penghuni) =================
// void editReportForm(BuildContext c, Report r) {
//   final t = TextEditingController(text: r.title), b = TextEditingController(text: r.body);
//   Uint8List? photo = r.photo;
//   showForm(
//     c,
//     title: 'Edit Laporan',
//     subtitle: reportTypes[r.type],
//     icon: Icons.edit_rounded,
//     submit: 'Simpan Perubahan',
//     body: (set) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//       field(t, 'Judul laporan', icon: Icons.title_rounded),
//       field(b, 'Isi / keterangan laporan', icon: Icons.notes_rounded, lines: 7),
//       photoField(c, photo, (v) => set(() => photo = v)),
//     ]),
//     onSubmit: () {
//       if (t.text.trim().isEmpty) {
//         return 'Judul laporan wajib diisi';
//       }
//       S.updateReport(
//         r,
//         type: r.type,
//         title: t.text.trim(),
//         body: b.text.trim(),
//         detail: b.text.trim(),
//         fields: r.fields,
//         photo: photo,
//       );
//       snack(c, 'Laporan diperbarui');
//       return null;
//     },
//   );
// }