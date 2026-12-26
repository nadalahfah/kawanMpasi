import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/data.dart';
import '../../core/tema.dart';
import '../dashboard/beranda_page.dart' show f, kotak, ikon;
import 'dadu_engine.dart';
import 'gizi_dialog.dart';

const _gtmOpsi = [
  ('all', 'Semua Kondisi', Icons.layers_outlined),
  ('tumbuh_gigi', 'Tumbuh Gigi', Icons.sentiment_satisfied_outlined),
  ('sakit', 'Sakit (Demam / Sariawan)', Icons.thermostat),
  ('bosan', 'Bosan Tekstur / Monoton', Icons.refresh),
];
const _kelompok = {
  'KARBOHIDRAT': {'beras': '1. Beras', 'kentang': '2. Kentang'},
  'PROTEIN HEWANI': {'ayam': '3. Ayam', 'telur': '4. Telur', 'ikan': '5. Ikan'},
  'PROTEIN NABATI': {'tahu': '6. Tahu', 'tempe': '7. Tempe'},
  'SAYUR': {'wortel': '8. Wortel', 'bayam': '9. Bayam/Kangkung', 'labu': '10. Labu/Tomat'},
};
const _jam = {'Pagi': '08.00', 'Siang': '12.00', 'Malam': '17.30'};

class DaduPage extends StatefulWidget {
  const DaduPage({super.key});

  @override
  State<DaduPage> createState() => _DaduPageState();
}

class _DaduPageState extends State<DaduPage> {
  String _usia = data.umurBulan >= 12 ? '12+' : (data.umurBulan >= 9 ? '9-11' : '6-8');
  final _alergi = {...data.alergi};
  final _stok = <String>{};
  String _gtm = 'all', _waktu = 'Pagi';
  Resep? _hasil;
  bool _sudah = false;
  double _rx = -22, _ry = 32;

  // Hasil lama dihapus tiap filter berubah, supaya menu alergen tidak tertinggal.
  void _ubah(VoidCallback aksi) => setState(() {
        aksi();
        _hasil = null;
        _sudah = false;
      });

  void _balik(Set<String> s, String k) => _ubah(() => s.contains(k) ? s.remove(k) : s.add(k));

  void _kocok() {
    if (data.umurBulan < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menu MPASI tersedia mulai usia 6 bulan')));
      return;
    }
    var c = cariMenu(_usia, _alergi, _gtm, _stok);
    if (c.length > 1) c = c.where((r) => r != _hasil).toList();
    final acak = Random();
    setState(() {
      _sudah = true;
      _rx += 360 + 90 * acak.nextInt(4);
      _ry += 360 + 90 * acak.nextInt(4);
      _hasil = c.isEmpty ? null : c[acak.nextInt(c.length)];
    });
    if (_hasil != null) data.catat(_hasil!.nama, _usia, _gtm, _alergi, _stok);
  }

