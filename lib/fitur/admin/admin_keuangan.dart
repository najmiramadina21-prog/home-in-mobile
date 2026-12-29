import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/month_chart.dart';
import 'admin_nav.dart';

class AdminFinance extends StatefulWidget {
  AdminFinance({super.key});
  @override
  State<AdminFinance> createState() => _AdminFinanceState();
}

class _AdminFinanceState extends State<AdminFinance> {
  late String f;
  int? sel;

  @override
  void initState() {
    super.initState();
    f = financeFilter.value;
    financeFilter.value = 'Semua';
  }

  @override
  Widget build(BuildContext context) {
    final data = S.monthly(6);
    final idx = (sel ?? data.length - 1).clamp(0, data.length - 1);
    final m = data[idx];
    final total = m.$2 + m.$3;
    final rate = total == 0 ? 0 : (m.$2 * 100 / total).round();
    final isNow = idx == data.length - 1;
    final list = S.paymentsB.where((p) => f == 'Semua' || p.status == f).toList()..sort((a, b) => b.period.compareTo(a.period));
    return ListView(padding: const EdgeInsets.all(16), children: [
      pageTitle('Laporan Keuangan', '${S.curB == null ? 'Semua Gedung' : S.bName(S.curB)} • ringkasan pemasukan dan tagihan'),
      GradientHeader(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isNow ? 'Pemasukan Bulan Ini • ${m.$4}' : 'Pemasukan ${m.$4}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(rp(m.$2), key: ValueKey(idx), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 4),
          Text('Belum lunas: ${rp(m.$3)}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 10),
          Pill('Kepatuhan bayar $rate%', Colors.white),
        ]),
      ),
            Row(children: [
        Expanded(
          child: card(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Pemasukan ${m.$4}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
              const SizedBox(height: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(rp(m.$2), key: ValueKey('in$idx'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: kGreen)),
              ),
            ]),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: card(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Piutang ${m.$4}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
              const SizedBox(height: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(rp(m.$3), key: ValueKey('out$idx'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: kRed)),
              ),
            ]),
          ),
        ),
      ]),
      sectionTitle('Grafik 6 Bulan Terakhir'),
      const Padding(
        padding: EdgeInsets.only(left: 2, bottom: 8),
        child: Text('Ketuk batang untuk melihat pemasukan bulan tersebut di kartu biru atas', style: TextStyle(fontSize: 11, color: Colors.black54)),
      ),
      card(child: MonthChart(data, selected: idx, onSelect: (i) => setState(() => sel = i))),
      sectionTitle('Konfirmasi & Riwayat Pembayaran'),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final x in const ['Semua', 'Menunggu', 'Nunggak', 'Lunas'])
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
      if (list.isEmpty) emptyState('Tidak ada data', Icons.receipt_long_outlined),
      for (final p in list)
        card(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(S.user(p.tenantId)?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text('${p.month} • ${S.room(S.user(p.tenantId)?.roomId)?.name ?? ''} • ${S.bName(S.user(p.tenantId)?.buildingId)}',
                      style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ]),
              ),
              const SizedBox(width: 10),
              Pill(p.status, statusColor(p.status)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Text(rp(p.amount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              const SizedBox(width: 10),
              if (p.method != '-') Text('via ${p.method}', style: const TextStyle(fontSize: 11, color: Colors.black45)),
              const Spacer(),
              if (p.status == 'Menunggu')
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: kGreen, minimumSize: const Size(0, 38)),
                  onPressed: () => confirmPayment(context, p),
                  icon: const Icon(Icons.verified_rounded, size: 18),
                  label: const Text('Konfirmasi'),
                ),
            ]),
          ]),
        ),
    ]);
  }
}