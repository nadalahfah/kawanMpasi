// Versi sementara, nanti diganti tampilan dari Anggota 1 dan 2.
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/data.dart';
import '../../main.dart';

class Gerbang extends StatelessWidget {
  const Gerbang({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: db.auth.onAuthStateChange,
        builder: (_, _) {
          final user = db.auth.currentUser;
          return user == null ? const LoginPage() : CekAnak(key: ValueKey(user.id));
        },
      );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController(), _sandi = TextEditingController();
  bool _daftar = false, _proses = false;

  Future<void> _kirim() async {
    final email = _email.text.trim(), sandi = _sandi.text;
    if (!email.contains('@') || sandi.length < 6) return _pesan('Isi email yang benar dan password minimal 6 karakter');
    setState(() => _proses = true);
    try {
      if (_daftar) {
        final r = await db.auth.signUp(email: email, password: sandi);
        if (r.session == null) _pesan('Cek email untuk konfirmasi, lalu login');
      } else {
        await db.auth.signInWithPassword(email: email, password: sandi);
      }
    } on AuthException catch (e) {
      _pesan(e.message);
    } catch (e) {
      _pesan('Tidak bisa terhubung: $e');
    }
    if (mounted) setState(() => _proses = false);
  }

  void _pesan(String t) => pesanKey.currentState?.showSnackBar(SnackBar(content: Text(t)));

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
            const Text('KawanMPASI', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const Text('Teman Setia Bunda, Nutrisi Aman Si Kecil', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: _sandi, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
            const SizedBox(height: 20),
            FilledButton(onPressed: _proses ? null : _kirim, child: Text(_daftar ? 'Daftar' : 'Login')),
            TextButton(
                onPressed: () => setState(() => _daftar = !_daftar),
                child: Text(_daftar ? 'Sudah punya akun? Login' : 'Belum punya akun? Daftar')),
          ]),
        ),
      );
}

class CekAnak extends StatefulWidget {
  const CekAnak({super.key});

  @override
  State<CekAnak> createState() => _CekAnakState();
}

class _CekAnakState extends State<CekAnak> {
  late Future<bool> _muat = data.muat();
  final _alergi = <String>{};
  String _nama = '';
  DateTime? _lahir;
  bool _proses = false;

  Future<void> _simpan() async {
    if (_nama.trim().isEmpty || _lahir == null) return;
    setState(() => _proses = true);
    try {
      final user = db.auth.currentUser!;
      await db.from('profiles').upsert({'id': user.id, 'nama': user.email ?? 'Pengguna'});
      final anak = await db.from('children').insert({'nama': _nama.trim(), 'tanggal_lahir': hari(_lahir!)}).select('id').single();
      if (_alergi.isNotEmpty) {
        await db.from('child_allergies').insert([for (final a in _alergi) {'child_id': anak['id'], 'alergen': a}]);
      }
      _muat = data.muat();
    } catch (e) {
      data.gagal(e);
    }
    if (mounted) setState(() => _proses = false);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
        future: _muat,
        builder: (context, s) {
          if (s.hasError) {
            return Scaffold(
              body: Center(
                child: FilledButton(
                    onPressed: () => setState(() => _muat = data.muat()), child: const Text('Gagal memuat, coba lagi')),
              ),
            );
          }
          if (s.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (s.data == true) return const Utama();
          return Scaffold(
            appBar: AppBar(title: const Text('Data Si Kecil')),
            body: ListView(padding: const EdgeInsets.all(24), children: [
              TextField(onChanged: (v) => _nama = v, decoration: const InputDecoration(labelText: 'Nama anak')),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () async {
                  final d = await showDatePicker(
                      context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                  if (d != null) setState(() => _lahir = d);
                },
                child: Text(_lahir == null ? 'Pilih tanggal lahir' : tgl(_lahir!)),
              ),
              const SizedBox(height: 16),
              const Text('Alergi (kalau ada)'),
              Wrap(spacing: 8, children: [
                for (final a in ['telur', 'susu', 'seafood', 'kacang'])
                  FilterChip(
                      label: Text(a),
                      selected: _alergi.contains(a),
                      onSelected: (v) => setState(() => v ? _alergi.add(a) : _alergi.remove(a))),
              ]),
              const SizedBox(height: 24),
              FilledButton(onPressed: _proses ? null : _simpan, child: const Text('Simpan')),
              TextButton(onPressed: () => db.auth.signOut(), child: const Text('Logout')),
            ]),
          );
        },
      );
}