  Widget _kartu(Widget isi) => Container(
      margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16), decoration: kotak(Colors.white), child: isi);

  Widget _judul(IconData i, String t, [Color c = mawar]) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [Icon(i, size: 16, color: c), const SizedBox(width: 6), Text(t, style: f(12.5, FontWeight.w700))]),
      );

  Widget _pil(String t, bool aktif, VoidCallback tekan, {IconData? i, Color warna = mawar}) => GestureDetector(
        onTap: tekan,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: kotak(aktif ? warna : latar, aktif ? warna : garis, 99).copyWith(boxShadow: []),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (i != null) ...[Icon(i, size: 14, color: aktif ? Colors.white : abu), const SizedBox(width: 6)],
            Text(t, style: f(11.5, FontWeight.w700, aktif ? Colors.white : abu)),
          ]),
        ),
      );

  Widget _alg(String k, String t, IconData i) {
    final on = _alergi.contains(k);
    return Expanded(
      child: GestureDetector(
        onTap: () => _balik(_alergi, k),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: kotak(on ? mawarMuda : latar, on ? mawar : garis, 16).copyWith(boxShadow: []),
          child: Row(children: [
            Icon(i, size: 14, color: on ? mawar : abu),
            const SizedBox(width: 6),
            Expanded(child: Text(t, style: f(12, FontWeight.w600, on ? mawar : tinta))),
            Icon(on ? Icons.check_box : Icons.check_box_outline_blank, size: 18, color: on ? mawar : abu),
          ]),
        ),
      ),
    );
  }

  Widget _hasilResep(Resep r) {
    const label = {'tumbuh_gigi': 'Cocok untuk Tumbuh Gigi', 'sakit': 'Nyaman saat Sakit / Sariawan', 'bosan': 'Variasi Anti Bosan Tekstur'};
    final cocok = r.gtm.contains(_gtm);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: kotak(Colors.white, const Color(0xFFB6D0C6)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  _gtm == 'all'
                      ? '✨ Ramah GTM'
                      : (cocok ? '✨ ${label[_gtm]}' : 'Belum ada menu khusus kondisi GTM ini'),
                  style: f(10.5, FontWeight.w700, mawar)),
              Text(r.nama, style: f(17, FontWeight.w800)),
            ]),
          ),
          ikon(Icons.restaurant_menu, hijau, hijauMuda),
        ]),
        const SizedBox(height: 8),
        Text('⏱ ${r.waktu}    👶 ${r.usia.join(' / ')} Bulan', style: f(11.5, FontWeight.w600, abu)),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(12),
          decoration: kotak(latar, garis, 16).copyWith(boxShadow: []),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Bahan Utama:', style: f(11, FontWeight.w700)),
            Text(r.bahanTeks, style: f(12, FontWeight.w500, abu)),
            const SizedBox(height: 8),
            Text('Cara Pembuatan:', style: f(11, FontWeight.w700)),
            Text(r.cara, style: f(12, FontWeight.w500, abu)),
          ]),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => bukaGizi(context, r),
            icon: const Icon(Icons.monitor_heart_outlined, size: 16, color: hijau),
            label: Text('Lihat info gizi bahan', style: f(12, FontWeight.w700, hijau)),
          ),
        ),
        Text('Pilih Waktu Makan:', style: f(11.5, FontWeight.w700)),
        const SizedBox(height: 8),
        Row(children: [
          for (final w in _jam.keys)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Center(child: _pil(w, _waktu == w, () => setState(() => _waktu = w))),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: hijau),
          icon: const Icon(Icons.event_available, size: 16),
          label: Text('Simpan ke Jadwal ($_waktu)'),
          onPressed: () {
            data.ubah(() => data.jadwal.add(Jadwal(DateTime.now(), _jam[_waktu]!, r.nama)));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"${r.nama}" disimpan ke Jadwal $_waktu')));
          },
        ),
      ]),
    );
  }

  TableRow _baris(List<String> isi, [Color? c]) => TableRow(
        decoration: BoxDecoration(color: c),
        children: [for (final t in isi) Padding(padding: const EdgeInsets.all(8), child: Text(t, style: f(11)))],
      );

  void _panduan() => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Cara Menggunakan Dadu', style: f(16, FontWeight.w800)),
          content: const Text('1. Pilih usia dan centang alergi si Kecil.\n'
              '2. Pakai filter GTM saat tumbuh gigi, sakit, atau bosan.\n'
              '3. Pilih bahan yang ada di kulkas.\n'
              '4. Tekan Kocok Dadu, lalu simpan menu ke Jadwal.'),
        ),
      );

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 16), children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Dadu MPASI ✨', style: f(22, FontWeight.w800)),
              Text('Kocok dadu untuk dapatkan ide menu hari ini!', style: f(13, FontWeight.w500, abu)),
            ]),
          ),
          IconButton.outlined(onPressed: _panduan, icon: const Icon(Icons.info_outline)),
        ]),
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          decoration: kotak(Colors.white).copyWith(
              gradient: const LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [mawarMuda, Colors.white, hijauMuda])),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
              child: TweenAnimationBuilder<Offset>(
                tween: Tween(end: Offset(_rx, _ry)),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, o, _) => CustomPaint(size: const Size.square(130), painter: Kubus(o.dx, o.dy)),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(onPressed: _kocok, icon: const Icon(Icons.casino), label: const Text('Kocok Dadu')),
            const SizedBox(height: 10),
            Text('Atur filter usia, alergi, GTM, atau stok kulkas di bawah ini',
                textAlign: TextAlign.center, style: f(11.5, FontWeight.w500, abu)),
          ]),
        ),
        _kartu(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _judul(Icons.child_care, 'Filter Usia'),
          Row(children: [
            for (final u in ['6-8', '9-11', '12+'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Center(child: _pil('$u Bulan', _usia == u, () => _ubah(() => _usia = u))),
                ),
              ),
          ]),
          const SizedBox(height: 16),
          _judul(Icons.shield_outlined, 'Alergi / Pantangan'),
          Row(children: [_alg('telur', 'Telur', Icons.egg_outlined), const SizedBox(width: 8), _alg('susu', 'Susu', Icons.local_drink_outlined)]),
          const SizedBox(height: 8),
          Row(children: [_alg('seafood', 'Seafood', Icons.set_meal_outlined), const SizedBox(width: 8), _alg('kacang', 'Kacang/kedelai', Icons.spa_outlined)]),
        ])),
        _kartu(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _judul(Icons.volunteer_activism_outlined, 'Filter Kondisi GTM'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (k, t, i) in _gtmOpsi)
              _pil(t, _gtm == k, () => _ubah(() => _gtm = k), i: i, warna: k == 'all' ? hijau : mawar),
          ]),
        ])),
        _kartu(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _judul(Icons.kitchen, 'Bahan di Kulkas (10 Bahan)', hijau),
            GestureDetector(onTap: () => _ubah(_stok.clear), child: Text('Reset', style: f(11, FontWeight.w600, mawar))),
          ]),
          for (final g in _kelompok.entries) ...[
            Padding(padding: const EdgeInsets.only(top: 8, bottom: 6), child: Text(g.key, style: f(10.5, FontWeight.w700, abu))),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final e in g.value.entries)
                _pil(e.value, _stok.contains(e.key), () => _balik(_stok, e.key), warna: hijau),
            ]),
          ],
        ])),
        if (_hasil != null) _hasilResep(_hasil!),
        if (_sudah && _hasil == null)
          Padding(padding: const EdgeInsets.all(12), child: Text('Belum ada menu yang sesuai.', textAlign: TextAlign.center, style: f(13))),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: kotak(Colors.white),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
                color: hijau,
                padding: const EdgeInsets.all(12),
                child: Text('📖 Panduan & Anjuran Pemberian MPASI', style: f(13, FontWeight.w700, Colors.white))),
            Table(children: [
              _baris(['Usia', 'Tekstur', 'Frekuensi', 'Porsi'], hijauMuda),
              _baris(['6-8 Bln', 'Bubur kental / lumat', '2-3x / hari', '2-3 sdm s/d ½ mangkok']),
              _baris(['9-11 Bln', 'Cincang halus / finger food', '3-4x / hari', '½ s/d ¾ mangkok']),
              _baris(['12-23 Bln', 'Makanan keluarga', '3-4x / hari', '¾ s/d 1 mangkok']),
            ]),
          ]),
        ),
      ]);
}

