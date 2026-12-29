import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'api.dart';

const reportTypes = {
  'rusak': 'Fasilitas Rusak',
  'keluhan': 'Keluhan',
  'saran': 'Saran',
  'izin_malam': 'Izin Keluar Malam',
  'tamu': 'Tamu Berkunjung',
  'pelanggaran': 'Pelanggaran Penghuni',
  'lama_pergi': 'Penghuni Pergi Lama',
  'log': 'Log Gerbang',
};

const typeMeta = <String, (IconData, Color)>{
  'rusak': (Icons.build_circle_rounded, Color(0xFFE65100)),
  'keluhan': (Icons.sentiment_dissatisfied_rounded, Color(0xFFC62828)),
  'saran': (Icons.lightbulb_rounded, Color(0xFF6A1B9A)),
  'izin_malam': (Icons.nightlight_round, Color(0xFF283593)),
  'tamu': (Icons.group_add_rounded, Color(0xFF00796B)),
  'pelanggaran': (Icons.gavel_rounded, Color(0xFFB71C1C)),
  'lama_pergi': (Icons.flight_takeoff_rounded, Color(0xFF455A64)),
  'log': (Icons.login_rounded, Color(0xFF0057B8)),
};

const typeDesc = {
  'rusak': 'Lampu, AC, keran, dan fasilitas lain',
  'keluhan': 'Gangguan kenyamanan di kost',
  'saran': 'Masukan untuk pengelola',
  'izin_malam': 'Pulang melewati jam 23:00',
  'tamu': 'Teman / keluarga berkunjung',
  'pelanggaran': 'Pelanggaran aturan kost',
  'lama_pergi': 'Penghuni pergi dalam waktu lama',
};

/// Spesifikasi isian tambahan per jenis laporan. kind: text | date | time | chips
class FSpec {
  final String label, kind;
  final List<String> opts;
  const FSpec(this.label, this.kind, [this.opts = const []]);
}

const typeFields = <String, List<FSpec>>{
  'rusak': [FSpec('Lokasi / fasilitas yang rusak', 'text')],
  'izin_malam': [FSpec('Tanggal keluar', 'date'), FSpec('Perkiraan jam pulang', 'time'), FSpec('Tujuan / alasan', 'text')],
  'tamu': [
    FSpec('Hubungan dengan tamu', 'chips', ['Teman', 'Keluarga', 'Lainnya']),
    FSpec('Tanggal berkunjung', 'date'),
    FSpec('Jam datang', 'time'),
    FSpec('Jam pulang', 'time'),
  ],
  'pelanggaran': [FSpec('Nama / kamar penghuni terkait', 'text'), FSpec('Tanggal kejadian', 'date')],
  'lama_pergi': [FSpec('Nama / kamar penghuni', 'text'), FSpec('Tanggal pergi', 'date'), FSpec('Tanggal pulang', 'date')],
};

const facilityIcons = <IconData>[
  Icons.ac_unit, Icons.wifi, Icons.bathtub, Icons.chair, Icons.hot_tub, Icons.lock,
  Icons.local_laundry_service, Icons.tv, Icons.kitchen, Icons.local_parking, Icons.bed, Icons.air,
];

