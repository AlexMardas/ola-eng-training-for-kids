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
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width >= 900 ? 1400 : 600,
          ),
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
              if (MediaQuery.sizeOf(context).width >= 900) {
                return DesktopHome(
                  name: name,
                  saturday: docs[1].data()!,
                  sunday: docs[2].data()!,
                );
              }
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

class DesktopHome extends StatelessWidget {
  const DesktopHome({
    super.key,
    required this.name,
    required this.saturday,
    required this.sunday,
  });
  final String name;
  final Map<String, dynamic> saturday;
  final Map<String, dynamic> sunday;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        width: 215,
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(24, 30, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'hello, English!',
              style: TextStyle(
                color: blue,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 54),
            const Text(
              'LEARNING SPACE',
              style: TextStyle(
                color: muted,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            const _WebMenuItem(
              icon: Icons.home_outlined,
              label: 'Home',
              selected: true,
            ),
            _WebMenuItem(
              icon: Icons.menu_book_rounded,
              label: 'Lessons',
              onTap: () =>
                  _comingSoon(context, 'Lesson history is coming soon.'),
            ),
            _WebMenuItem(
              icon: Icons.settings_outlined,
              label: 'Settings',
              onTap: () => _comingSoon(context, 'Settings are coming soon.'),
            ),
            const Spacer(),
            _WebMenuItem(
              icon: Icons.logout_rounded,
              label: 'Sign out',
              onTap: () => FirebaseAuth.instance.signOut(),
            ),
          ],
        ),
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(40, 40, 36, 48),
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
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Ready for a little English adventure?',
                          style: TextStyle(fontSize: 14, color: muted),
                        ),
                      ],
                    ),
                  ),
                  SvgPicture.asset(
                    'assets/web_avatar.svg',
                    width: 42,
                    height: 42,
                  ),
                ],
              ),
              const SizedBox(height: 45),
              const Text(
                'YOUR LESSONS THIS WEEK',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        _WebLessonCard(
                          lesson: saturday,
                          day: 'SATURDAY',
                          color: const Color(0xffece8ff),
                        ),
                        const SizedBox(height: 16),
                        _WebLessonCard(
                          lesson: sunday,
                          day: 'SUNDAY',
                          color: const Color(0xffddf5ea),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Container(
                      height: 267,
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your learning',
                            style: TextStyle(
                              color: ink,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Every little step counts.',
                            style: TextStyle(color: muted, fontSize: 13),
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: () => _comingSoon(
                              context,
                              'Lesson history is coming soon.',
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xffddf5ea),
                              foregroundColor: ink,
                              minimumSize: const Size(double.infinity, 60),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Lessons & rule photos  →',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 38),
              const Text(
                'Keep exploring',
                style: TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _ExploreCard(
                      title: 'Past lessons',
                      subtitle: 'Find your rule notes',
                      color: const Color(0xfffff0bf),
                      onTap: () => _comingSoon(
                        context,
                        'Lesson history is coming soon.',
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _ExploreCard(
                      title: 'Your language',
                      subtitle: 'Choose how we explain',
                      color: const Color(0xffddf5ea),
                      onTap: () =>
                          _comingSoon(context, 'Settings are coming soon.'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _WebMenuItem extends StatelessWidget {
  const _WebMenuItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 23, color: selected ? blue : muted),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: selected ? blue : muted,
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _WebLessonCard extends StatelessWidget {
  const _WebLessonCard({
    required this.lesson,
    required this.day,
    required this.color,
  });
  final Map<String, dynamic> lesson;
  final String day;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    height: 235,
    padding: const EdgeInsets.all(30),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Stack(
      children: [
        Positioned(
          right: 10,
          top: 0,
          child: SvgPicture.asset(
            'assets/web_circle_yellow.svg',
            width: 106,
            height: 106,
          ),
        ),
        Positioned(
          right: 0,
          top: 92,
          child: SvgPicture.asset(
            'assets/web_circle_pink.svg',
            width: 38,
            height: 38,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$day  •  ${lesson['startTime']}–${lesson['endTime']}',
              style: const TextStyle(
                color: blue,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              lesson['title'] as String,
              style: const TextStyle(
                color: ink,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Warsaw time',
              style: TextStyle(color: muted, fontSize: 15),
            ),
            const Spacer(),
            SizedBox(
              width: 235,
              height: 52,
              child: FilledButton(
                onPressed: () => _comingSoon(
                  context,
                  'Homework has not been published yet.',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Open homework  →'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 150,
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                subtitle,
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ],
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
