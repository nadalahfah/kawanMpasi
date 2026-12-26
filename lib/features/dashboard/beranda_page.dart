import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/data.dart';
import '../../core/notifikasi.dart';
import '../../core/tema.dart';

TextStyle f(double s, [FontWeight w = FontWeight.w500, Color c = tinta]) =>
    TextStyle(fontSize: s, fontWeight: w, color: c, height: 1.35);

BoxDecoration kotak(Color warna, [Color tepi = garis, double r = 24]) => BoxDecoration(
  color: warna,
  borderRadius: BorderRadius.circular(r),
  border: Border.all(color: tepi),
  boxShadow: const [BoxShadow(color: Color(0x0D2B2426), blurRadius: 16, offset: Offset(0, 4))],
);

Widget ikon(IconData i, Color warna, Color latarIkon) => Container(
  width: 32,
  height: 32,
  decoration: BoxDecoration(color: latarIkon, borderRadius: BorderRadius.circular(12)),
  child: Icon(i, size: 16, color: warna),
);

class BerandaPage extends StatelessWidget {
  final ValueChanged<int> buka;
  const BerandaPage({super.key, required this.buka});

  Widget _bulat(double ukuran, Color c) =>
      Container(width: ukuran, height: ukuran, decoration: BoxDecoration(color: c, shape: BoxShape.circle));

  String _umur() {
    final now = DateTime.now(), bln = data.umurBulan;
    final ulang = DateTime(data.lahir.year, data.lahir.month + bln, data.lahir.day);
    return '$bln bln ${DateUtils.dateOnly(now).difference(ulang).inDays} hr';
  }

  Widget _stat(int j, IconData i, String label, String satuan) {
    final r = data.riwayat(j);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: kotak(Colors.white.withValues(alpha: .12), Colors.white24, 16).copyWith(boxShadow: []),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(i, size: 12, color: Colors.white70),
            const SizedBox(width: 3),
            Text(label, style: f(10.5, FontWeight.w500, Colors.white70)),
          ]),
          Text('${r.isEmpty ? '-' : r.last.nilai} $satuan', style: f(14, FontWeight.w800, Colors.white)),
        ]),
      ),
    );
  }

  Widget _mini(IconData i, String judulKartu, Jadwal? j, Color warna, Color muda) => Expanded(
    child: GestureDetector(
      onTap: () => buka(3),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: kotak(muda, warna.withValues(alpha: .3)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            ikon(i, warna, Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(judulKartu, style: f(12, FontWeight.w700))),
          ]),
          const SizedBox(height: 10),
          Text(j?.menu ?? 'Belum ada', maxLines: 1, overflow: TextOverflow.ellipsis, style: f(13, FontWeight.w700)),
          const SizedBox(height: 4),
          Row(children: [
            Icon(Icons.schedule, size: 12, color: warna),
            const SizedBox(width: 4),
            Text(j == null ? '-' : '${j.jam} WIB', style: f(11, FontWeight.w600, warna)),
          ]),
        ]),
      ),
    ),
  );

  Widget _grafik(int jenis, String judulGrafik, IconData i, Color warna, Color muda) {
    final r = data.riwayat(jenis);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: kotak(Colors.white),
      child: Column(children: [
        Row(children: [
          ikon(i, warna, muda),
          const SizedBox(width: 8),
          Expanded(child: Text(judulGrafik, style: f(14, FontWeight.w700))),
          GestureDetector(
            onTap: () => buka(1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: kotak(latar, garis, 99),
              child: Text('Riwayat Terakhir ⌄', style: f(10.5, FontWeight.w600, abu)),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        SizedBox(
          height: 175,
          width: double.infinity,
          child: CustomPaint(painter: Grafik(r.sublist(max(0, r.length - 5)), warna, jenis == 0)),
        ),
      ]),
    );
  }

  void _notif(BuildContext context) => showDialog(
    context: context,
    builder: (_) => SimpleDialog(
      title: Text('Notifikasi', style: f(16, FontWeight.w800)),
      children: [
        for (final j in data.pada(DateTime.now()))
          ListTile(title: Text(j.menu, style: f(13, FontWeight.w700)), subtitle: Text('${j.jam} WIB', style: f(12))),
        TextButton(onPressed: Notifikasi.tes, child: Text('Tes notifikasi', style: f(13, FontWeight.w700, hijau))),
      ],
    ),
  );

  Future<void> _konfirmasiKeluar(BuildContext context, String emailAkun) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Keluar dari akun?', style: f(16, FontWeight.w800)),
        content: Text(
          emailAkun.isNotEmpty
              ? 'Kamu akan keluar dari akun $emailAkun di perangkat ini.'
              : 'Kamu akan keluar dari akun ini.',
          style: f(13, FontWeight.w500, abu),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Batal', style: f(13, FontWeight.w700, abu)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: mawar,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;

    try {
      await Supabase.instance.client.auth.signOut();
    } on AuthException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Gagal keluar: ${error.message}'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.error,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Gagal keluar. Coba lagi ya.'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.error,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final rawNama = user?.userMetadata?['nama'];
    final namaAkun = (rawNama is String && rawNama.trim().isNotEmpty) ? rawNama.trim() : 'Ayah/Bunda';
    final emailAkun = user?.email ?? '';

    final hari = data.pada(DateTime.now());
    final mpasi = hari.where((j) => !j.menu.startsWith('Vitamin')).firstOrNull;
    final vitamin = hari.where((j) => j.menu.startsWith('Vitamin')).firstOrNull;

    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 16), children: [
      Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Halo, $namaAkun!', maxLines: 1, overflow: TextOverflow.ellipsis, style: f(22, FontWeight.w800)),
            Text('Semangat hari ini untuk ${data.nama} ♡', style: f(13, FontWeight.w500, abu)),
            if (emailAkun.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.verified_user_outlined, size: 13, color: hijau),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    emailAkun,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: f(11.5, FontWeight.w600, hijau),
                  ),
                ),
              ]),
            ],
          ]),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => _notif(context),
          child: Badge(
            label: Text('${hari.length}'),
            backgroundColor: mawar,
            child: Container(
              width: 44,
              height: 44,
              decoration: kotak(Colors.white, garis, 16),
              child: const Icon(Icons.notifications_none, size: 20),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: 'Keluar akun',
          child: GestureDetector(
            onTap: () => _konfirmasiKeluar(context, emailAkun),
            child: Container(
              width: 44,
              height: 44,
              decoration: kotak(Colors.white, garis, 16),
              child: const Icon(Icons.logout_rounded, size: 20, color: mawar),
            ),
          ),
        ),
      ]),
      const SizedBox(height: 20),
      Container(
        margin: const EdgeInsets.only(bottom: 20),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [hijauTua, hijau, Color(0xFF4A7C6B)]),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x663E6B5C), blurRadius: 20, spreadRadius: -6, offset: Offset(0, 8))],
        ),
        child: Stack(children: [
          Positioned(right: -32, top: -32, child: _bulat(128, mawar.withValues(alpha: .25))),
          Positioned(left: -24, bottom: -40, child: _bulat(96, Colors.white10)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Row(children: [
                const CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(radius: 32, backgroundImage: AssetImage('assets/baby.jpg'))),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(data.nama, style: f(19, FontWeight.w800, Colors.white)),
                    Text(_umur(), style: f(12.5, FontWeight.w500, Colors.white)),
                    Text('Tgl Lahir: ${tgl(data.lahir)}', style: f(11, FontWeight.w500, Colors.white70)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: kotak(Colors.white12, Colors.white30, 99).copyWith(boxShadow: []),
                      child: Text('✓ Profil aktif', style: f(11, FontWeight.w700, Colors.white)),
                    ),
                  ]),
                ),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                _stat(0, Icons.monitor_weight_outlined, 'Berat', 'kg'),
                const SizedBox(width: 10),
                _stat(1, Icons.straighten, 'Tinggi', 'cm'),
                const SizedBox(width: 10),
                _stat(2, Icons.circle_outlined, 'L. Kepala', 'cm'),
              ]),
            ]),
          ),
        ]),
      ),
      Row(children: [
        _mini(Icons.restaurant, 'MPASI Hari Ini', mpasi, hijau, hijauMuda),
        const SizedBox(width: 12),
        _mini(Icons.notifications_active_outlined, 'Pengingat', vitamin, mawar, mawarMuda),
      ]),
      const SizedBox(height: 16),
      _grafik(0, 'Grafik Berat Badan', Icons.trending_up, hijau, hijauMuda),
      _grafik(1, 'Grafik Tinggi Badan', Icons.bar_chart, mawar, mawarMuda),
    ]);
  }
}

