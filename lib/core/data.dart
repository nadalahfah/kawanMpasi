import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final pesanKey = GlobalKey<ScaffoldMessengerState>();
SupabaseClient get db => Supabase.instance.client;
String hari(DateTime d) => d.toIso8601String().substring(0, 10);

// Data sementara (hilang saat app ditutup). Nanti diganti Supabase.
const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
String tgl(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';
const jenisUkur = ['Berat (kg)', 'Tinggi (cm)', 'L. kepala (cm)'];

class Ukur {
  final int jenis;
  final DateTime tanggal;
  final double nilai;
  String? id;
  Ukur(this.jenis, this.tanggal, this.nilai);
}

class Jadwal {
  final DateTime tanggal;
  String jam, menu, kat, resep;
  bool selesai = false, tersimpan = false, diubah = false;
  String? id;
  Jadwal(this.tanggal, this.jam, this.menu, {this.kat = 'MPASI', this.resep = ''});
}

class AppData extends ChangeNotifier {
  String nama = '';
  DateTime lahir = DateTime.now();
  String? anakId;
  final alergi = <String>{};
  final ukur = <Ukur>[];
  final jadwal = <Jadwal>[];
  final _idUkur = <String>{}, _idJadwal = <String>{};
  String _namaLama = '';
  DateTime _lahirLama = DateTime.now();
  Future<void> _antre = Future.value();

  void kosongkan() {
    anakId = null;
    for (final k in <Set>[alergi, _idUkur, _idJadwal]) {
      k.clear();
    }
    ukur.clear();
    jadwal.clear();
  }

  /// Mengambil data anak pertama. Mengembalikan false kalau belum ada.
  Future<bool> muat() async {
    final anak = await db.from('children').select().order('created_at').limit(1).maybeSingle();
    kosongkan();
    if (anak == null) return false;
    final id = anak['id'] as String;
    final a = await db.from('child_allergies').select().eq('child_id', id);
    final u = await db.from('measurements').select().eq('child_id', id);
    final j = await db.from('schedules').select().eq('child_id', id);
    anakId = id;
    nama = _namaLama = anak['nama'];
    lahir = _lahirLama = DateTime.parse(anak['tanggal_lahir']);
    alergi.addAll([for (final x in a) x['alergen'] as String]);
    for (final x in u) {
      ukur.add(Ukur(x['jenis'], DateTime.parse(x['tanggal']), (x['nilai'] as num).toDouble())..id = x['id']);
      _idUkur.add(x['id']);
    }
    for (final x in j) {
      jadwal.add(Jadwal(DateTime.parse(x['tanggal']), (x['jam'] as String).substring(0, 5).replaceAll(':', '.'),
          x['menu'], kat: x['kategori'], resep: x['catatan'])
        ..id = x['id']
        ..selesai = x['selesai']
        ..tersimpan = x['selesai']);
      _idJadwal.add(x['id']);
    }
    notifyListeners();
    return true;
  }

  String _jam(String t) {
    final m = RegExp(r'^([01]?\d|2[0-3])[.:]([0-5]\d)$').firstMatch(t.trim());
    return m == null ? '08:00' : '${m[1]!.padLeft(2, '0')}:${m[2]}';
  }

  Future<void> _simpan() async {
    final anak = anakId;
    if (anak == null) return;
    if (nama != _namaLama || lahir != _lahirLama) {
      await db.from('children').update({'nama': nama, 'tanggal_lahir': hari(lahir)}).eq('id', anak);
      _namaLama = nama;
      _lahirLama = lahir;
    }
    for (final u in ukur.where((u) => u.id == null).toList()) {
      final r = await db.from('measurements').insert(
          {'child_id': anak, 'jenis': u.jenis, 'nilai': u.nilai, 'tanggal': hari(u.tanggal)}).select('id').single();
      u.id = r['id'];
      _idUkur.add(u.id!);
    }
    for (final id in _idUkur.difference({for (final u in ukur) u.id}).toList()) {
      await db.from('measurements').delete().eq('id', id);
      _idUkur.remove(id);
    }
    for (final j in jadwal.toList()) {
      final selesai = j.selesai;
      if (j.id == null) {
        final r = await db.from('schedules').insert({
          'child_id': anak, 'tanggal': hari(j.tanggal), 'jam': _jam(j.jam), 'kategori': j.kat,
          'menu': j.menu, 'catatan': j.resep, 'selesai': selesai,
        }).select('id').single();
        j.id = r['id'];
        _idJadwal.add(j.id!);
      } else if (j.diubah || selesai != j.tersimpan) {
        j.diubah = false;
        await db.from('schedules').update({
          'jam': _jam(j.jam), 'kategori': j.kat, 'menu': j.menu, 'catatan': j.resep, 'selesai': selesai,
        }).eq('id', j.id!);
      }
      j.tersimpan = selesai;
    }
    for (final id in _idJadwal.difference({for (final j in jadwal) j.id}).toList()) {
      await db.from('schedules').delete().eq('id', id);
      _idJadwal.remove(id);
    }
  }

  void gagal(Object e) => pesanKey.currentState?.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));

  void catat(String menu, String usia, String gtm, Set<String> alg, Set<String> bahan) {
    if (anakId == null) return;
    db.from('recommendation_history').insert({
      'child_id': anakId, 'menu': menu, 'usia': usia, 'gtm': gtm,
      'alergi': alg.toList(), 'bahan': bahan.toList(),
    }).then((_) {}, onError: gagal);
  }

  int get umurBulan {
    final n = DateTime.now();
    final b = (n.year - lahir.year) * 12 + n.month - lahir.month;
    return n.day < lahir.day ? b - 1 : b;
  }

  List<Ukur> riwayat(int jenis) =>
      ukur.where((u) => u.jenis == jenis).toList()..sort((a, b) => a.tanggal.compareTo(b.tanggal));

  List<Jadwal> pada(DateTime d) => jadwal.where((j) => DateUtils.isSameDay(j.tanggal, d)).toList()
    ..sort((a, b) => a.jam.compareTo(b.jam));

  void ubah(VoidCallback aksi) {
    aksi();
    notifyListeners();
    _antre = _antre.then((_) => _simpan()).catchError((Object e) async {
      gagal(e);
      try {
        await muat();
      } catch (_) {}
    });
  }
}

final data = AppData();

Widget kartu(Widget isi, [Color warna = Colors.white]) => Card(
      color: warna,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(padding: const EdgeInsets.all(16), child: isi),
    );

Widget judul(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(t, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    );

Future<String?> tanya(BuildContext context, String t) {
  var teks = '';
  return showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(t),
      content: TextField(autofocus: true, onChanged: (v) => teks = v),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(c, teks.trim()), child: const Text('Simpan')),
      ],
    ),
  );
}
