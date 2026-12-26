import 'package:flutter/material.dart';
import '../../core/data.dart';
import '../../core/tema.dart';
import '../dashboard/beranda_page.dart' show f, kotak, ikon;

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _nama = TextEditingController(text: data.nama);
  DateTime _lahir = data.lahir;
  int _tab = 0;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  void _toast(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Widget _kartu(Widget isi) => Container(
      margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(16), decoration: kotak(Colors.white), child: isi);

  InputDecoration get _isian => InputDecoration(
        filled: true,
        fillColor: latar,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: garis)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: hijau)),
      );

  Future<void> _tambah(int j) async {
    var teks = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Tambah ${jenisUkur[j]}', style: f(16, FontWeight.w800)),
        content: TextField(
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _isian,
            onChanged: (v) => teks = v),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final v = double.tryParse(teks.replaceAll(',', '.'));
    // Batas wajar untuk mencegah salah ketik, bukan penilaian gizi.
    final (min, maks) = const [(1, 30), (30, 130), (25, 60)][j];
    if (v == null || v < min || v > maks) {
      return _toast('${jenisUkur[j]} harus antara $min dan $maks ${j == 0 ? 'kg' : 'cm'}');
    }
    data.ubah(() => data.ukur.add(Ukur(j, DateTime.now(), v)));
  }

  Widget _ukuran(int j, IconData i, String label, Color warna, Color muda) {
    final r = data.riwayat(j);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: kotak(muda, warna.withValues(alpha: .3), 16),
        child: Column(children: [
          ikon(i, warna, Colors.white),
          const SizedBox(height: 6),
          Text(label, style: f(11, FontWeight.w600, abu)),
          Text('${r.isEmpty ? '-' : r.last.nilai} ${j == 0 ? 'kg' : 'cm'}', style: f(15, FontWeight.w800)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _tambah(j),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: kotak(Colors.white, warna.withValues(alpha: .3), 12).copyWith(boxShadow: []),
              child: Text('+ Tambah Data', textAlign: TextAlign.center, style: f(10, FontWeight.w700, warna)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _baris(List<Ukur> r, int i) {
    final beda = i == 0 ? 0.0 : r[i].nilai - r[i - 1].nilai;
    final naik = beda >= 0, satuan = _tab == 0 ? 'kg' : 'cm';
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(14, 4, 0, 4),
      decoration: kotak(latar, garis, 16).copyWith(boxShadow: []),
      child: Row(children: [
        Expanded(child: Text(tgl(r[i].tanggal), style: f(12.5, FontWeight.w700))),
        Text('${r[i].nilai} $satuan', style: f(13, FontWeight.w800)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: naik ? hijauMuda : mawarMuda, borderRadius: BorderRadius.circular(99)),
          child: Text('${naik ? '+' : ''}${beda.toStringAsFixed(1)}', style: f(10, FontWeight.w700, naik ? hijau : mawar)),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, size: 18, color: abu),
          onPressed: () => r.length <= 1 ? _toast('Minimal simpan 1 data riwayat') : data.ubah(() => data.ukur.remove(r[i])),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = data.riwayat(_tab);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 16), children: [
      Text('Profil & Tumbuh Kembang', style: f(21, FontWeight.w800)),
      Text('Kelola data dan pantau riwayat pertumbuhan si Kecil', style: f(13, FontWeight.w500, abu)),
      const SizedBox(height: 20),
      _kartu(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Center(child: CircleAvatar(radius: 48, backgroundImage: AssetImage('assets/baby.jpg'))),
        TextButton.icon(
          onPressed: () => _toast('Unggah foto belum tersedia'),
          icon: const Icon(Icons.photo_camera_outlined, size: 16),
          label: Text('Ubah Foto Profil', style: f(12, FontWeight.w600, hijau)),
        ),
        Text('Nama Si Kecil', style: f(12, FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(controller: _nama, style: f(13.5, FontWeight.w600), decoration: _isian),
        const SizedBox(height: 14),
        Text('Tanggal Lahir', style: f(12, FontWeight.w700)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            final d = await showDatePicker(
                context: context, initialDate: _lahir, firstDate: DateTime(2020), lastDate: DateTime.now());
            if (d != null) setState(() => _lahir = d);
          },
          child: InputDecorator(decoration: _isian, child: Text(tgl(_lahir), style: f(13.5, FontWeight.w600))),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: kotak(mawarMuda, mawar.withValues(alpha: .3), 16).copyWith(boxShadow: []),
          child: Text('👶 Umur Si Kecil Saat Ini: ${data.umurBulan} Bulan', style: f(12, FontWeight.w600)),
        ),
      ])),
      Row(children: [
        _ukuran(0, Icons.monitor_weight_outlined, 'Berat Badan', hijau, hijauMuda),
        const SizedBox(width: 10),
        _ukuran(1, Icons.straighten, 'Tinggi Badan', mawar, mawarMuda),
        const SizedBox(width: 10),
        _ukuran(2, Icons.circle_outlined, 'L. Kepala', abu, Colors.white),
      ]),
      const SizedBox(height: 16),
      _kartu(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Riwayat Pengukuran', style: f(15, FontWeight.w800)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            for (final (i, t) in ['Berat Badan', 'Tinggi Badan', 'Lingkar Kepala'].indexed)
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _tab = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                        color: _tab == i ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                    child: Text(t,
                        textAlign: TextAlign.center, style: f(11, FontWeight.w700, _tab == i ? hijau : abu)),
                  ),
                ),
              ),
          ]),
        ),
        for (var i = 0; i < r.length; i++) _baris(r, i),
      ])),
      FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: hijau),
        icon: const Icon(Icons.save_outlined, size: 16),
        label: const Text('Simpan Perubahan'),
        onPressed: () {
          if (_nama.text.trim().length < 2) return _toast('Nama minimal 2 huruf');
          data.ubah(() {
            data.nama = _nama.text.trim();
            data.lahir = _lahir;
          });
          _toast('Profil berhasil diperbarui');
        },
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), side: const BorderSide(color: mawar, width: 2)),
        icon: const Icon(Icons.restart_alt, size: 16),
        label: const Text('Reset'),
        // Membatalkan isian yang belum disimpan.
        onPressed: () => setState(() {
          _nama.text = data.nama;
          _lahir = data.lahir;
        }),
      ),
    ]);
  }
}
