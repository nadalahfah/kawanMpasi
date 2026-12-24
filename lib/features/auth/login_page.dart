import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/tema.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback? onDaftarTap;

  const LoginPage({super.key, this.onDaftarTap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _sandiController = TextEditingController();
  bool _sembunyikanSandi = true;
  bool _memuat = false;

  @override
  void dispose() {
    _emailController.dispose();
    _sandiController.dispose();
    super.dispose();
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
      'invalid_credentials' =>
      'Email atau kata sandi belum cocok. Cek lagi ya.',
      'email_not_confirmed' =>
      'Email belum dikonfirmasi. Cek kotak masuk email kamu dulu ya.',
      _ => error.message,
    };
  }

  Future<void> _masuk() async {
    if (_memuat) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    setState(() => _memuat = true);

    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _sandiController.text,
      );

      if (!mounted) return;

      if (res.session != null) {
        _tampilkanPesan('Berhasil masuk! Selamat datang kembali, Ayah/Bunda.');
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

  void _bukaDaftar() {
    if (widget.onDaftarTap != null) {
      widget.onDaftarTap!();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterPage()),
    );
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
                    'Selamat datang, Ayah/Bunda!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: tinta,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Masuk untuk memantau MPASI dan tumbuh kembang si kecil.',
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
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              style: const TextStyle(color: tinta),
                              onFieldSubmitted: (_) => _masuk(),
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
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _tampilkanPesan(
                                  'Reset kata sandi akan tersedia setelah terhubung ke Supabase.',
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: hijau,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text('Lupa kata sandi?'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _memuat ? null : _masuk,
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
                                'Masuk',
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
                        'Belum punya akun?',
                        style: TextStyle(color: abu),
                      ),
                      TextButton(
                        onPressed: _bukaDaftar,
                        style: TextButton.styleFrom(
                          foregroundColor: hijauTua,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Daftar di sini'),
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