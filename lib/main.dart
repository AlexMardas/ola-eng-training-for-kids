import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

const ink = Color(0xff253356),
    muted = Color(0xff73809b),
    bg = Color(0xfff6f7ff),
    blue = Color(0xff596ceb);

FirebaseOptions get firebaseOptions {
  const project = 'ola-eng-kids-2026', sender = '248440887261';
  if (kIsWeb) {
    return const FirebaseOptions(
      apiKey: 'AIzaSyBIM2b6UvUZ-oJWle3_tpulIliAnfltD2A',
      appId: '1:248440887261:web:f35ff601e0846e3fdc0834',
      messagingSenderId: sender,
      projectId: project,
      authDomain: 'ola-eng-kids-2026.firebaseapp.com',
    );
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return const FirebaseOptions(
      apiKey: 'AIzaSyAByjn4HgwiA2Nw_gPWAwbicQ5VxXRR71w',
      appId: '1:248440887261:android:cc7e5ca9fabfcd94dc0834',
      messagingSenderId: sender,
      projectId: project,
    );
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return const FirebaseOptions(
      apiKey: 'AIzaSyBQ1ihZbezx2ZpUMGeJZWm6OGpnQZSiNN0',
      appId: '1:248440887261:ios:d44103f46c1451f6dc0834',
      messagingSenderId: sender,
      projectId: project,
      iosBundleId: 'com.freebies.homeworkforkidsola',
    );
  }
  throw UnsupportedError('Unsupported platform');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const EnglishApp());
}

class EnglishApp extends StatelessWidget {
  const EnglishApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'I Love My Home Work',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: blue),
      scaffoldBackgroundColor: bg,
    ),
    home: StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) =>
          snapshot.data == null ? const SignInScreen() : const SignedInScreen(),
    ),
  );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _login.text.trim(),
        password: _password.text,
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(
          () => _error = e.code == 'network-request-failed'
              ? 'Check your connection and try again.'
              : 'Login or password is incorrect. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                right: -25,
                top: 74,
                child: SvgPicture.asset(
                  'assets/signin_circle_lilac.svg',
                  width: 130,
                  height: 130,
                ),
              ),
              Positioned(
                left: -40,
                top: 240,
                child: SvgPicture.asset(
                  'assets/signin_circle_yellow.svg',
                  width: 100,
                  height: 100,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 120, 22, 80),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Text(
                        'hello,\nEnglish!',
                        style: TextStyle(
                          fontSize: 40,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Text(
                        'Little lessons. Big adventures.',
                        style: TextStyle(fontSize: 15, color: muted),
                      ),
                    ),
                    const SizedBox(height: 58),
                    Container(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 34),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome back',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Let’s learn something new today.',
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                            const SizedBox(height: 32),
                            const Text(
                              'LOGIN',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: muted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _login,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.username],
                              textInputAction: TextInputAction.next,
                              decoration: field('Your login'),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? 'Enter your login'
                                  : null,
                            ),
                            const SizedBox(height: 22),
                            const Text(
                              'PASSWORD',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: muted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _password,
                              obscureText: true,
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted: (_) => _signIn(),
                              decoration: field('Your password'),
                              validator: (v) => v == null || v.isEmpty
                                  ? 'Enter your password'
                                  : null,
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: FilledButton(
                                onPressed: _busy ? null : _signIn,
                                style: FilledButton.styleFrom(
                                  backgroundColor: blue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _busy
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Let’s go  →',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

InputDecoration field(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: muted, fontSize: 14),
  filled: true,
  fillColor: bg,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide.none,
  ),
);

class SignedInScreen extends StatelessWidget {
  const SignedInScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      HomeScreen(user: FirebaseAuth.instance.currentUser!);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});
  final User user;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<DocumentSnapshot<Map<String, dynamic>>>> _data;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final db = FirebaseFirestore.instance;
    _data = Future.wait([
      db.collection('users').doc(widget.user.uid).get(),
      db.collection('lessons').doc('weekly_saturday').get(),
      db.collection('lessons').doc('weekly_sunday').get(),
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: FutureBuilder(
            future: _data,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError ||
                  !snapshot.hasData ||
                  snapshot.data!.any((d) => !d.exists)) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Could not load your lessons.',
                        style: TextStyle(color: ink),
                      ),
                      TextButton(
                        onPressed: () => setState(_load),
                        child: const Text('Try again'),
                      ),
                      TextButton(
                        onPressed: () => FirebaseAuth.instance.signOut(),
                        child: const Text('Sign out'),
                      ),
                    ],
                  ),
                );
              }
              final docs = snapshot.data!;
              final name =
                  (docs[0].data()?['displayName'] as String?) ?? 'friend';
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hi, $name!',
                                style: const TextStyle(
                                  fontSize: 27,
                                  fontWeight: FontWeight.bold,
                                  color: ink,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Ready for a little English adventure?',
                                style: TextStyle(fontSize: 13, color: muted),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Account',
                          onSelected: (v) {
                            if (v == 'signout') FirebaseAuth.instance.signOut();
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'signout',
                              child: Text('Sign out'),
                            ),
                          ],
                          child: SizedBox(
                            width: 54,
                            height: 54,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SvgPicture.asset(
                                  'assets/home_avatar.svg',
                                  width: 54,
                                  height: 54,
                                ),
                                Text(
                                  name.isEmpty ? '?' : name[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: ink,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 33),
                    const Text(
                      'YOUR LESSONS THIS WEEK',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    LessonCard(
                      lesson: docs[1].data()!,
                      color: const Color(0xffece8ff),
                      decorationAsset: 'assets/home_saturday.svg',
                    ),
                    const SizedBox(height: 15),
                    LessonCard(
                      lesson: docs[2].data()!,
                      color: const Color(0xffddf5ea),
                      decorationAsset: 'assets/home_sunday.svg',
                    ),
                    const SizedBox(height: 30),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        leading: SizedBox(
                          width: 50,
                          height: 50,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SvgPicture.asset(
                                'assets/home_history.svg',
                                width: 50,
                                height: 50,
                              ),
                              const Icon(
                                Icons.menu_book_outlined,
                                color: ink,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                        title: const Text(
                          'Lesson history',
                          style: TextStyle(
                            color: ink,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: const Text(
                          'Past homework & rule photos',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                        trailing: const Icon(Icons.arrow_forward, color: blue),
                        onTap: () => _comingSoon(
                          context,
                          'Lesson history is coming soon.',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

void _comingSoon(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));

class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.lesson,
    required this.color,
    required this.decorationAsset,
  });
  final Map<String, dynamic> lesson;
  final Color color;
  final String decorationAsset;
  @override
  Widget build(BuildContext context) {
    final weekday = lesson['weekday'] == 6 ? 'SATURDAY' : 'SUNDAY';
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$weekday  •  ${lesson['startTime']}–${lesson['endTime']}',
                      style: const TextStyle(
                        color: blue,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      lesson['title'] as String,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              SvgPicture.asset(decorationAsset, width: 43, height: 43),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Warsaw time',
            style: TextStyle(color: muted, fontSize: 13),
          ),
          const SizedBox(height: 19),
          SizedBox(
            width: 181,
            height: 43,
            child: FilledButton(
              onPressed: () =>
                  _comingSoon(context, 'Homework has not been published yet.'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Homework   →',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
