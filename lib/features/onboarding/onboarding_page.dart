import 'package:flutter/material.dart';
import '../../core/data.dart';
import '../../main.dart';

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
    if (_nama.trim().isEmpty || _lahir == null) {
      pesanKey.currentState?.showSnackBar(const SnackBar(content: Text('Isi nama anak dan tanggal lahir dulu ya.')));
      return;
    }
    setState(() => _proses = true);
    try {
      final user = db.auth.currentUser!;
      await db.from('profiles').upsert({'id': user.id, 'nama': user.userMetadata?['nama'] ?? user.email ?? 'Pengguna'});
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
