import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';
import '../../widgets/report_tile.dart';

class GuardReports extends StatelessWidget {
  GuardReports({super.key});
  static const keys = ['rusak', 'izin_malam', 'pelanggaran', 'lama_pergi'];

  @override
  Widget build(BuildContext context) {
    final mine = S.reportsB.where((r) => r.byRole == 'penjaga' && r.type != 'log').toList();
    final broken = S.reportsB.where((r) => r.type == 'rusak' && r.byRole == 'penghuni').toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      pageTitle('Laporan & Keluhan', 'Pilih jenis laporan yang ingin Anda buat'),
      reportGrid(context, keys),
      sectionTitle('Fasilitas Rusak dari Penghuni'),
      if (broken.isEmpty) emptyState('Belum ada laporan dari penghuni', Icons.build_circle_outlined),
      for (final r in broken) ReportTile(r, canProcess: true),
      sectionTitle('Laporan Saya'),
      if (mine.isEmpty) emptyState('Belum ada laporan', Icons.description_outlined),
      for (final r in mine) ReportTile(r),
    ]);
  }
}