const _bln = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
String monthLabel(DateTime d) => '${_bln[d.month - 1]} ${d.year}';
String shortMonth(DateTime d) => _bln[d.month - 1].substring(0, 3);
String dayLabel(DateTime d) => '${d.day} ${shortMonth(d)} ${d.year}';
String timeLabel(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
String dateLabel(DateTime d) => '${dayLabel(d)}, ${timeLabel(d)}';
String todLabel(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
String _p2(int n) => n.toString().padLeft(2, '0');
String ymd(DateTime d) => '${d.year}-${_p2(d.month)}-${_p2(d.day)}';
String ymdhms(DateTime d) => '${ymd(d)} ${_p2(d.hour)}:${_p2(d.minute)}:${_p2(d.second)}';

class Building {
  String id, name, address;
  Building(this.id, this.name, this.address);
}

class AppUser {
  String id, name, email, pass, role, phone, job, address, emergency;
  String? roomId, buildingId;
  DateTime? since;
  AppUser(this.id, this.name, this.email, this.pass, this.role,
      {this.phone = '', this.job = '', this.address = '', this.emergency = '', this.roomId, this.buildingId, this.since});
}

class Facility {
  String id, name, desc;
  int iconIdx;
  Facility(this.id, this.name, this.iconIdx, this.desc);
}

class Room {
  String id, name, floor;
  String? buildingId;
  int price;
  List<String> fac;
  String? tenantId;
  DateTime? end;
  Room(this.id, this.name, this.floor, this.price, this.fac, this.buildingId);
  bool get free => tenantId == null;
}

class Payment {
  String id, tenantId, status, method; // Nunggak, Menunggu, Lunas
  DateTime period;
  int amount;
  DateTime? paidAt;
  Payment(this.id, this.tenantId, this.period, this.amount, this.status, {this.method = '-'});
  String get month => monthLabel(period);
}

class Report {
  String id, type, title, body, by, byRole, tag, status, byId, detail;
  String? buildingId;
  Map<String, String> fields;
  Uint8List? photo;
  bool late;
  String? reply;
  DateTime at;
  Report(this.id, this.type, this.title, this.body, this.by, this.byRole,
      {this.late = false,
      this.tag = '',
      this.status = 'Baru',
      this.buildingId,
      this.photo,
      this.byId = '',
      this.detail = '',
      Map<String, String>? fields,
      DateTime? at})
      : fields = fields ?? {},
        at = at ?? DateTime.now();
}

class Req {
  String id, kind, name, phone, email, roomId, status; // kind: sewa | perpanjang | berhenti
  int months;
  String? tenantId, buildingId;
  DateTime at;
  Req(this.id, this.kind, this.name, this.phone, this.email, this.roomId, this.months,
      {this.tenantId, this.buildingId, this.status = 'Menunggu', DateTime? at})
      : at = at ?? DateTime.now();
}

class Ann {
  String id, title, body, kind, audience; // kind: pengumuman | pengingat
  String? to;
  DateTime at;
  Ann(this.id, this.title, this.body, {this.kind = 'pengumuman', this.audience = 'semua', this.to, DateTime? at})
      : at = at ?? DateTime.now();
}

final S = Store();

class Store extends ChangeNotifier {
  final buildings = <Building>[];
  final users = <AppUser>[];
  final rooms = <Room>[];
  final facilities = <Facility>[];
  final payments = <Payment>[];
  final reports = <Report>[];
  final reqs = <Req>[];
  final anns = <Ann>[];
  AppUser? me;
  String? curB; // gedung yang sedang dikelola admin (null = semua gedung)
  String? _meId;
  Timer? _tm, _poll;
  int _n = 100;

  /// Mode database: id sementara diganti id asli setelah server membalas.
  String _id() => ApiCfg.enabled ? 'tmp${_n++}' : '${_n++}';

  Store() {
    if (!ApiCfg.enabled) _seed();
  }

  // =====================================================================
  //  SINKRONISASI DATABASE
  // =====================================================================
  void _push(String a, Map<String, dynamic> body, {String? tmp}) {
    if (!ApiCfg.enabled) return;
    Api.push(a, body, tempId: tmp, done: _later);
  }

  void _later() {
    _tm?.cancel();
    _tm = Timer(const Duration(milliseconds: 350), () {
      if (Api.pending == 0 && me != null) hydrate().catchError((_) {});
    });
  }

  void _start() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 20), (_) {
      if (me != null && Api.pending == 0) hydrate().catchError((_) {});
    });
  }

  void _wipe() {
    for (final l in [users, rooms, facilities, payments, reports, reqs, anns]) {
      l.clear();
    }
  }

  Future<void> loadBuildings() async {
    if (!ApiCfg.enabled) return;
    try {
      final r = await Api.call('buildings');
      buildings
        ..clear()
        ..addAll([for (final e in (r['buildings'] as List)) Building('${e['id']}', '${e['name']}', '${e['address'] ?? ''}')]);
      _c();
    } on ApiError catch (e) {
      Api.toast(e.msg);
    }
  }

  /// Ambil seluruh data dari database dan ganti data lokal.
  Future<void> hydrate() async {
    if (Api.token == null) return;
    Map<String, dynamic> r;
    try {
      r = await Api.call('sync');
    } on ApiError catch (e) {
      if (e.code == 401) logout();
      rethrow;
    }
    if (Api.token == null) return;
    String? s(dynamic v) => v == null ? null : '$v';
    DateTime? d(dynamic v) => v == null ? null : DateTime.tryParse('$v'.replaceFirst(' ', 'T'));
    List l(String k) => (r[k] as List?) ?? const [];

    buildings
      ..clear()
      ..addAll([for (final e in l('buildings')) Building('${e['id']}', '${e['name']}', '${e['address'] ?? ''}')]);
    facilities
      ..clear()
      ..addAll([
        for (final e in l('facilities'))
          Facility('${e['id']}', '${e['name']}', ((e['icon'] ?? 0) as num).toInt().clamp(0, facilityIcons.length - 1), '${e['desc'] ?? ''}')
      ]);
    rooms
      ..clear()
      ..addAll([
        for (final e in l('rooms'))
          Room('${e['id']}', '${e['name']}', '${e['floor']}', (e['price'] as num).toInt(), [for (final x in (e['fac'] as List)) '$x'], s(e['buildingId']))
            ..tenantId = s(e['tenantId'])
            ..end = d(e['end'])
      ]);
    users
      ..clear()
      ..addAll([
        for (final e in l('users'))
          AppUser('${e['id']}', '${e['name']}', '${e['email']}', '', '${e['role']}',
              phone: '${e['phone'] ?? ''}',
              job: '${e['job'] ?? ''}',
              address: '${e['address'] ?? ''}',
              emergency: '${e['emergency'] ?? ''}',
              roomId: s(e['roomId']),
              buildingId: s(e['buildingId']),
              since: d(e['since']))
      ]);
    payments
      ..clear()
      ..addAll([
        for (final e in l('payments'))
          Payment('${e['id']}', '${e['tenantId']}', DateTime((e['y'] as num).toInt(), (e['m'] as num).toInt()), (e['amount'] as num).toInt(), '${e['status']}',
              method: '${e['method'] ?? '-'}')
            ..paidAt = d(e['paidAt'])
      ]);
    reports
      ..clear()
      ..addAll([
        for (final e in l('reports'))
          Report('${e['id']}', '${e['type']}', '${e['title']}', '${e['body'] ?? ''}', '${e['by']}', '${e['byRole']}',
              late: e['late'] == true,
              tag: '${e['tag'] ?? ''}',
              status: '${e['status']}',
              buildingId: s(e['buildingId']),
              photo: e['photo'] == null ? null : base64Decode('${e['photo']}'),
              byId: '${e['byId'] ?? ''}',
              detail: '${e['detail'] ?? ''}',
              fields: e['fields'] is Map ? (e['fields'] as Map).map((k, v) => MapEntry('$k', '$v')) : {},
              at: d(e['at']))
            ..reply = s(e['reply'])
      ]);
    reqs
      ..clear()
      ..addAll([
        for (final e in l('reqs'))
          Req('${e['id']}', '${e['kind']}', '${e['name']}', '${e['phone'] ?? ''}', '${e['email']}', '${e['roomId'] ?? ''}', (e['months'] as num).toInt(),
              tenantId: s(e['tenantId']), buildingId: s(e['buildingId']), status: '${e['status']}', at: d(e['at']))
      ]);
    anns
      ..clear()
      ..addAll([
        for (final e in l('anns'))
          Ann('${e['id']}', '${e['title']}', '${e['body']}', kind: '${e['kind']}', audience: '${e['audience']}', to: s(e['to']), at: d(e['at']))
      ]);
    me = user(_meId);
    _c();
  }

  void _seed() {
    final now = DateTime.now();
    buildings.addAll([
      Building('b1', 'Gedung A', 'Jl. Anggrek Loka No. 82, Serpong'),
      Building('b2', 'Gedung B', 'Jl. Melati Raya No. 15, Serpong'),
    ]);
    facilities.addAll([
      Facility('f1', 'AC Split', 0, 'Pendingin ruangan'),
      Facility('f2', 'WiFi 100Mbps', 1, 'Internet cepat'),
      Facility('f3', 'KM Dalam', 2, 'Kamar mandi pribadi'),
      Facility('f4', 'Meja Belajar', 3, 'Meja dan kursi'),
      Facility('f5', 'Water Heater', 4, 'Air hangat'),
      Facility('f6', 'Smart Lock', 5, 'Kunci digital 24 jam'),
      Facility('f7', 'Laundry', 6, 'Mesin cuci bersama'),
      Facility('f8', 'Kipas Angin', 11, 'Kipas dinding'),
    ]);
    rooms.addAll([
      Room('r101', 'Deluxe Room A-101', 'Lantai 1', 1850000, ['f1', 'f2', 'f3'], 'b1'),
      Room('r102', 'Deluxe Room A-102', 'Lantai 1', 1850000, ['f1', 'f2', 'f3', 'f4'], 'b1'),
      Room('r104', 'Deluxe Suite A-104', 'Lantai 1', 1850000, ['f1', 'f2', 'f3', 'f4', 'f6'], 'b1'),
      Room('r105', 'Standard Room A-105', 'Lantai 1', 1500000, ['f8', 'f2'], 'b1'),
      Room('r202', 'Standard Room B-202', 'Lantai 2', 1600000, ['f8', 'f2', 'f7'], 'b2'),
      Room('r203', 'Studio Room B-203', 'Lantai 2', 1950000, ['f1', 'f2', 'f3', 'f5'], 'b2'),
      Room('r301', 'Studio Loft B-301', 'Lantai 3', 2100000, ['f1', 'f2', 'f3', 'f5', 'f6'], 'b2'),
    ]);
    users.addAll([
      AppUser('a', 'Pak Budi', 'admin@gmail.com', 'admin123', 'admin', phone: '+62 812-0000-1111'),
      AppUser('g', 'Pak Joko', 'penjaga@gmail.com', 'penjaga123', 'penjaga', phone: '+62 813-2222-3333', buildingId: 'b1'),
      AppUser('g2', 'Pak Rudi', 'penjaga2@gmail.com', 'penjaga123', 'penjaga', phone: '+62 813-4444-5555', buildingId: 'b2'),
      AppUser('t1', 'Dimas Suryapratama', 'dimas@gmail.com', 'dimas123', 'penghuni',
          phone: '+62 812-3456-7890', job: 'Software Engineer', address: 'Bandung, Jawa Barat',
          emergency: 'Ibu Ratna • +62 811-1111-2222', roomId: 'r104', buildingId: 'b1', since: DateTime(now.year, now.month - 5, 3)),
      AppUser('t2', 'Sarah Melinda', 'sarah@gmail.com', 'sarah123', 'penghuni',
          phone: '+62 857-1111-2222', job: 'Desainer Grafis', address: 'Surabaya', emergency: 'Bapak Hadi • +62 812-9999-0000',
          roomId: 'r202', buildingId: 'b2', since: DateTime(now.year, now.month - 4, 10)),
      AppUser('t3', 'Andika Pratama', 'andika@gmail.com', 'andika123', 'penghuni',
          phone: '+62 821-3333-4444', job: 'Mahasiswa', address: 'Yogyakarta', emergency: 'Ibu Wati • +62 812-5555-6666',
          roomId: 'r102', buildingId: 'b1', since: DateTime(now.year, now.month - 5, 1)),
      AppUser('t4', 'Jessica Tan', 'jessica@gmail.com', 'jessica123', 'penghuni',
          phone: '+62 878-5555-6666', job: 'Akuntan', address: 'Medan', emergency: 'Ko Andy • +62 811-7777-8888',
          roomId: 'r301', buildingId: 'b2', since: DateTime(now.year, now.month - 3, 15)),
    ]);
    room('r104')!..tenantId = 't1'..end = now.add(const Duration(days: 24));
    room('r202')!..tenantId = 't2'..end = now.add(const Duration(days: 80));
    room('r102')!..tenantId = 't3'..end = now.add(const Duration(days: 12));
    room('r301')!..tenantId = 't4'..end = now.add(const Duration(days: 150));
    _hist('t1', 1850000, 'Nunggak', 5);
    _hist('t2', 1600000, 'Nunggak', 4);
    _hist('t3', 1850000, 'Lunas', 5);
    _hist('t4', 2100000, 'Menunggu', 3);

    reports.addAll([
      Report('x1', 'rusak', 'Pintu gerbang otomatis macet', 'Lokasi / fasilitas yang rusak: Gerbang utama\nUrgensi: Tinggi\nGerbang tidak bisa terbuka sempurna.', 'Dimas Suryapratama', 'penghuni', buildingId: 'b1', at: now.subtract(const Duration(hours: 5))),
      Report('x2', 'keluhan', 'Air panas tidak menyala', 'Water heater kamar tidak berfungsi sejak kemarin.', 'Sarah Melinda', 'penghuni', status: 'Diproses', buildingId: 'b2', at: now.subtract(const Duration(days: 1))),
      Report('x3', 'pelanggaran', 'Tamu menginap tanpa izin', 'Nama / kamar penghuni terkait: Kamar 102\nTamu terlihat menginap setelah jam 23:00.', 'Pak Joko', 'penjaga', buildingId: 'b1', at: now.subtract(const Duration(days: 2))),
      Report('x4', 'log', 'Keluar • Dimas Suryapratama', 'Keterangan cepat: Beli Makan', 'Pak Joko', 'penjaga', tag: 'Keluar', buildingId: 'b1', at: DateTime(now.year, now.month, now.day, 8, 15)),
      Report('x5', 'log', 'Masuk • Dimas Suryapratama', 'Pulang dari warung.', 'Pak Joko', 'penjaga', tag: 'Masuk', buildingId: 'b1', at: DateTime(now.year, now.month, now.day, 8, 40)),
      Report('x6', 'log', 'Keluar • Jessica Tan', '⚠ Melewati jam malam (23:00).', 'Pak Rudi', 'penjaga', tag: 'Keluar', late: true, buildingId: 'b2', at: DateTime(now.year, now.month, now.day, 0, 20)),
      Report('x7', 'log', 'Tamu • Bayu Wicaksono', 'Tamu: Bayu Wicaksono (2 orang)', 'Pak Joko', 'penjaga', tag: 'Tamu', buildingId: 'b1', at: DateTime(now.year, now.month, now.day, 9, 5)),
    ]);
    reqs.addAll([
      Req('q1', 'sewa', 'Rizky Aulia', '+62 812-7000-1001', 'rizky.aulia@gmail.com', 'r101', 12, buildingId: 'b1', at: now.subtract(const Duration(hours: 8))),
      Req('q2', 'sewa', 'Nadia Putri', '+62 813-7000-2002', 'nadia.putri@gmail.com', 'r105', 6, buildingId: 'b1', at: now.subtract(const Duration(days: 1))),
      Req('q3', 'sewa', 'Fajar Hidayat', '+62 857-7000-3003', 'fajar.h@gmail.com', 'r203', 3, buildingId: 'b2', at: now.subtract(const Duration(days: 2))),
      Req('q4', 'perpanjang', 'Andika Pratama', '+62 821-3333-4444', 'andika@gmail.com', 'r102', 6, tenantId: 't3', buildingId: 'b1', at: now.subtract(const Duration(hours: 20))),
    ]);
    anns.addAll([
      Ann('n1', 'Pemadaman Air Sementara', 'Besok pukul 09.00–12.00 air akan dimatikan untuk perawatan tandon.', at: now.subtract(const Duration(hours: 10))),
      Ann('n2', 'Pengingat Pembayaran', 'Tagihan sewa bulan ini belum dibayar. Mohon segera melakukan pembayaran.', kind: 'pengingat', audience: 'penghuni', to: 't1'),
    ]);
  }

  void _hist(String tid, int amount, String current, int months) {
    final now = DateTime.now();
    for (var i = months; i >= 1; i--) {
      payments.add(Payment(_id(), tid, DateTime(now.year, now.month - i), amount, 'Lunas', method: 'VA BCA'));
    }
    payments.add(Payment(_id(), tid, DateTime(now.year, now.month), amount, current, method: current == 'Menunggu' ? 'GoPay' : '-'));
  }

  void _c() => notifyListeners();

  /// Dipanggil saat layar ditarik ke bawah (pull to refresh).
  Future<void> refresh() async {
    if (ApiCfg.enabled && me != null) {
      try {
        await hydrate();
      } on ApiError catch (e) {
        Api.toast(e.msg);
      }
      return;
    }
    await Future.delayed(const Duration(milliseconds: 700));
    _c();
  }

  AppUser? user(String? id) => users.where((u) => u.id == id).firstOrNull;
  Room? room(String? id) => rooms.where((r) => r.id == id).firstOrNull;
  Facility? fac(String id) => facilities.where((f) => f.id == id).firstOrNull;
  Building? bld(String? id) => buildings.where((b) => b.id == id).firstOrNull;
  String bName(String? id) => bld(id)?.name ?? '-';
  List<AppUser> get tenants => users.where((u) => u.role == 'penghuni').toList();
  List<AppUser> get guards => users.where((u) => u.role == 'penjaga').toList();

  // ---------- Cakupan gedung ----------
  String? get scope => me?.role == 'admin' ? curB : (me?.role == 'penjaga' ? me?.buildingId : null);
  bool _in(String? b) => scope == null || b == scope;
  List<Room> get roomsB => rooms.where((r) => _in(r.buildingId)).toList();
  List<AppUser> get tenantsB => tenants.where((t) => t.buildingId == null || _in(t.buildingId)).toList();
  List<Payment> get paymentsB => payments.where((p) => _in(user(p.tenantId)?.buildingId)).toList();
  List<Report> get reportsB => reports.where((r) => r.buildingId == null || _in(r.buildingId)).toList();
  List<Req> get reqsB => reqs.where((q) => _in(q.buildingId)).toList();

  void setBuilding(String? id) {
    curB = id;
    _c();
  }

  /// Hanya penjaga yang memilih / berpindah gedung sendiri.
  void setMyBuilding(String id) {
    me?.buildingId = id;
    _c();
    _push('me.building', {'id': id});
  }

  bool get canSwitchBuilding => me != null && me!.role == 'penjaga';

  // ---------- Gedung (CRUD) ----------
  String? saveBuilding(Building? old, String name, String address) {
    if (name.trim().isEmpty) return 'Nama gedung wajib diisi';
    final b = old ?? Building('b${_id()}', '', '');
    if (old == null) buildings.add(b);
    b
      ..name = name.trim()
      ..address = address.trim();
    _c();
    _push('building.save', {'id': b.id, 'name': b.name, 'address': b.address}, tmp: b.id);
    return null;
  }

  String? deleteBuilding(Building b) {
    if (rooms.any((r) => r.buildingId == b.id)) return 'Gedung masih memiliki kamar. Pindahkan / hapus kamarnya dulu.';
    if (users.any((u) => u.role == 'penjaga' && u.buildingId == b.id)) return 'Gedung masih memiliki penjaga yang bertugas.';
    buildings.remove(b);
    if (curB == b.id) curB = null;
    _c();
    _push('building.delete', {'id': b.id});
    return null;
  }

  // ---------- Penjaga (CRUD oleh admin) ----------
  String? saveGuard(AppUser? old,
      {required String name, required String email, required String phone, required String pass, required String? buildingId}) {
    final em = email.trim().toLowerCase();
    if (name.trim().isEmpty || !em.contains('@')) return 'Nama dan email valid wajib diisi';
    if (users.any((u) => u.email == em && u != old)) return 'Email sudah dipakai akun lain';
    if (old == null && pass.length < 6) return 'Password minimal 6 karakter';
    final g = old ?? AppUser(_id(), '', em, pass, 'penjaga');
    if (old == null) users.add(g);
    g
      ..name = name.trim()
      ..email = em
      ..phone = phone.trim()
      ..buildingId = buildingId;
    if (pass.isNotEmpty) g.pass = pass;
    _c();
    _push('guard.save', {'id': g.id, 'name': g.name, 'email': g.email, 'phone': g.phone, 'pass': pass, 'buildingId': buildingId}, tmp: g.id);
    return null;
  }

  void deleteGuard(AppUser g) {
    users.remove(g);
    _c();
    _push('guard.delete', {'id': g.id});
  }

  // ---------- Auth ----------
  Future<String?> login(String email, String pass) async {
    final em = email.trim().toLowerCase();
    if (!ApiCfg.enabled) {
      final u = users.where((u) => u.email == em && u.pass == pass).firstOrNull;
      if (u == null) return 'Email atau password salah';
      if (u.role == 'penghuni' && u.roomId != null) u.buildingId = room(u.roomId)?.buildingId;
      me = u;
      _c();
      return null;
    }
    try {
      final r = await Api.call('login', {'email': em, 'password': pass});
      Api.token = '${r['token']}';
      _meId = '${r['uid']}';
      await hydrate();
      if (me == null) {
        Api.token = null;
        _wipe();
        return 'Akun tidak ditemukan';
      }
      _start();
      return null;
    } on ApiError catch (e) {
      return e.msg;
    }
  }

  Future<String?> register(String name, String email, String phone, String pass, String? buildingId) async {
    if (name.isEmpty || !email.contains('@') || pass.length < 6) return 'Isi nama, email valid & password min. 6 karakter';
    if (buildingId == null) return 'Pilih gedung tempat tinggal Anda';
    final em = email.trim().toLowerCase();
    if (ApiCfg.enabled) {
      try {
        await Api.call('register', {'nama': name, 'email': em, 'no_hp': phone, 'password': pass, 'gedung_id': buildingId});
        return null;
      } on ApiError catch (e) {
        return e.msg;
      }
    }
    if (users.any((u) => u.email == em)) return 'Email sudah terdaftar';
    users.add(AppUser(_id(), name, em, pass, 'penghuni', phone: phone, buildingId: buildingId));
    return null;
  }

  void logout() {
    _tm?.cancel();
    _poll?.cancel();
    if (ApiCfg.enabled) {
      Api.call('logout').catchError((_) => <String, dynamic>{});
      Api.token = null;
      _meId = null;
      Api.idMap.clear();
      _wipe();
    }
    me = null;
    curB = null;
    _c();
  }

  void updateProfile(String name, String phone, String job, String address, String emergency) {
    me!
      ..name = name
      ..phone = phone
      ..job = job
      ..address = address
      ..emergency = emergency;
    _c();
    _push('profile.update', {'name': name, 'phone': phone, 'job': job, 'address': address, 'emergency': emergency});
  }

  // ---------- Fasilitas ----------
  void saveFacility(Facility? old, String name, int iconIdx, String desc) {
    final f = old ?? Facility('f${_id()}', name, iconIdx, desc);
    if (old == null) {
      facilities.add(f);
    } else {
      old
        ..name = name
        ..iconIdx = iconIdx
        ..desc = desc;
    }
    _c();
    _push('facility.save', {'id': f.id, 'name': name, 'icon': iconIdx, 'desc': desc}, tmp: f.id);
  }

  void deleteFacility(Facility f) {
    facilities.remove(f);
    for (final r in rooms) {
      r.fac.remove(f.id);
    }
    _c();
    _push('facility.delete', {'id': f.id});
  }

  int facilityUsage(Facility f) => rooms.where((r) => r.fac.contains(f.id)).length;

  // ---------- Kamar ----------
  void saveRoom(Room? old, String name, String floor, int price, List<String> fac, String? buildingId) {
    final r = old ?? Room('r${_id()}', name, floor, price, fac, buildingId);
    if (old == null) {
      rooms.add(r);
    } else {
      old
        ..name = name
        ..floor = floor
        ..price = price
        ..fac = fac
        ..buildingId = buildingId;
      user(old.tenantId)?.buildingId = buildingId;
    }
    _c();
    _push('room.save', {'id': r.id, 'name': name, 'floor': floor, 'price': price, 'fac': fac, 'buildingId': buildingId}, tmp: r.id);
  }

  void deleteRoom(Room r) {
    rooms.remove(r);
    _c();
    _push('room.delete', {'id': r.id});
  }

  // ---------- Penghuni (CRUD oleh admin) ----------
  String? saveTenant(AppUser? old,
      {required String name,
      required String email,
      required String phone,
      required String pass,
      String? roomId,
      String job = '',
      String? buildingId,
      DateTime? since,
      DateTime? end}) {
    final em = email.trim().toLowerCase();
    if (name.trim().isEmpty || !em.contains('@')) return 'Nama dan email valid wajib diisi';
    if (users.any((u) => u.email == em && u != old)) return 'Email sudah dipakai akun lain';
    if (old == null && pass.length < 6) return 'Password minimal 6 karakter';
    final t = old ?? AppUser(_id(), '', em, pass, 'penghuni');
    if (old == null) users.add(t);
    t
      ..name = name.trim()
      ..email = em
      ..phone = phone.trim()
      ..job = job.trim();
    if (pass.isNotEmpty) t.pass = pass;
    if (t.roomId != roomId) {
      final prev = room(t.roomId);
      prev?.tenantId = null;
      prev?.end = null;
      t.roomId = roomId;
      final r = room(roomId);
      if (r != null) {
        r.tenantId = t.id;
        t.since = since ?? DateTime.now();
        r.end = end ?? t.since!.add(const Duration(days: 365));
      }
    } else if (t.roomId != null) {
      if (since != null) t.since = since;
      if (end != null) room(t.roomId)?.end = end;
    }
    final rr = room(t.roomId);
    if (rr != null) {
      t.buildingId = rr.buildingId;
    } else if (buildingId != null) {
      t.buildingId = buildingId;
    }
    _c();
    _push('tenant.save', {
      'id': t.id,
      'name': t.name,
      'email': t.email,
      'phone': t.phone,
      'pass': pass,
      'roomId': t.roomId,
      'job': t.job,
      'buildingId': t.buildingId,
      'since': t.since == null ? null : ymd(t.since!),
      'end': rr?.end == null ? null : ymd(rr!.end!),
    }, tmp: t.id);
    return null;
  }

  void deleteTenant(AppUser t) {
    final r = room(t.roomId);
    r?.tenantId = null;
    r?.end = null;
    payments.removeWhere((p) => p.tenantId == t.id);
    users.remove(t);
    _c();
    _push('tenant.delete', {'id': t.id});
  }

  String tenantStatus(AppUser t) {
    if (t.roomId == null) return 'Tanpa Kamar';
    final ps = paysOf(t.id);
    if (ps.any((p) => p.status == 'Nunggak')) return 'Nunggak';
    if (ps.any((p) => p.status == 'Menunggu')) return 'Menunggu';
    return 'Lunas';
  }

  // ---------- Laporan ----------
  void addReport(String type, String title, String body,
      {bool late = false, String tag = '', DateTime? at, Uint8List? photo, String detail = '', Map<String, String>? fields}) {
    final r = Report(_id(), type, title, body, me!.name, me!.role,
        late: late,
        tag: tag,
        buildingId: me!.buildingId ?? room(me!.roomId)?.buildingId,
        photo: photo,
        byId: me!.id,
        detail: detail,
        fields: fields,
        at: at);
    reports.insert(0, r);
    _c();
    _push('report.add', {
      'type': type,
      'title': title,
      'body': body,
      'detail': detail,
      'fields': fields ?? {},
      'tag': tag,
      'late': late,
      'at': ymdhms(r.at),
      'photo': photo == null ? null : base64Encode(photo),
    }, tmp: r.id);
  }

  bool isMine(Report r) =>
      me != null && (r.byId.isNotEmpty ? r.byId == me!.id : (r.by == me!.name && r.byRole == me!.role));

  /// Hanya pembuat laporan, selama masih "Baru" dan belum ditanggapi.
  bool canModify(Report r) =>
      me != null && (me!.role == 'penjaga' || me!.role == 'penghuni') && isMine(r) && r.status == 'Baru' && r.reply == null;

  void updateReport(Report r,
      {required String type,
      required String title,
      required String body,
      String detail = '',
      Map<String, String>? fields,
      Uint8List? photo,
      bool? late,
      String? tag,
      DateTime? at}) {
    r
      ..type = type
      ..title = title
      ..body = body
      ..detail = detail
      ..fields = fields ?? r.fields
      ..photo = photo;
    if (late != null) r.late = late;
    if (tag != null) r.tag = tag;
    if (at != null) r.at = at;
    _c();
    _push('report.update', {
      'id': r.id,
      'type': r.type,
      'title': r.title,
      'body': r.body,
      'detail': r.detail,
      'fields': r.fields,
      'tag': r.tag,
      'late': r.late,
      'at': ymdhms(r.at),
      'photo': photo == null ? null : base64Encode(photo),
    });
  }

  void deleteReport(Report r) {
    reports.remove(r);
    _c();
    _push('report.delete', {'id': r.id});
  }

  void setStatus(Report r, String s) {
    r.status = s;
    _c();
    _push('report.status', {'id': r.id, 'status': s.toLowerCase()});
  }

  void reply(Report r, String text) {
    r.reply = text;
    r.status = 'Selesai';
    _c();
    _push('report.reply', {'id': r.id, 'text': text});
  }

  int logsToday(String tag, {bool late = false}) {
    final n = DateTime.now();
    return reportsB
        .where((r) =>
            r.type == 'log' && (late ? r.late : r.tag == tag) && r.at.year == n.year && r.at.month == n.month && r.at.day == n.day)
        .length;
  }

  // ---------- Pengumuman & pengingat ----------
  void announce(String t, String b, {String kind = 'pengumuman', String audience = 'semua', String? to}) {
    final a = Ann(_id(), t, b, kind: kind, audience: audience, to: to);
    anns.insert(0, a);
    _c();
    if (kind == 'pengingat' && to != null) {
      _push('remind', {'to': to, 'title': t, 'body': b}, tmp: a.id);
    } else {
      _push('ann.save', {'id': a.id, 'title': t, 'body': b, 'audience': audience}, tmp: a.id);
    }
  }

  void deleteAnn(Ann a) {
    anns.remove(a);
    _c();
    _push('ann.delete', {'id': a.id});
  }

  void updateAnn(Ann a, String title, String body, String audience) {
    a
      ..title = title
      ..body = body
      ..audience = audience
      ..at = DateTime.now();
    anns.remove(a);
    anns.insert(0, a);
    _c();
    _push('ann.save', {'id': a.id, 'title': title, 'body': body, 'audience': audience});
  }

  // ---------- Keuangan ----------
  String? bill(AppUser t) {
    final r = room(t.roomId);
    if (r == null) return 'Penghuni belum menempati kamar';
    final now = DateTime.now();
    final p0 = DateTime(now.year, now.month);
    if (paysOf(t.id).any((p) => p.period == p0)) return 'Tagihan bulan ini sudah dibuat';
    final p = Payment(_id(), t.id, p0, r.price, 'Nunggak');
    payments.add(p);
    _c();
    _push('payment.bill', {'tenantId': t.id, 'period': ymd(p0), 'amount': r.price}, tmp: p.id);
    return null;
  }

  void payWith(Payment p, String method) {
    p.status = 'Menunggu';
    p.method = method;
    p.paidAt = DateTime.now();
    _c();
    _push('payment.pay', {'id': p.id, 'method': method});
  }

  void confirmPay(Payment p) {
    p.status = 'Lunas';
    _c();
    _push('payment.confirm', {'id': p.id});
  }

  List<Payment> paysOf(String tid) => payments.where((p) => p.tenantId == tid).toList();
  int get income => paymentsB.where((p) => p.status == 'Lunas').fold(0, (a, p) => a + p.amount);
  int get pending => paymentsB.where((p) => p.status != 'Lunas').fold(0, (a, p) => a + p.amount);

  /// (label singkat, total lunas, total belum lunas, label bulan lengkap)
  List<(String, int, int, String)> monthly(int n) {
    final now = DateTime.now();
    final out = <(String, int, int, String)>[];
    for (var i = n - 1; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i);
      final ps = paymentsB.where((p) => p.period == d);
      out.add((
        shortMonth(d),
        ps.where((p) => p.status == 'Lunas').fold(0, (a, p) => a + p.amount),
        ps.where((p) => p.status != 'Lunas').fold(0, (a, p) => a + p.amount),
        monthLabel(d),
      ));
    }
    return out;
  }

  // ---------- Pengajuan ----------
  void request(String kind, {int months = 12}) {
    final u = me!;
    final q = Req(_id(), kind, u.name, u.phone, u.email, u.roomId ?? '', months, tenantId: u.id, buildingId: room(u.roomId)?.buildingId);
    reqs.insert(0, q);
    _c();
    _push('req.add', {'kind': kind, 'months': months, 'roomId': u.roomId}, tmp: q.id);
  }

  Req? pendingReq(String tid, String kind) =>
      reqs.where((q) => q.tenantId == tid && q.kind == kind && q.status == 'Menunggu').firstOrNull;

  int pendingCount(String kind) => reqsB.where((q) => q.kind == kind && q.status == 'Menunggu').length;

  String? decide(Req q, bool ok) {
    final r = room(q.roomId);
    if (ok && q.kind == 'sewa' && r != null && !r.free) {
      q.status = 'Ditolak';
      _c();
      _push('req.decide', {'id': q.id, 'ok': false});
      return 'Kamar sudah terisi, pengajuan otomatis ditolak.';
    }
    q.status = ok ? 'Disetujui' : 'Ditolak';
    String? info;
    if (ok && r != null) {
      final now = DateTime.now();
      if (q.kind == 'sewa') {
        var u = user(q.tenantId) ?? users.where((x) => x.email == q.email.toLowerCase()).firstOrNull;
        if (u != null) {
          // Calon penghuni yang sudah punya akun (mis. dari website) dijadikan penghuni
          u
            ..role = 'penghuni'
            ..roomId = r.id
            ..buildingId = r.buildingId
            ..since = now;
          info = 'Calon penghuni kini menjadi penghuni di ${bName(r.buildingId)}.\nLogin memakai email & password saat mendaftar.';
        } else {
          u = AppUser(_id(), q.name, q.email.toLowerCase(), 'homein123', 'penghuni',
              phone: q.phone, roomId: r.id, buildingId: r.buildingId, since: now);
          users.add(u);
          info = 'Akun penghuni telah dibuat di ${bName(r.buildingId)}.\nEmail: ${u.email}\nPassword awal: homein123';
        }
        r.tenantId = u.id;
        r.end = now.add(Duration(days: 30 * q.months));
        payments.add(Payment(_id(), u.id, DateTime(now.year, now.month), r.price, 'Nunggak'));
      } else if (q.kind == 'perpanjang') {
        r.end = (r.end ?? now).add(Duration(days: 30 * q.months));
        info = 'Sewa diperpanjang ${q.months} bulan.';
      } else {
        final t = user(q.tenantId);
        t?.roomId = null;
        r.tenantId = null;
        r.end = null;
        info = 'Sewa diakhiri. Kamar kembali tersedia.';
      }
    }
    _c();
    _push('req.decide', {'id': q.id, 'ok': ok});
    return info;
  }
}