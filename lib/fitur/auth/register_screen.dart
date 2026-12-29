import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final n = TextEditingController(), e = TextEditingController(), h = TextEditingController();
  final p = TextEditingController(), p2 = TextEditingController();
  bool hide = true;
  bool busy = false;
  String? bid;

  @override
  void initState() {
    super.initState();
    // Daftar gedung diambil dari database (belum login, jadi dimuat di sini)
    S.loadBuildings().then((_) {
      if (mounted) setState(() {});
    });
  }

  Widget _f(TextEditingController c, String hint, IconData i, {TextInputType? type, bool pass = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: type,
          obscureText: pass && hide,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(i),
            suffixIcon: pass
                ? IconButton(icon: Icon(hide ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hide = !hide))
                : null,
          ),
        ),
      );

  Future<void> _submit() async {
    if (p.text != p2.text) return snack(context, 'Konfirmasi password tidak sama');
    setState(() => busy = true);
    final err = await S.register(n.text.trim(), e.text, h.text.trim(), p.text, bid);
    if (!mounted) return;
    setState(() => busy = false);
    if (err != null) return snack(context, err);
    snack(context, 'Pendaftaran berhasil, silakan masuk');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFCFE3FF), kBg])),
          child: SafeArea(
            child: Column(children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: kBlue), onPressed: () => Navigator.pop(context)),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Column(children: [
                      const CircleAvatar(radius: 32, backgroundColor: Colors.white, child: Icon(Icons.person_add_alt_1_rounded, size: 34, color: kBlue)),
                      const SizedBox(height: 12),
                      const Text('Buat Akun Baru', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: kBlue)),
                      const Text('Daftar untuk menggunakan Home-in', style: TextStyle(color: Colors.black54)),
                      const SizedBox(height: 22),
                      card(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _f(n, 'Nama lengkap', Icons.person_outline),
                          _f(e, 'Email', Icons.email_outlined, type: TextInputType.emailAddress),
                          _f(h, 'No. HP', Icons.phone_outlined, type: TextInputType.phone),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: DropdownButtonFormField<String>(
                              value: bid,
                              isExpanded: true,
                              decoration: const InputDecoration(hintText: 'Pilih gedung tempat tinggal', prefixIcon: Icon(Icons.apartment_rounded)),
                              items: [
                                for (final b in S.buildings)
                                  DropdownMenuItem(value: b.id, child: Text('${b.name} • ${b.address}', overflow: TextOverflow.ellipsis)),
                              ],
                              onChanged: (v) => setState(() => bid = v),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 4, bottom: 12),
                            child: Text('Gedung tidak dapat diubah setelah pendaftaran.', style: TextStyle(fontSize: 11, color: Colors.black54)),
                          ),
                          _f(p, 'Password (min. 6 karakter)', Icons.lock_outline, pass: true),
                          _f(p2, 'Ulangi password', Icons.lock_reset_rounded, pass: true),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: busy ? null : _submit,
                              child: busy
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                                  : const Text('Daftar'),
                            ),
                          ),
                        ]),
                      ),
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Sudah punya akun? Masuk')),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );
}