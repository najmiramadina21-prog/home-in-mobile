import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';

/// Tampil setelah login / daftar jika akun belum terhubung ke sebuah gedung.
class BuildingPickPage extends StatelessWidget {
  const BuildingPickPage({super.key});
  @override
  Widget build(BuildContext context) {
    final guard = S.me!.role == 'penjaga';
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFCFE3FF), kBg])),
        child: SafeArea(
          child: Column(children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(onPressed: () => askLogout(context), icon: const Icon(Icons.logout_rounded), label: const Text('Keluar')),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(24, 0, 24, 24), children: [
                const Center(child: CircleAvatar(radius: 32, backgroundColor: Colors.white, child: Icon(Icons.apartment_rounded, size: 34, color: kBlue))),
                const SizedBox(height: 12),
                const Center(child: Text('Pilih Gedung', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: kBlue))),
                Center(
                  child: Text(
                    guard ? 'Pilih gedung tempat Anda bertugas' : 'Pilih gedung tempat Anda tinggal',
                    style: const TextStyle(color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 22),
                if (S.buildings.isEmpty) emptyState('Belum ada gedung. Hubungi pengelola kost.', Icons.apartment_outlined),
                for (final b in S.buildings)
                  card(
                    onTap: () => S.setMyBuilding(b.id),
                    child: Row(children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(gradient: kGrad, borderRadius: BorderRadius.circular(16)),
                        child: const Icon(Icons.apartment_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(b.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          Text(b.address.isEmpty ? '-' : b.address, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                          const SizedBox(height: 4),
                          Text('${S.rooms.where((r) => r.buildingId == b.id && r.free).length} kamar kosong',
                              style: const TextStyle(fontSize: 11, color: kGreen, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Colors.black38),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}