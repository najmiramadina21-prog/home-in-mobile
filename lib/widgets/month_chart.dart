import 'package:flutter/material.dart';
import '../core/theme.dart';

/// data: (label singkat, total lunas, total belum lunas, label bulan lengkap)
/// Bulan terpilih ditampilkan di kartu biru pada halaman Keuangan.
class MonthChart extends StatelessWidget {
  final List<(String, int, int, String)> data;
  final int selected;
  final void Function(int) onSelect;
  const MonthChart(this.data, {super.key, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox();
    var mx = 1;
    for (final d in data) {
      if (d.$2 > mx) mx = d.$2;
      if (d.$3 > mx) mx = d.$3;
    }
    double h(int v) => v == 0 ? 2.0 : (v / mx * 110).clamp(4.0, 110.0).toDouble();
    Widget bar(int v, Color c) => Container(
          width: 14,
          height: h(v),
          decoration: BoxDecoration(color: c, borderRadius: const BorderRadius.vertical(top: Radius.circular(6))),
        );
    Widget dot(Color c, String t) => Row(children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(t, style: const TextStyle(fontSize: 11)),
        ]);
    return Column(children: [
      SizedBox(
        height: 180,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var k = 0; k < data.length; k++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(k),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: k == selected ? kBlue.withOpacity(.08) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Text(data[k].$2 == 0 ? '' : (data[k].$2 / 1000000).toStringAsFixed(1),
                        style: const TextStyle(fontSize: 9, color: Colors.black54)),
                    const SizedBox(height: 3),
                    Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                      bar(data[k].$2, kGreen),
                      const SizedBox(width: 3),
                      bar(data[k].$3, kRed),
                    ]),
                    const SizedBox(height: 6),
                    Text(data[k].$1,
                        style: TextStyle(fontSize: 11, fontWeight: k == selected ? FontWeight.w900 : FontWeight.w600, color: k == selected ? kBlue : null)),
                  ]),
                ),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        dot(kGreen, 'Lunas (juta Rp)'),
        const SizedBox(width: 18),
        dot(kRed, 'Belum lunas'),
      ]),
    ]);
  }
}