import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/store.dart';

String rp(int v) => 'Rp ${v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

Widget card({required Widget child, Color? color, VoidCallback? onTap, EdgeInsets pad = const EdgeInsets.all(16)}) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x140057B8), blurRadius: 14, offset: Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(padding: pad, child: SizedBox(width: double.infinity, child: child)),
        ),
      ),
    );

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  const Pill(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}

Color statusColor(String s) => switch (s) {
      'Lunas' || 'Selesai' || 'Disetujui' => kGreen,
      'Nunggak' || 'Ditolak' => kRed,
      'Diproses' => kBlue,
      'Tanpa Kamar' => Colors.blueGrey,
      _ => Colors.orange.shade800,
    };

Widget sectionTitle(String t, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 10),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
        if (trailing != null) trailing,
      ]),
    );

Widget pageTitle(String t, String sub) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        Text(sub, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ]),
    );

/// Judul halaman + tombol tambah berukuran kecil (tidak menabrak header).
Widget titleWithAdd(String t, String sub, String label, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900), maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(sub, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ]),
        ),
        const SizedBox(width: 10),
        addButton(label, onTap),
      ]),
    );

Widget addButton(String label, VoidCallback onTap) => FilledButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.add, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
    );

Widget emptyState(String text, IconData icon) => Padding(
      padding: const EdgeInsets.all(28),
      child: Column(children: [
        Icon(icon, size: 48, color: Colors.black26),
        const SizedBox(height: 8),
        Text(text, style: const TextStyle(color: Colors.black45), textAlign: TextAlign.center),
      ]),
    );

Widget statTile(IconData i, String v, String l, Color c) => Expanded(
      child: card(
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: c.withOpacity(.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(i, color: c),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c)),
              Text(l, style: const TextStyle(fontSize: 11, color: Colors.black54), maxLines: 2),
            ]),
          ),
        ]),
      ),
    );

class GradientHeader extends StatelessWidget {
  final Widget child;
  final Gradient gradient;
  const GradientHeader({super.key, required this.child, this.gradient = kGrad});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x330057B8), blurRadius: 16, offset: Offset(0, 6))],
        ),
        child: child,
      );
}

void snack(BuildContext c, String m) => ScaffoldMessenger.of(c)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))));

/// Message box konfirmasi di tengah layar.
Future<bool> confirmBox(BuildContext c,
    {required String title,
    required String message,
    String yes = 'Ya, Lanjutkan',
    IconData icon = Icons.help_rounded,
    Color color = kBlue}) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      icon: CircleAvatar(radius: 28, backgroundColor: color.withOpacity(.12), child: Icon(icon, color: color, size: 30)),
      title: Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
      content: Text(message, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: color, minimumSize: const Size(120, 46)),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return r == true;
}

Future<void> infoBox(BuildContext c, String title, String message) => showDialog(
      context: c,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const CircleAvatar(radius: 28, backgroundColor: Color(0x1F1B7F4B), child: Icon(Icons.check_circle_rounded, color: kGreen, size: 32)),
        title: Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(message, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );

Future<void> askLogout(BuildContext c) async {
  final ok = await confirmBox(c,
      title: 'Keluar dari Akun?', message: 'Anda harus masuk kembali untuk menggunakan aplikasi.', yes: 'Ya, Keluar', icon: Icons.logout_rounded, color: kRed);
  if (ok) S.logout();
}

Future<void> confirmPayment(BuildContext c, Payment p) async {
  final u = S.user(p.tenantId);
  final ok = await confirmBox(c,
      title: 'Konfirmasi Pembayaran',
      message: 'Terima pembayaran ${u?.name ?? ''} untuk ${p.month} sebesar ${rp(p.amount)} (${p.method})?',
      yes: 'Ya, Konfirmasi',
      icon: Icons.verified_rounded,
      color: kGreen);
  if (ok) {
    S.confirmPay(p);
    if (c.mounted) snack(c, 'Pembayaran dikonfirmasi');
  }
}

/// Pemilih gedung untuk admin (tampil di atas semua menu admin).
class BuildingBar extends StatelessWidget {
  const BuildingBar({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: S,
        builder: (_, __) {
          final picked = S.curB != null;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            color: picked ? const Color(0xFFE3EEFF) : Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                const Icon(Icons.apartment_rounded, size: 18, color: kBlue),
                const SizedBox(width: 8),
                for (final x in [null, ...S.buildings.map((b) => b.id)])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(x == null ? 'Semua Gedung' : S.bName(x)),
                      selected: S.curB == x,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      side: BorderSide.none,
                      selectedColor: kBlue,
                      backgroundColor: picked ? Colors.white : const Color(0xFFF0F4FA),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: S.curB == x ? Colors.white : Colors.black87,
                      ),
                      onSelected: (_) => S.setBuilding(x),
                    ),
                  ),
              ]),
            ),
          );
        },
      );
}

/// Dialog di tengah layar untuk berpindah gedung (penjaga / penghuni tanpa kamar).
Future<void> switchBuildingDialog(BuildContext c) => showDialog(
      context: c,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const CircleAvatar(radius: 28, backgroundColor: Color(0x1F0057B8), child: Icon(Icons.apartment_rounded, color: kBlue, size: 30)),
        title: const Text('Pilih Gedung', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final b in S.buildings)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.apartment_rounded, color: kBlue),
              title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(b.address, style: const TextStyle(fontSize: 11)),
              trailing: S.me!.buildingId == b.id ? const Icon(Icons.check_circle_rounded, color: kGreen) : null,
              onTap: () {
                S.setMyBuilding(b.id);
                Navigator.pop(ctx);
              },
            ),
        ]),
      ),
    );

/// Kerangka halaman: AppBar + (opsional bar atas) + bottom navigation + logout dengan konfirmasi.
/// [nav] memungkinkan layar lain berpindah tab secara programatik.
class AppShell extends StatefulWidget {
  final String title, subtitle;
  final List<(IconData, String, Widget)> tabs;
  final ValueNotifier<int>? nav;
  final Widget? top;
  const AppShell({super.key, required this.title, required this.subtitle, required this.tabs, this.nav, this.top});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int i = 0;

  @override
  void initState() {
    super.initState();
    widget.nav?.value = 0;
    widget.nav?.addListener(_go);
  }

  void _go() => setState(() => i = widget.nav!.value);

  @override
  void dispose() {
    widget.nav?.removeListener(_go);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          titleSpacing: 16,
          title: Row(children: [
            const CircleAvatar(radius: 17, backgroundColor: kBg, child: Icon(Icons.home_rounded, color: kBlue, size: 21)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                Text(widget.subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54), overflow: TextOverflow.ellipsis),
              ]),
            ),
          ]),
          actions: [
            if (S.canSwitchBuilding)
              IconButton(
                icon: const Icon(Icons.apartment_rounded, color: kBlue),
                tooltip: 'Ganti gedung',
                onPressed: () => switchBuildingDialog(context),
              ),
            IconButton(icon: const Icon(Icons.logout_rounded, color: kBlue), tooltip: 'Keluar', onPressed: () => askLogout(context)),
          ],
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: S.refresh,
            notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
            child: Column(children: [
              if (widget.top != null) widget.top!,
              Expanded(child: widget.tabs[i].$3),
            ]),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: i,
          onDestinationSelected: (v) {
            widget.nav?.value = v;
            setState(() => i = v);
          },
          destinations: [for (final t in widget.tabs) NavigationDestination(icon: Icon(t.$1), label: t.$2)],
        ),
      );
}