import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/data.dart';
import 'core/notifikasi.dart';
import 'core/supabase_config.dart';
import 'features/auth/login_page.dart';
import 'core/tema.dart';
import 'features/anak/profil_page.dart';
import 'features/dadu_mpasi/dadu_page.dart';
import 'features/dashboard/beranda_page.dart';
import 'features/jadwal/jadwal_page.dart';
import 'features/onboarding/onboarding_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(const MyApp());
  Notifikasi.mulai();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'KawanMPASI',
        debugShowCheckedModeBanner: false,
        theme: tema,
        scaffoldMessengerKey: pesanKey,
        home: const AuthGate(),
      );
}

class Utama extends StatefulWidget {
  const Utama({super.key});

  @override
  State<Utama> createState() => _UtamaState();
}

class _UtamaState extends State<Utama> {
  int _i = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: data,
            // Sengaja tanpa const supaya halaman ikut diperbarui.
            builder: (_, _) => [BerandaPage(buka: (i) => setState(() => _i = i)), ProfilPage(), DaduPage(), JadwalPage()][_i],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: garis),
              boxShadow: const [BoxShadow(color: Color(0x1F2B2426), blurRadius: 32, spreadRadius: -6, offset: Offset(0, 12))],
            ),
            child: Row(children: [
              for (final (i, e) in const [
                (Icons.home_outlined, 'Beranda'),
                (Icons.child_care, 'Profil'),
                (Icons.casino_outlined, 'Dadu'),
                (Icons.event_note_outlined, 'Jadwal'),
              ].indexed)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _i = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _i != i ? Colors.transparent : (i == 2 ? mawarMuda : hijauMuda),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(e.$1, size: 20, color: _i != i ? const Color(0xFF9C9093) : (i == 2 ? mawar : hijau)),
                        const SizedBox(height: 4),
                        Text(e.$2,
                            style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: _i == i ? FontWeight.w700 : FontWeight.w600,
                                color: _i != i ? const Color(0xFF9C9093) : (i == 2 ? mawar : hijau))),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      );
}
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: db.auth.onAuthStateChange,
        // Error jaringan diabaikan, status login dibaca dari currentUser.
        builder: (_, _) {
          final user = db.auth.currentUser;
          if (user == null) {
            data.kosongkan();
            Notifikasi.sinkron();
            return const LoginPage();
          }
          return CekAnak(key: ValueKey(user.id));
        },
      );
}
