import 'dart:convert';
import 'package:http/http.dart' as http;

/// Info gizi per 100 g dari USDA FoodData Central (public API).
class Gizi {
  final String bahan, sumber;
  final num? energi, protein, besi;
  const Gizi(this.bahan, this.sumber, this.energi, this.protein, this.besi);
}

// Diisi lewat --dart-define-from-file=gizi.env (file ini tidak di-commit).
const _key = String.fromEnvironment('USDA_API_KEY');

const _kataCari = {
  'beras': 'rice white medium-grain cooked',
  'ayam': 'chicken breast cooked roasted',
  'wortel': 'carrots raw',
  'kentang': 'potatoes boiled without skin',
  'labu': 'pumpkin raw',
  'tomat': 'tomatoes red ripe raw',
  'ikan': 'fish salmon cooked',
  'bayam': 'spinach raw',
  'tahu': 'tofu raw firm',
  'telur': 'egg whole hard-boiled',
  'tempe': 'tempeh',
};

final _simpanan = <String, Gizi>{};

Future<Gizi> _satu(String bahan) async {
  final ada = _simpanan[bahan];
  if (ada != null) return ada;
  final url = Uri.https('api.nal.usda.gov', '/fdc/v1/foods/search', {
    'api_key': _key,
    'query': _kataCari[bahan] ?? bahan,
    'dataType': 'SR Legacy',
    'requireAllWords': 'true',
    'pageSize': '1',
  });
  final res = await http.get(url).timeout(const Duration(seconds: 15));
  if (res.statusCode != 200) throw Exception('Server USDA menolak (${res.statusCode}).');
  final daftar = (jsonDecode(res.body)['foods'] as List?) ?? [];
  if (daftar.isEmpty) return Gizi(bahan, 'Data tidak ditemukan', null, null, null);
  final makanan = daftar.first;
  num? nilai(String nomor) {
    for (final n in makanan['foodNutrients'] as List) {
      if (n['nutrientNumber'] == nomor) return n['value'] as num?;
    }
    return null;
  }

  // 208 = energi (kkal), 203 = protein (g), 303 = zat besi (mg).
  return _simpanan[bahan] = Gizi(bahan, makanan['description'], nilai('208'), nilai('203'), nilai('303'));
}

Future<List<Gizi>> ambilGizi(Iterable<String> bahan) {
  if (_key.isEmpty) return Future.error(Exception('API key USDA belum diisi.'));
  return Future.wait(bahan.map(_satu));
}
