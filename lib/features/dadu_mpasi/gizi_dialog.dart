import 'package:flutter/material.dart';
import '../../core/gizi_service.dart';
import '../../core/tema.dart';
import '../dashboard/beranda_page.dart' show f;
import 'resep_data.dart';

void bukaGizi(BuildContext context, Resep resep) {
  // Kunci 'labu' juga dipakai untuk tomat di data resep.
  final teks = resep.bahanTeks.toLowerCase();
  final bahan = {
    for (final b in resep.bahan)
      if (b != 'labu') b,
    if (teks.contains('labu')) 'labu',
    if (teks.contains('tomat')) 'tomat',
  };
  final muat = ambilGizi(bahan);
  String angka(num? n) => n?.toString() ?? '-';

  showDialog(
    context: context,
    builder: (c) => AlertDialog(
      scrollable: true,
      title: Text('Gizi Bahan per 100 g', style: f(16, FontWeight.w800)),
      content: FutureBuilder(
        future: muat,
        builder: (_, s) {
          if (s.hasError) {
            return Text('Gagal memuat info gizi. Cek internet dan API key.\n${_pesan(s.error!)}', style: f(12));
          }
          if (!s.hasData) {
            return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final g in s.data!) ...[
              Text(g.bahan.toUpperCase(), style: f(12, FontWeight.w800, hijau)),
              Text('Energi ${angka(g.energi)} kkal · Protein ${angka(g.protein)} g · Zat besi ${angka(g.besi)} mg',
                  style: f(12)),
              Text(g.sumber, style: f(10, FontWeight.w500, abu)),
              const SizedBox(height: 10),
            ],
            Text('Sumber: USDA FoodData Central. Angka per 100 g bahan, bukan per porsi resep.',
                style: f(10, FontWeight.w500, abu)),
          ]);
        },
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tutup'))],
    ),
  );
}

// Pesan error jaringan bisa memuat URL berisi API key, jadi tidak ditampilkan mentah.
String _pesan(Object e) {
  final t = e.toString();
  return t.contains('api_key') ? '' : t.replaceFirst('Exception: ', '');
}
