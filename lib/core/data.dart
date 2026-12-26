import 'package:flutter/material.dart';

// Data sementara (hilang saat app ditutup). Nanti diganti Supabase.
const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
String tgl(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';
const jenisUkur = ['Berat (kg)', 'Tinggi (cm)', 'L. kepala (cm)'];

class Ukur {
  final int jenis;
  final DateTime tanggal;
  final double nilai;
  Ukur(this.jenis, this.tanggal, this.nilai);
}

class Jadwal {
  final DateTime tanggal;
  final String jam, menu, kat, resep;
  bool selesai = false;
  Jadwal(this.tanggal, this.jam, this.menu, {this.kat = 'MPASI', this.resep = ''});
}

class AppData extends ChangeNotifier {
  String nama = 'Siti Aisyah';
  DateTime lahir = DateTime(2025, 11, 10);
  final alergi = <String>{};
  final _onboardedUsers = <String>{};
  // Data contoh mengikuti desain.
  final ukur = <Ukur>[
    for (final (i, v) in [6.2, 6.6, 7.1, 7.5, 7.8].indexed) Ukur(0, DateTime(2026, 8 + i, 18), v),
    for (final (i, v) in [60.0, 62.5, 65.0, 67.2, 69.5].indexed) Ukur(1, DateTime(2026, 8 + i, 18), v),
    for (final (i, v) in [40.5, 41.5, 42.4, 43.2, 44.0].indexed) Ukur(2, DateTime(2026, 8 + i, 18), v),
  ];
  final jadwal = <Jadwal>[
    Jadwal(DateTime.now(), '08.00', 'Bubur Ayam Wortel', kat: 'MPASI Pagi', resep: 'Masak beras dengan kaldu ayam hingga lembek, masukkan ayam cincang dan wortel parut.'),
    Jadwal(DateTime.now(), '10.00', 'Vitamin D', kat: 'Vitamin', resep: 'Berikan sesuai anjuran dokter anak.'),
    Jadwal(DateTime.now(), '12.00', 'Buah Alpukat', kat: 'Snack Siang', resep: 'Lumatkan alpukat matang dengan garpu.'),
    Jadwal(DateTime.now(), '17.00', 'Sup Tahu Brokoli', kat: 'MPASI Malam', resep: 'Rebus tahu dan brokoli cincang dalam kaldu ayam selama 10 menit.'),
  ];

  bool sudahOnboarding(String userId) => _onboardedUsers.contains(userId);

  void selesaikanOnboarding(String userId, {required String namaAnak, required DateTime tglLahir, required Set<String> daftarAlergi}) {
    nama = namaAnak;
    lahir = tglLahir;
    alergi.clear();
    alergi.addAll(daftarAlergi);
    _onboardedUsers.add(userId);
    notifyListeners();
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