/// Dadu 3D: tiap sisi diputar lalu digambar kalau menghadap ke depan.
class Kubus extends CustomPainter {
  final double rx, ry;
  Kubus(this.rx, this.ry);

  @override
  void paint(Canvas canvas, Size size) {
    final a = rx * pi / 180, b = ry * pi / 180;
    List<double> putar(List<double> p) {
      final x = p[0] * cos(b) + p[2] * sin(b), z = -p[0] * sin(b) + p[2] * cos(b);
      return [x, p[1] * cos(a) - z * sin(a), p[1] * sin(a) + z * cos(a)];
    }

    // normal, sumbu u, sumbu v, posisi titik
    const sisi = [
      ([0.0, 0.0, 1.0], [1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [4]),
      ([1.0, 0.0, 0.0], [0.0, 0.0, -1.0], [0.0, 1.0, 0.0], [0, 8]),
      ([0.0, 0.0, -1.0], [-1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0, 4, 8]),
      ([-1.0, 0.0, 0.0], [0.0, 0.0, 1.0], [0.0, 1.0, 0.0], [0, 2, 6, 8]),
      ([0.0, -1.0, 0.0], [1.0, 0.0, 0.0], [0.0, 0.0, 1.0], [0, 2, 4, 6, 8]),
      ([0.0, 1.0, 0.0], [1.0, 0.0, 0.0], [0.0, 0.0, -1.0], [0, 2, 3, 5, 6, 8]),
    ];
    final s = size.width * .32;
    for (final (n, u, v, titik) in sisi) {
      if (putar(n)[2] <= 0) continue;
      Offset ke(double i, double j) {
        final p = putar([for (var k = 0; k < 3; k++) n[k] + u[k] * i + v[k] * j]);
        return Offset(size.width / 2 + p[0] * s, size.height / 2 + p[1] * s);
      }

      final muka = Path()..addPolygon([ke(-1, -1), ke(1, -1), ke(1, 1), ke(-1, 1)], true);
      canvas.drawPath(muka, Paint()..color = Color.lerp(const Color(0xFFE8DCDA), Colors.white, putar(n)[2])!);
      canvas.drawPath(muka, Paint()..color = const Color(0xFFD8C8C6)..style = PaintingStyle.stroke..strokeWidth = 2);
      for (final t in titik) {
        canvas.drawCircle(ke((t % 3 - 1) * .55, (t ~/ 3 - 1) * .55), 5.5, Paint()..color = t == 4 ? mawar : hijau);
      }
    }
  }

  @override
  bool shouldRepaint(Kubus lama) => lama.rx != rx || lama.ry != ry;
}
