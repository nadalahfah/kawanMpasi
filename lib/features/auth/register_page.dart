import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/tema.dart';

class RegisterPage extends StatefulWidget {
  final VoidCallback? onMasukTap;

  const RegisterPage({super.key, this.onMasukTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _sandiController = TextEditingController();
  final _konfirmasiSandiController = TextEditingController();
  bool _sembunyikanSandi = true;
  bool _sembunyikanKonfirmasi = true;
  bool _memuat = false;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _sandiController.dispose();
    _konfirmasiSandiController.dispose();
    super.dispose();
  }

  String? _validasiNama(String? nilai) {
    final nama = (nilai ?? '').trim();
    if (nama.isEmpty) {
      return 'Nama belum diisi ya, Ayah/Bunda.';
    }
    if (nama.length < 2) {
      return 'Nama minimal 2 karakter ya.';
    }
    return null;
  }

  String? _validasiEmail(String? nilai) {
    final email = (nilai ?? '').trim();
    if (email.isEmpty) {
      return 'Email belum diisi ya, Ayah/Bunda.';
    }
    final polaEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!polaEmail.hasMatch(email)) {
      return 'Format email belum sesuai, contoh: nama@email.com';
    }
    return null;
  }

  String? _validasiSandi(String? nilai) {
    final sandi = nilai ?? '';
    if (sandi.isEmpty) {
      return 'Kata sandi belum diisi ya.';
    }
    if (sandi.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }

  String? _validasiKonfirmasi(String? nilai) {
    final konfirmasi = nilai ?? '';
    if (konfirmasi.isEmpty) {
      return 'Ulangi kata sandi dulu ya.';
    }
    if (konfirmasi != _sandiController.text) {
      return 'Kata sandinya belum sama, coba cek lagi ya.';
    }
    return null;
  }

  void _tampilkanPesan(String pesan, {bool isError = false}) {
    final warnaLatar =
    isError ? Theme.of(context).colorScheme.error : hijauTua;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          behavior: SnackBarBehavior.floating,
          backgroundColor: warnaLatar,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  String _pesanErrorAuth(AuthException error) {
    return switch (error.code) {
      'user_already_exists' =>
      'Email ini sudah terdaftar. Coba masuk saja ya.',
      'weak_password' =>
      'Kata sandi ditolak aturan keamanan. Coba pakai kata sandi lain yang lebih kuat.',
      'email_address_invalid' =>
      'Alamat email tidak diterima oleh Supabase. Coba pakai email asli ya.',
      _ => error.message,
    };
  }

  Future<void> _daftar() async {
    if (_memuat) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    setState(() => _memuat = true);

    try {
      final res = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _sandiController.text,
        data: {'nama': _namaController.text.trim()},
      );

      if (!mounted) return;

      if (res.session == null) {
        _tampilkanPesan(
          'Akun berhasil dibuat! Cek email kamu untuk konfirmasi sebelum masuk.',
        );
      } else {
        _tampilkanPesan('Akun berhasil dibuat! Silakan masuk sekarang.');
      }

      if (widget.onMasukTap != null || Navigator.canPop(context)) {
        _kembaliKeMasuk();
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      _tampilkanPesan(_pesanErrorAuth(error), isError: true);
    } catch (_) {
      if (!mounted) return;
      _tampilkanPesan(
        'Gagal terhubung ke server. Cek koneksi internet kamu ya.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _memuat = false);
      }
    }
  }

  void _kembaliKeMasuk() {
    if (widget.onMasukTap != null) {
      widget.onMasukTap!();
      return;
    }
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }
    _tampilkanPesan('Kembali ke halaman masuk.');
  }

  InputDecoration _dekorasiInput({
    required String label,
    required String hint,
    required IconData ikon,
    required Color warnaError,
    Widget? ikonAkhir,
  }) {
    final radius = BorderRadius.circular(16);
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: abu),
      floatingLabelStyle: const TextStyle(color: hijau),
      hintStyle: const TextStyle(color: abu),
      prefixIcon: Icon(ikon, color: abu),
      suffixIcon: ikonAkhir,
      filled: true,
      fillColor: latar,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: garis),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: garis),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: hijau, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: warnaError),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: warnaError, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final warnaError = Theme.of(context).colorScheme.error;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: hijauMuda,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.restaurant_rounded,
                        size: 36,
                        color: hijau,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: const BoxDecoration(
                        color: mawarMuda,
                        borderRadius: BorderRadius.all(Radius.circular(999)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.favorite_rounded, size: 14, color: mawar),
                          SizedBox(width: 6),
                          Text(
                            'KawanMPASI',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: mawar,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Buat Akun Baru',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: tinta,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Daftar dulu agar catatan MPASI dan tumbuh kembang si kecil tersimpan rapi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: abu,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    color: Colors.white,
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _namaController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              style: const TextStyle(color: tinta),
                              decoration: _dekorasiInput(
                                label: 'Nama Ayah/Bunda',
                                hint: 'Contoh: Bunda Rina',
                                ikon: Icons.person_outline_rounded,
                                warnaError: warnaError,
                              ),
                              validator: _validasiNama,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              autofillHints: const [AutofillHints.email],
                              style: const TextStyle(color: tinta),
                              decoration: _dekorasiInput(
                                label: 'Email',
                                hint: 'bunda@email.com',
                                ikon: Icons.email_outlined,
                                warnaError: warnaError,
                              ),
                              validator: _validasiEmail,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _sandiController,
                              obscureText: _sembunyikanSandi,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.newPassword],
                              style: const TextStyle(color: tinta),
                              decoration: _dekorasiInput(
                                label: 'Kata Sandi',
                                hint: 'Minimal 6 karakter',
                                ikon: Icons.lock_outline_rounded,
                                warnaError: warnaError,
                                ikonAkhir: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _sembunyikanSandi = !_sembunyikanSandi;
                                    });
                                  },
                                  tooltip: _sembunyikanSandi
                                      ? 'Tampilkan kata sandi'
                                      : 'Sembunyikan kata sandi',
                                  icon: Icon(
                                    _sembunyikanSandi
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: abu,
                                  ),
                                ),
                              ),
                              validator: _validasiSandi,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _konfirmasiSandiController,
                              obscureText: _sembunyikanKonfirmasi,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.newPassword],
                              style: const TextStyle(color: tinta),
                              onFieldSubmitted: (_) => _daftar(),
                              decoration: _dekorasiInput(
                                label: 'Ulangi Kata Sandi',
                                hint: 'Ketik ulang kata sandi',
                                ikon: Icons.lock_outline_rounded,
                                warnaError: warnaError,
                                ikonAkhir: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _sembunyikanKonfirmasi =
                                      !_sembunyikanKonfirmasi;
                                    });
                                  },
                                  tooltip: _sembunyikanKonfirmasi
                                      ? 'Tampilkan kata sandi'
                                      : 'Sembunyikan kata sandi',
                                  icon: Icon(
                                    _sembunyikanKonfirmasi
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: abu,
                                  ),
                                ),
                              ),
                              validator: _validasiKonfirmasi,
                            ),
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: _memuat ? null : _daftar,
                              style: FilledButton.styleFrom(
                                backgroundColor: hijau,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: hijauMuda,
                                minimumSize: const Size.fromHeight(52),
                              ),
                              child: _memuat
                                  ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: hijau,
                                ),
                              )
                                  : const Text(
                                'Daftar',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun?',
                        style: TextStyle(color: abu),
                      ),
                      TextButton(
                        onPressed: _kembaliKeMasuk,
                        style: TextButton.styleFrom(
                          foregroundColor: hijauTua,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Masuk di sini'),
                      ),
                    ],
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