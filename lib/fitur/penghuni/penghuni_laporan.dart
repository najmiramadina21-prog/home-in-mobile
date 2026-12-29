import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/forms.dart';
import '../../widgets/report_tile.dart';

class TenantReports extends StatefulWidget {
  TenantReports({super.key});
  @override
  State<TenantReports> createState() => _TenantReportsState();
}

class _TenantReportsState extends State<TenantReports> {
  static const keys = ['rusak', 'keluhan', 'saran', 'izin_malam', 'tamu', 'lama_pergi'];
  String f = 'Semua';

  Widget _stat(String l, int n, Color c) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: c.withOpacity(.1), borderRadius: BorderRadius.circular(16)),
          child: Column(children: [
            Text('$n', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: c)),
            Text(l, style: const TextStyle(fontSize: 11)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final mine = S.reports.where(S.isMine).toList();
    final shown = mine.where((r) => f == 'Semua' || r.status == f).toList();
    int cnt(String s) => mine.where((r) => r.status == s).length;
    return ListView(padding: const EdgeInsets.all(16), children: [
      pageTitle('Laporan & Keluhan', 'Pilih jenis laporan yang ingin Anda buat'),
      reportGrid(context, keys),
      sectionTitle('Riwayat Laporan Saya'),
      Row(children: [
        _stat('Baru', cnt('Baru'), Colors.orange.shade800),
        _stat('Diproses', cnt('Diproses'), kBlue),
        _stat('Selesai', cnt('Selesai'), kGreen),
      ]),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final x in const ['Semua', 'Baru', 'Diproses', 'Selesai'])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(x),
                selected: f == x,
                showCheckmark: false,
                selectedColor: kBlue,
                labelStyle: TextStyle(color: f == x ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
                onSelected: (_) => setState(() => f = x),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 12),
      if (shown.isEmpty) emptyState('Belum ada laporan', Icons.description_outlined),
      for (final r in shown) ReportTile(r),
    ]);
  }
}