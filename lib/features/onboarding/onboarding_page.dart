import 'package:flutter/material.dart';
import '../../core/auth_service.dart';
import '../../core/data.dart';
import '../../core/tema.dart';
import '../../main.dart' show Utama;
import '../dashboard/beranda_page.dart' show f, kotak;

class OnboardingResult {
  final String nama;
  final DateTime lahir;
  final Set<String> alergi;

  const OnboardingResult({
    required this.nama,
    required this.lahir,
    required this.alergi,
  });
}

class _UsiaPreset {
  final String key;
  final String label;
  final String desc;
  final int bulanLalu;

  const _UsiaPreset(this.key, this.label, this.desc, this.bulanLalu);
}

class _AlergiOpsi {
  final String key;
  final String label;
  final String desc;
  final IconData ikon;

  const _AlergiOpsi(this.key, this.label, this.desc, this.ikon);
}

const _usiaPresets = [
  _UsiaPreset('6-8', '6–8 Bulan', 'Bubur kental atau lumat', 7),
  _UsiaPreset('9-11', '9–11 Bulan', 'Cincang halus atau finger food', 10),
  _UsiaPreset('12+', '12+ Bulan', 'Makanan keluarga', 14),
];

const _alergiOpsi = [
  _AlergiOpsi('telur', 'Telur', 'Putih atau kuning telur', Icons.egg_outlined),
  _AlergiOpsi('susu', 'Susu', 'Susu sapi & olahannya', Icons.local_drink_outlined),
  _AlergiOpsi('seafood', 'Seafood', 'Ikan, udang, kerang', Icons.set_meal_outlined),
  _AlergiOpsi('kacang', 'Kacang / kedelai', 'Tahu, tempe, kacang', Icons.spa_outlined),
];

DateTime _tanggalDariBulanLalu(int bulanLalu) {
  final now = DateTime.now();
  return DateTime(now.year, now.month - bulanLalu, 15);
}

class OnboardingPage extends StatefulWidget {
  final String namaAkun;
  final String? initialNama;
  final DateTime? initialLahir;
  final Set<String>? initialAlergi;
  final ValueChanged<OnboardingResult> onSelesai;

  const OnboardingPage({
    super.key,
    required this.namaAkun,
    this.initialNama,
    this.initialLahir,
    this.initialAlergi,
    required this.onSelesai,
  });

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int _langkah = 1;
  late final TextEditingController _namaController;
  String? _namaError;

  bool _modeRentang = false;
  late DateTime _lahir;
  String _presetAktif = '9-11';

