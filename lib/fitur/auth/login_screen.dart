import 'package:flutter/material.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'register_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final e = TextEditingController(), p = TextEditingController();
  bool hide = true;   bool busy = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFCFE3FF), kBg])),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  const CircleAvatar(radius: 36, backgroundColor: Colors.white, child: Icon(Icons.home_rounded, size: 40, color: kBlue)),
                  const SizedBox(height: 12),
                  const Text('Home-in', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: kBlue)),
                  const Text('Kost & Co-living', style: TextStyle(color: Colors.black54)),
                  const SizedBox(height: 28),
                  card(
                    child: Column(children: [
                      TextField(controller: e, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'Email', prefixIcon: Icon(Icons.email_outlined))),
                      const SizedBox(height: 12),
                      TextField(
                        controller: p,
                        obscureText: hide,
                        decoration: InputDecoration(
                          hintText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(icon: Icon(hide ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hide = !hide)),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: busy ? null
                            : () async {
                                setState(() => busy = true);
                                final err = await S.login(e.text, p.text);
                                if (!mounted) return;
                                setState(() => busy = false);
                                if (err != null) {
                                  snack(context, err);
                                }
                          },
                          child: busy
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                              : const Text('Masuk'),
                        ),
                      ),
                    ]),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage())),
                    child: const Text('Belum punya akun? Daftar'),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}