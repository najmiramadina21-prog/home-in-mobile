import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';

class PaymentPage extends StatefulWidget {
  final Payment p;
  const PaymentPage(this.p, {super.key});
  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  // id, nama, ikon, biaya layanan
  static const methods = <(String, String, IconData, int)>[
    ('bca', 'Virtual Account BCA', Icons.account_balance_rounded, 2500),
    ('mandiri', 'Virtual Account Mandiri', Icons.account_balance_rounded, 2500),
    ('gopay', 'GoPay', Icons.account_balance_wallet_rounded, 1000),
    ('qris', 'QRIS', Icons.qr_code_2_rounded, 0),
    ('manual', 'Transfer Bank Manual', Icons.swap_horiz_rounded, 0),
  ];
  String sel = 'bca';

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final m = methods.firstWhere((x) => x.$1 == sel);
    final total = p.amount + m.$4;
    final va = '88012${p.id.padLeft(8, '0')}';

    Widget instruction() {
      if (sel == 'bca' || sel == 'mandiri') {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Nomor Virtual Account', style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: Text(va, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.5))),
            IconButton(
              icon: const Icon(Icons.copy_rounded, color: kBlue),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: va));
                snack(context, 'Nomor VA disalin');
              },
            ),
          ]),
          const Text('Buka m-banking / ATM, pilih Virtual Account, masukkan nomor di atas lalu selesaikan pembayaran.', style: TextStyle(fontSize: 12)),
        ]);
      }
      if (sel == 'gopay') {
        return const Text('Buka aplikasi Gojek, pilih Bayar → masukkan nomor tagihan. Pembayaran akan diteruskan ke pemilik kost.', style: TextStyle(fontSize: 13));
      }
      if (sel == 'qris') {
        return const Center(
          child: Column(children: [
            Icon(Icons.qr_code_2_rounded, size: 150),
            Text('Scan QRIS dengan aplikasi pembayaran apa pun', style: TextStyle(fontSize: 12)),
          ]),
        );
      }
      return const Text('Transfer ke BCA 123 456 7890 a.n. Budi Santoso, sesuai nominal total. Simpan bukti transfer Anda.', style: TextStyle(fontSize: 13));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran Sewa', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        GradientHeader(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Sewa ${p.month}', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text(rp(total), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
            const Text('Total yang harus dibayar', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
        sectionTitle('Rincian'),
        card(
          child: Column(children: [
            _line('Sewa kamar ${S.room(S.me!.roomId)?.name ?? ''}', rp(p.amount)),
            _line('Biaya layanan', m.$4 == 0 ? 'Gratis' : rp(m.$4)),
            const Divider(),
            _line('Total', rp(total), bold: true),
          ]),
        ),
        sectionTitle('Pilih Metode Pembayaran'),
        for (final x in methods)
          card(
            onTap: () => setState(() => sel = x.$1),
            color: sel == x.$1 ? const Color(0xFFE8F1FF) : null,
            child: Row(children: [
              CircleAvatar(backgroundColor: kBlue.withOpacity(.12), child: Icon(x.$3, color: kBlue)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(x.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(x.$4 == 0 ? 'Tanpa biaya layanan' : 'Biaya layanan ${rp(x.$4)}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                ]),
              ),
              Icon(sel == x.$1 ? Icons.radio_button_checked : Icons.radio_button_off, color: sel == x.$1 ? kBlue : Colors.black26),
            ]),
          ),
        sectionTitle('Instruksi Pembayaran'),
        card(child: instruction()),
        const SizedBox(height: 70),
      ]),
      bottomSheet: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.check_circle_rounded),
            label: Text('Saya Sudah Bayar • ${rp(total)}'),
            onPressed: () async {
              final nav = Navigator.of(context);
              final msg = ScaffoldMessenger.of(context);
              final ok = await confirmBox(context,
                  title: 'Konfirmasi Pembayaran',
                  message: 'Anda sudah membayar ${rp(total)} melalui ${m.$2}? Pemilik kost akan memverifikasi pembayaran Anda.',
                  yes: 'Ya, Sudah Bayar',
                  icon: Icons.payments_rounded,
                  color: kGreen);
              if (!ok) return;
              S.payWith(p, m.$2);
              nav.pop();
              msg.showSnackBar(const SnackBar(content: Text('Pembayaran terkirim, menunggu konfirmasi pemilik kost'), behavior: SnackBarBehavior.floating));
            },
          ),
        ),
      ),
    );
  }

  Widget _line(String a, String b, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(a, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w400))),
          const SizedBox(width: 12),
          Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600, color: bold ? kBlue : null)),
        ]),
      );
}