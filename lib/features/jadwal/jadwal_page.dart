import 'package:flutter/material.dart';
import '../../core/data.dart';
import '../../core/tema.dart';
import '../dadu_mpasi/dadu_engine.dart' show resepList;
import '../dashboard/beranda_page.dart' show f, kotak, ikon;

const _hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  DateTime _pilih = DateUtils.dateOnly(DateTime.now());
  Jadwal? _buka;

  /// Form untuk menambah (lama == null) atau mengubah agenda.
  Future<void> _form([Jadwal? lama]) async {
    final tanggal = lama?.tanggal ?? _pilih;
    var kat = lama?.kat ?? '', menu = lama?.menu ?? '', jam = lama?.jam ?? '08.00', resep = lama?.resep ?? '';
    final kunci = GlobalKey<FormState>();
    Widget isian(String label, String awal, ValueChanged<String> ubah, {int maks = 60, FormFieldValidator<String>? cek}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextFormField(
              initialValue: awal,
              onChanged: ubah,
              validator: cek,
              maxLength: maks,
              decoration: InputDecoration(
                  labelText: label,
                  counterText: '',
                  errorMaxLines: 2,
                  filled: true,
                  fillColor: latar,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        );
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: Text('${lama == null ? 'Tambah' : 'Ubah'} Agenda\n${tgl(tanggal)}', style: f(16, FontWeight.w800)),
        content: Form(
          key: kunci,
          child: Column(children: [
            isian('Kategori (misal: MPASI Pagi)', kat, (v) => kat = v, maks: 30),
            isian('Nama Menu', menu, (v) => menu = v,
                cek: (v) => (v ?? '').trim().length < 2 ? 'Nama menu minimal 2 huruf' : null),
            isian('Jam (08.00)', jam, (v) => jam = v,
                maks: 5,
                cek: (v) => RegExp(r'^([01]?\d|2[0-3])[.:][0-5]\d$').hasMatch((v ?? '').trim())
                    ? null
                    : 'Format jam 00.00 sampai 23.59'),
            isian('Cara Pembuatan / Resep', resep, (v) => resep = v, maks: 500),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(
              onPressed: () {
                if (kunci.currentState!.validate()) Navigator.pop(c, true);
              },
              child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true) return;
    final kategori = kat.trim().isEmpty ? 'MPASI' : kat.trim();
    final bagian = jam.trim().split(RegExp(r'[.:]'));
    final waktu = '${bagian[0].padLeft(2, '0')}.${bagian[1]}';
    data.ubah(() {
      if (lama == null) {
        data.jadwal.add(Jadwal(tanggal, waktu, menu.trim(), kat: kategori, resep: resep.trim()));
      } else {
        lama
          ..jam = waktu
          ..menu = menu.trim()
          ..kat = kategori
          ..resep = resep.trim()
          ..diubah = true;
      }
    });
  }

  Widget _agenda(Jadwal j) {
    final catatan = j.resep.isNotEmpty
        ? j.resep
        : resepList.where((r) => r.nama == j.menu).firstOrNull?.cara ?? '-';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: kotak(Colors.white),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          ikon(j.kat == 'Vitamin' ? Icons.water_drop_outlined : Icons.restaurant, j.selesai ? hijau : mawar,
              j.selesai ? hijauMuda : mawarMuda),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _buka = _buka == j ? null : j),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${j.jam}  ${j.kat}',
                    style: f(12.5, FontWeight.w800)
                        .copyWith(decoration: j.selesai ? TextDecoration.lineThrough : null)),
                Text(j.menu, style: f(12, FontWeight.w500, abu)),
              ]),
            ),
          ),
          IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(j.selesai ? Icons.check_circle : Icons.circle_outlined, color: j.selesai ? hijau : abu),
              onPressed: () => data.ubah(() => j.selesai = !j.selesai)),
          IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Ubah',
              icon: const Icon(Icons.edit_outlined, size: 18, color: abu),
              onPressed: () => _form(j)),
          IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.delete_outline, size: 18, color: abu),
              onPressed: () => data.ubah(() => data.jadwal.remove(j))),
        ]),
        if (_buka == j)
          Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('Resep / Catatan: $catatan', style: f(12, FontWeight.w500, abu))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final agenda = data.pada(_pilih);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 16), children: [
      Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Jadwal & Agenda', style: f(22, FontWeight.w800)),
            Text('Jangan lewatkan momen pentingnya', style: f(13, FontWeight.w500, abu)),
          ]),
        ),
        FilledButton.icon(onPressed: () => _form(), icon: const Icon(Icons.add, size: 16), label: const Text('Tambah')),
      ]),
      const SizedBox(height: 20),
      Row(children: [
        for (final d in [for (var i = -1; i < 5; i++) DateTime(now.year, now.month, now.day + i)])
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _pilih = d),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: kotak(_pilih == d ? mawar : Colors.white, _pilih == d ? mawar : garis, 16),
                child: Column(children: [
                  Text(_hari[d.weekday - 1], style: f(10.5, FontWeight.w600, _pilih == d ? Colors.white : abu)),
                  Text('${d.day}', style: f(15, FontWeight.w800, _pilih == d ? Colors.white : tinta)),
                ]),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 20),
      Row(children: [
        Expanded(
            child: Text('${DateUtils.isSameDay(_pilih, now) ? 'Hari Ini' : 'Agenda'}, ${tgl(_pilih)}',
                style: f(15, FontWeight.w800))),
        Text('${agenda.length} Agenda', style: f(11.5, FontWeight.w600, hijau)),
      ]),
      const SizedBox(height: 12),
      for (final j in agenda) _agenda(j),
      if (agenda.isEmpty)
        Text('Belum ada agenda. Tekan + Tambah atau simpan dari Dadu MPASI.', textAlign: TextAlign.center, style: f(13)),
    ]);
  }
}