class Grafik extends CustomPainter {
  final List<Ukur> d;
  final Color warna;
  final bool garisKurva;
  Grafik(this.d, this.warna, this.garisKurva);

  void _teks(Canvas c, String t, Offset o) {
    final p = TextPainter(text: TextSpan(text: t, style: f(10, FontWeight.w600, abu)), textDirection: TextDirection.ltr)
      ..layout();
    p.paint(c, o - Offset(p.width / 2, p.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (d.isEmpty) return;
    final v = d.map((u) => u.nilai).toList();
    final bawah = v.reduce(min) - (garisKurva ? .7 : 4), atas = v.reduce(max) + (garisKurva ? .7 : 3.5);
    const kiri = 30.0;
    final tinggi = size.height - 22, lebar = (size.width - kiri) / d.length;
    double y(double n) => 6 + (tinggi - 6) * (1 - (n - bawah) / (atas - bawah));
    for (var i = 0; i <= 4; i++) {
      final n = bawah + (atas - bawah) * i / 4;
      canvas.drawLine(Offset(kiri, y(n)), Offset(size.width, y(n)), Paint()..color = garis);
      _teks(canvas, n.toStringAsFixed(1), Offset(12, y(n)));
    }
    final titik = [for (var i = 0; i < d.length; i++) Offset(kiri + lebar * (i + .5), y(d[i].nilai))];
    for (var i = 0; i < d.length; i++) {
      _teks(canvas, tgl(d[i].tanggal).split(' ')[1], Offset(titik[i].dx, size.height - 8));
      if (!garisKurva) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTRB(titik[i].dx - lebar * .26, titik[i].dy, titik[i].dx + lebar * .26, tinggi),
                const Radius.circular(10)),
            Paint()..color = warna);
      }
    }
    if (!garisKurva) return;
    final jalur = Path()..moveTo(titik.first.dx, titik.first.dy);
    for (var i = 1; i < titik.length; i++) {
      final a = titik[i - 1], b = titik[i], t = (a.dx + b.dx) / 2;
      jalur.cubicTo(t, a.dy, t, b.dy, b.dx, b.dy);
    }
    final isi = Path.from(jalur)
      ..lineTo(titik.last.dx, tinggi)
      ..lineTo(titik.first.dx, tinggi)
      ..close();
    canvas.drawPath(isi, Paint()..color = warna.withValues(alpha: .12));
    canvas.drawPath(jalur, Paint()..color = warna..style = PaintingStyle.stroke..strokeWidth = 3);
    for (final p in titik) {
      canvas.drawCircle(p, 5, Paint()..color = Colors.white);
      canvas.drawCircle(p, 5, Paint()..color = warna..style = PaintingStyle.stroke..strokeWidth = 2.5);
    }
  }

  @override
  bool shouldRepaint(Grafik lama) => true;
}