  late final Set<String> _alergi;
  late bool _tidakAdaAlergi;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.initialNama ?? '');
    _lahir = widget.initialLahir ?? _tanggalDariBulanLalu(9);
    _alergi = Set<String>.from(widget.initialAlergi ?? const <String>{});
    _tidakAdaAlergi = _alergi.isEmpty;
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  int get _umurBulan {
    final now = DateTime.now();
    final b = (now.year - _lahir.year) * 12 + now.month - _lahir.month;
    final hasil = now.day < _lahir.day ? b - 1 : b;
    return hasil < 0 ? 0 : hasil;
  }

  void _lanjutDariLangkah1() {
    final teks = _namaController.text.trim();
    if (teks.isEmpty) {
      setState(() => _namaError = 'Isi nama panggilan si kecil dulu ya.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _namaError = null;
      _langkah = 2;
    });
  }

  void _pilihPreset(_UsiaPreset preset) {
    setState(() {
      _presetAktif = preset.key;
      _lahir = _tanggalDariBulanLalu(preset.bulanLalu);
    });
  }

  void _toggleAlergi(String key) {
    setState(() {
      _tidakAdaAlergi = false;
      if (_alergi.contains(key)) {
        _alergi.remove(key);
      } else {
        _alergi.add(key);
      }
      if (_alergi.isEmpty) _tidakAdaAlergi = true;
    });
  }

  void _pilihTidakAdaAlergi() {
    setState(() {
      _alergi.clear();
      _tidakAdaAlergi = true;
    });
  }

  void _selesai() {
    final namaFinal = _namaController.text.trim();
    widget.onSelesai(
      OnboardingResult(
        nama: namaFinal.isEmpty ? 'Si Kecil' : namaFinal,
        lahir: _lahir,
        alergi: _tidakAdaAlergi ? <String>{} : Set<String>.from(_alergi),
      ),
    );
  }

  Widget _ikonHeader(IconData i, Color warna, Color latarIkon) => Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: latarIkon,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(i, size: 24, color: warna),
      );

  Widget _langkahSatu() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _ikonHeader(Icons.child_care_rounded, hijau, hijauMuda),
          ),
          const SizedBox(height: 16),
          Text('Siapa nama si kecil?', style: f(22, FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            'Supaya KawanMPASI bisa menyapa dan menyiapkan catatan tumbuh kembangnya dengan lebih personal.',
            style: f(13.5, FontWeight.w400, abu),
          ),
          const SizedBox(height: 22),
          Text('Nama lengkap atau panggilan', style: f(12, FontWeight.w700)),
          const SizedBox(height: 6),
          TextField(
            controller: _namaController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => _lanjutDariLangkah1(),
            onChanged: (_) {
              if (_namaError != null) setState(() => _namaError = null);
            },
            style: f(15, FontWeight.w600),
            decoration: InputDecoration(
              hintText: 'Contoh: Siti Aisyah',
              hintStyle: f(14, FontWeight.w400, abu.withValues(alpha: .7)),
              errorText: _namaError,
              filled: true,
              fillColor: latar,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: garis),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: hijau, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Colors.red),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Colors.red, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: hijau,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _lanjutDariLangkah1,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lanjut', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ],
      );

  Widget _langkahDua() {
    final namaTampil = _namaController.text.trim().isEmpty ? 'si kecil' : _namaController.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _ikonHeader(Icons.calendar_today_rounded, mawar, mawarMuda),
        ),
        const SizedBox(height: 16),
        Text('Berapa usia $namaTampil?', style: f(22, FontWeight.w800)),
        const SizedBox(height: 6),
        Text(
          'Pilih tanggal lahir atau rentang usia agar tekstur dan ide menu MPASI langsung menyesuaikan.',
          style: f(13.5, FontWeight.w400, abu),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: latar,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _modeRentang = false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: !_modeRentang ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Tanggal Lahir',
                      textAlign: TextAlign.center,
                      style: f(12, FontWeight.w700, !_modeRentang ? hijau : abu),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _modeRentang = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: _modeRentang ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Pilih Rentang Usia',
                      textAlign: TextAlign.center,
                      style: f(12, FontWeight.w700, _modeRentang ? hijau : abu),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!_modeRentang) ...[
          Text('Tanggal lahir', style: f(12, FontWeight.w700)),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _lahir,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (d != null) setState(() => _lahir = d);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: kotak(latar, garis, 16).copyWith(boxShadow: []),
              child: Row(
                children: [
                  Expanded(child: Text(tgl(_lahir), style: f(15, FontWeight.w600))),
                  const Icon(Icons.date_range_outlined, size: 18, color: abu),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: kotak(mawarMuda, mawar.withValues(alpha: .25), 16).copyWith(boxShadow: []),
            child: RichText(
              text: TextSpan(
                style: f(13, FontWeight.w600),
                children: [
                  const TextSpan(text: 'Perkiraan usia saat ini: '),
                  TextSpan(text: '$_umurBulan bulan', style: f(13, FontWeight.w800, mawar)),
                ],
              ),
            ),
          ),
        ] else ...[
          for (final preset in _usiaPresets) ...[
            GestureDetector(
              onTap: () => _pilihPreset(preset),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: kotak(
                  _presetAktif == preset.key ? mawarMuda : latar,
                  _presetAktif == preset.key ? mawar : garis,
                  16,
                ).copyWith(boxShadow: []),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            preset.label,
                            style: f(
                              14,
                              FontWeight.w800,
                              _presetAktif == preset.key ? mawar : tinta,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(preset.desc, style: f(12, FontWeight.w500, abu)),
                        ],
                      ),
                    ),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _presetAktif == preset.key ? mawar : Colors.white,
                        border: Border.all(
                          color: _presetAktif == preset.key ? mawar : garis,
                        ),
                      ),
                      child: _presetAktif == preset.key
                          ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: hijau,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => setState(() => _langkah = 3),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Lanjut', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tileAlergi(_AlergiOpsi opsi) {
    final aktif = _alergi.contains(opsi.key);
    return Expanded(
      child: GestureDetector(
        onTap: () => _toggleAlergi(opsi.key),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: kotak(
            aktif ? mawarMuda : latar,
            aktif ? mawar : garis,
            16,
          ).copyWith(boxShadow: []),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(opsi.ikon, size: 18, color: aktif ? mawar : abu),
                  ),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: aktif ? mawar : Colors.white,
                      border: Border.all(color: aktif ? mawar : garis),
                    ),
                    child: aktif
                        ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(opsi.label, style: f(13, FontWeight.w800, aktif ? mawar : tinta)),
              const SizedBox(height: 2),
              Text(opsi.desc, style: f(11, FontWeight.w400, abu)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _langkahTiga() {
    final namaTampil = _namaController.text.trim().isEmpty ? 'si kecil' : _namaController.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _ikonHeader(Icons.verified_user_outlined, hijau, hijauMuda),
        ),
        const SizedBox(height: 16),
        Text('Apakah $namaTampil punya alergi?', style: f(22, FontWeight.w800)),
        const SizedBox(height: 6),
        Text(
          'Pilih satu atau lebih jika ada. Dadu MPASI akan otomatis menyaring menu agar tetap aman.',
          style: f(13.5, FontWeight.w400, abu),
        ),
        const SizedBox(height: 18),
        Row(children: [_tileAlergi(_alergiOpsi[0]), const SizedBox(width: 10), _tileAlergi(_alergiOpsi[1])]),
        const SizedBox(height: 10),
        Row(children: [_tileAlergi(_alergiOpsi[2]), const SizedBox(width: 10), _tileAlergi(_alergiOpsi[3])]),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _pilihTidakAdaAlergi,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: kotak(
              _tidakAdaAlergi ? hijauMuda : latar,
              _tidakAdaAlergi ? hijau : garis,
              16,
            ).copyWith(boxShadow: []),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tidak ada alergi',
                  style: f(13, FontWeight.w700, _tidakAdaAlergi ? hijau : tinta),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _tidakAdaAlergi ? hijau : Colors.white,
                    border: Border.all(color: _tidakAdaAlergi ? hijau : garis),
                  ),
                  child: _tidakAdaAlergi
                      ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: hijau,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: _selesai,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 16),
              SizedBox(width: 8),
              Text(
                'Mulai Gunakan KawanMPASI',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final progres = _langkah / 3;

    return Scaffold(
      backgroundColor: latar,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (_langkah > 1)
                        GestureDetector(
                          onTap: () => setState(() => _langkah -= 1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.arrow_back_rounded, size: 16, color: abu),
                                const SizedBox(width: 4),
                                Text('Kembali', style: f(12, FontWeight.w700, abu)),
                              ],
                            ),
                          ),
                        )
                      else
                        Text('Halo, ${widget.namaAkun}!', style: f(12, FontWeight.w600, abu)),
                      Row(
                        children: [
                          Text('Langkah $_langkah dari 3', style: f(12, FontWeight.w600, abu)),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: AuthService.keluar,
                            child: Text('Keluar', style: f(12, FontWeight.w600, hijau)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progres,
                      minHeight: 6,
                      backgroundColor: garis,
                      valueColor: const AlwaysStoppedAnimation<Color>(hijau),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: kotak(Colors.white),
                    child: switch (_langkah) {
                      1 => _langkahSatu(),
                      2 => _langkahDua(),
                      _ => _langkahTiga(),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Menampilkan onboarding kalau akun belum punya data anak.
class CekAnak extends StatefulWidget {
  const CekAnak({super.key});

  @override
  State<CekAnak> createState() => _CekAnakState();
}

class _CekAnakState extends State<CekAnak> {
  late Future<bool> _muat = data.muat();
  bool _proses = false;

  Future<void> _simpan(OnboardingResult hasil) async {
    if (_proses) return;
    setState(() => _proses = true);
    try {
      await data.simpanAnak(hasil.nama, hasil.lahir, hasil.alergi);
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
          return Stack(children: [
            OnboardingPage(namaAkun: AuthService.namaPanggilan, onSelesai: _simpan),
            if (_proses) ...const [
              ModalBarrier(dismissible: false, color: Color(0x33000000)),
              Center(child: CircularProgressIndicator()),
            ],
          ]);
        },
      );
}
