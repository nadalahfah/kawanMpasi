import 'resep_data.dart';
export 'resep_data.dart';

/// Forward chaining: fakta input -> aturan wajib -> aturan preferensi.
List<Resep> cariMenu(String usia, Set<String> alergi, String gtm, Set<String> stok) {
  // Wajib (hard constraint): usia dan alergi.
  final lolos = resepList
      .where((r) => r.usia.contains(usia) && r.alergen.intersection(alergi).isEmpty)
      .toList();
  if (lolos.isEmpty) return [];
  // Preferensi (soft constraint): GTM dan bahan di kulkas.
  int skor(Resep r) => r.bahan.intersection(stok).length + (r.gtm.contains(gtm) ? 3 : 0);
  final maks = lolos.map(skor).reduce((a, b) => a > b ? a : b);
  return lolos.where((r) => skor(r) == maks).toList();
}
