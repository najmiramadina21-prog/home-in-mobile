import 'package:flutter/foundation.dart';

/// Penghubung navigasi antar menu admin (dipakai kartu "Perlu Dikonfirmasi").
final adminTab = ValueNotifier<int>(0); // 0 Beranda, 1 Kamar, 2 Penghuni, 3 Inbox, 4 Keuangan
final inboxTab = ValueNotifier<int>(0); // 0 Sewa, 1 Perpanjang, 2 Berhenti, 3 Lap.Penghuni, 4 Lap.Penjaga
final financeFilter = ValueNotifier<String>('Semua');