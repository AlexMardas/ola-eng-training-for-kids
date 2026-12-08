import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import 'signin_strings.dart';
import 'admin_users.dart';
import 'lesson_images.dart';
import 'lesson_history.dart';
import 'lesson_schedule.dart';
import 'homework_builder.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:async';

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
      storageBucket: 'ola-eng-kids-2026.firebasestorage.app',
      authDomain: 'ola-eng-kids-2026.firebaseapp.com',
    );
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return const FirebaseOptions(
      apiKey: 'AIzaSyAByjn4HgwiA2Nw_gPWAwbicQ5VxXRR71w',
      appId: '1:248440887261:android:cc7e5ca9fabfcd94dc0834',
      messagingSenderId: sender,
      projectId: project,
      storageBucket: 'ola-eng-kids-2026.firebasestorage.app',
    );
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return const FirebaseOptions(
      apiKey: 'AIzaSyBQ1ihZbezx2ZpUMGeJZWm6OGpnQZSiNN0',
      appId: '1:248440887261:ios:d44103f46c1451f6dc0834',
      messagingSenderId: sender,
      projectId: project,
      storageBucket: 'ola-eng-kids-2026.firebasestorage.app',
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

class EnglishApp extends StatefulWidget {
  const EnglishApp({super.key});
  @override
  State<EnglishApp> createState() => _EnglishAppState();
}

class _EnglishAppState extends State<EnglishApp> {
  String? _language;
  StreamSubscription<User?>? _authSubscription;
  int _languageRevision = 0;

  @override
  void initState() {
    super.initState();
    _restoreLanguage();
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((
      user,
    ) async {
      if (user == null) return;
      final revision = _languageRevision;
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('settings')
            .doc('preferences')
            .get();
        final code = doc.data()?['language'];
        if (mounted &&
            revision == _languageRevision &&
            FirebaseAuth.instance.currentUser?.uid == user.uid &&
            code is String &&
            supportedLanguages.containsKey(code)) {
          _languageRevision++;
          setState(() => _language = code);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('language', code);
        }
      } on FirebaseException catch (_) {
        // Keep the locally saved language when the account setting is unavailable.
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _restoreLanguage() async {
    final revision = _languageRevision;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('language');
    if (mounted &&
        revision == _languageRevision &&
        saved != null &&
        supportedLanguages.containsKey(saved)) {
      setState(() => _language = saved);
    }
  }

  Future<void> _setLanguage(String code) async {
    _languageRevision++;
    setState(() => _language = code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', code);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('preferences')
          .set({'language': code}, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) => LanguageScope(
    setLanguage: _setLanguage,
    child: MaterialApp(
      title: 'I Love My Home Work',
      locale: _language == null ? null : Locale(_language!),
      debugShowCheckedModeBanner: false,
      supportedLocales: const [
        Locale('en'),
        Locale('pl'),
        Locale('ru'),
        Locale('uk'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: bg,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) => snapshot.data == null
            ? const SignInScreen()
            : const SignedInScreen(),
      ),
    ),
  );
}

const supportedLanguages = {
  'en': 'English',
  'pl': 'Polski',
  'uk': 'Українська',
  'ru': 'Русский',
};

const _settingsTranslations = {
  'en': {
    'title': 'Settings',
    'language': 'Language',
    'description': 'Choose the language for the app.',
    'error': 'Language saved on this device, but could not be saved to your account.',
  },
  'pl': {
    'title': 'Ustawienia',
    'language': 'Język',
    'description': 'Wybierz język aplikacji.',
    'error': 'Język zapisano na tym urządzeniu, ale nie udało się zapisać go na koncie.',
  },
  'uk': {
    'title': 'Налаштування',
    'language': 'Мова',
    'description': 'Обери мову застосунку.',
    'error': 'Мову збережено на цьому пристрої, але не вдалося зберегти її в обліковому записі.',
  },
  'ru': {
    'title': 'Настройки',
    'language': 'Язык',
    'description': 'Выбери язык приложения.',
    'error':
        'Язык сохранён на устройстве, но не удалось сохранить его в аккаунте.',
  },
};

String settingsText(BuildContext context, String key) =>
    (_settingsTranslations[Localizations.localeOf(context).languageCode] ??
    _settingsTranslations['en']!)[key]!;

void _openSettings(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(settingsText(context, 'title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                settingsText(context, 'language'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                settingsText(context, 'description'),
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 24),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('languages')
                    .snapshots(),
                builder: (context, snapshot) {
                  final names = Map<String, String>.of(supportedLanguages);
                  for (final doc in snapshot.data?.docs ?? []) {
                    final name = doc.data()['name'];
                    if (names.containsKey(doc.id) &&
                        name is String &&
                        name.isNotEmpty) {
                      names[doc.id] = name;
                    }
                  }
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      children: names.entries
                          .map(
                            (entry) => ListTile(
                              title: Text(entry.value),
                              trailing: selected == entry.key
                                  ? const Icon(Icons.check_circle, color: blue)
                                  : null,
                              onTap: () async {
                                try {
                                  await LanguageScope.of(context)
                                      .setLanguage(entry.key);
                                } catch (_) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          settingsText(context, 'error'),
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          )
                          .toList(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LanguageScope extends InheritedWidget {
  const LanguageScope({
    super.key,
    required this.setLanguage,
    required super.child,
  });
  final Future<void> Function(String) setLanguage;
  static LanguageScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageScope>()!;
  @override
  bool updateShouldNotify(LanguageScope oldWidget) => false;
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
  String? _errorCode;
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
      _errorCode = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _login.text.trim(),
        password: _password.text,
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => _errorCode = e.code);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = SignInStrings.forLocale(Localizations.localeOf(context));
    return Scaffold(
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
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          strings.hello,
                          style: const TextStyle(
                            fontSize: 40,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          strings.tagline,
                          style: const TextStyle(fontSize: 15, color: muted),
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
                              Text(
                                strings.welcome,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                strings.subtitle,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: muted,
                                ),
                              ),
                              const SizedBox(height: 32),
                              Text(
                                strings.login,
                                style: const TextStyle(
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
                                decoration: field(strings.loginHint),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? strings.loginRequired
                                    : null,
                              ),
                              const SizedBox(height: 22),
                              Text(
                                strings.password,
                                style: const TextStyle(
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
                                decoration: field(strings.passwordHint),
                                validator: (v) => v == null || v.isEmpty
                                    ? strings.passwordRequired
                                    : null,
                              ),
                              if (_errorCode != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  _errorCode == 'network-request-failed'
                                      ? strings.networkError
                                      : strings.authError,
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
                                      : Text(
                                          strings.go,
                                          style: const TextStyle(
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
  late Future<DocumentSnapshot<Map<String, dynamic>>> _data;
  late final LocalWeekController _week;
  bool _showUsers = false;
  @override
  void initState() {
    super.initState();
    _load();
    _week = LocalWeekController()..addListener(_onWeekChanged);
  }

  @override
  void dispose() {
    _week.removeListener(_onWeekChanged);
    _week.dispose();
    super.dispose();
  }

  void _onWeekChanged() => setState(() {});

  void _load() {
    _data = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.user.uid)
        .get();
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
                  !snapshot.data!.exists) {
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
              final profile = snapshot.data!.data()!;
              final name = (profile['displayName'] as String?) ?? 'friend';
              return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                key: ValueKey(_week.weekStart.millisecondsSinceEpoch),
                stream: FirebaseFirestore.instance
                    .collection('lessons')
                    .where(
                      'scheduledAt',
                      isGreaterThanOrEqualTo: Timestamp.fromDate(
                        _week.weekStart,
                      ),
                    )
                    .where(
                      'scheduledAt',
                      isLessThan: Timestamp.fromDate(
                        nextLocalWeek(_week.weekStart),
                      ),
                    )
                    .orderBy('scheduledAt')
                    .snapshots(),
                builder: (context, lessonSnapshot) {
                  if (lessonSnapshot.hasError) {
                    return const Center(
                      child: Text('Could not load your lessons.'),
                    );
                  }
                  if (!lessonSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final lessons = lessonSnapshot.data!.docs
                      .map((d) => ScheduledLesson(id: d.id, data: d.data()))
                      .toList();
                  if (MediaQuery.sizeOf(context).width >= 900) {
                    return DesktopHome(
                      name: name,
                      isTeacher: profile['role'] == 'teacher',
                      isAdmin:
                          widget.user.uid == 'pDQHLHfUCIMtAbI7X226Yatu7tI3',
                      showUsers: _showUsers,
                      onSelectHome: () => setState(() => _showUsers = false),
                      onSelectUsers: () => setState(() => _showUsers = true),
                      lessons: lessons,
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
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _AccountMenu(
                              name: name,
                              isAdmin:
                                  widget.user.uid ==
                                  'pDQHLHfUCIMtAbI7X226Yatu7tI3',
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
                        if (lessons.isEmpty)
                          const Text(
                            'No lessons scheduled this week.',
                            style: TextStyle(color: muted),
                          ),
                        for (var i = 0; i < lessons.length; i++) ...[
                          LessonCard(
                            lesson: lessons[i].data,
                            lessonId: lessons[i].id,
                            canManageHomework:
                                profile['role'] == 'teacher' ||
                                widget.user.uid ==
                                    'pDQHLHfUCIMtAbI7X226Yatu7tI3',
                            isTeacher:
                                profile['role'] == 'teacher' ||
                                widget.user.uid ==
                                    'pDQHLHfUCIMtAbI7X226Yatu7tI3',
                            color: i.isEven
                                ? const Color(0xffece8ff)
                                : const Color(0xffddf5ea),
                            decorationAsset: i.isEven
                                ? 'assets/home_saturday.svg'
                                : 'assets/home_sunday.svg',
                          ),
                          const SizedBox(height: 15),
                        ],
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
                            trailing: const Icon(
                              Icons.arrow_forward,
                              color: blue,
                            ),
                            onTap: () => _openLessonHistory(
                              context,
                              profile['role'] == 'teacher' ||
                                  widget.user.uid ==
                                      'pDQHLHfUCIMtAbI7X226Yatu7tI3',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _AccountMenu extends StatelessWidget {
  const _AccountMenu({
    required this.name,
    required this.isAdmin,
    this.onUsersPage = false,
  });
  final String name;
  final bool isAdmin;
  final bool onUsersPage;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: 'Account',
    onSelected: (value) {
      if (value == 'signout') {
        Navigator.of(context).popUntil((route) => route.isFirst);
        FirebaseAuth.instance.signOut();
      } else if (value == 'settings') {
        _openSettings(context);
      } else if (value == 'users' && !onUsersPage) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AdminUsersScreen(
              accountMenu: _AccountMenu(
                name: name,
                isAdmin: isAdmin,
                onUsersPage: true,
              ),
            ),
          ),
        );
      }
    },
    itemBuilder: (context) => [
      if (isAdmin) const PopupMenuItem(value: 'users', child: Text('Users')),
      PopupMenuItem(
        value: 'settings',
        child: Text(settingsText(context, 'title')),
      ),
      const PopupMenuItem(value: 'signout', child: Text('Sign out')),
    ],
    child: SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset('assets/home_avatar.svg', width: 54, height: 54),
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
  );
}

class DesktopHome extends StatelessWidget {
  const DesktopHome({
    super.key,
    required this.name,
    required this.isTeacher,
    required this.lessons,
    this.isAdmin = false,
    this.showUsers = false,
    this.onSelectHome,
    this.onSelectUsers,
  });
  final String name;
  final bool isTeacher;
  final bool isAdmin;
  final bool showUsers;
  final VoidCallback? onSelectHome;
  final VoidCallback? onSelectUsers;
  final List<ScheduledLesson> lessons;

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
            _WebMenuItem(
              icon: Icons.home_outlined,
              label: 'Home',
              selected: !showUsers,
              onTap: onSelectHome,
            ),
            _WebMenuItem(
              icon: Icons.menu_book_rounded,
              label: 'Lessons',
              onTap: () => _openLessonHistory(context, isTeacher || isAdmin),
            ),
            _WebMenuItem(
              icon: Icons.settings_outlined,
              label: settingsText(context, 'title'),
              onTap: () => _openSettings(context),
            ),
            if (isAdmin)
              _WebMenuItem(
                icon: Icons.people_outline,
                label: 'Users',
                selected: showUsers,
                onTap: onSelectUsers,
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
        child: showUsers && isAdmin
            ? const AdminUsersScreen(embedded: true)
            : SingleChildScrollView(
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
                    const SizedBox(height: 28),
                    const Text(
                      'YOUR LESSONS THIS WEEK',
                      style: TextStyle(
                        color: muted,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (lessons.isEmpty)
                      const Text(
                        'No lessons scheduled this week.',
                        style: TextStyle(color: muted),
                      )
                    else
                      Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        children: [
                          for (var i = 0; i < lessons.length; i++)
                            SizedBox(
                              width:
                                  (MediaQuery.sizeOf(context).width - 311)
                                          .clamp(0, 1100) /
                                      2 -
                                  10,
                              child: _WebLessonCard(
                                lesson: lessons[i].data,
                                lessonId: lessons[i].id,
                                isTeacher: isTeacher || isAdmin,
                                canManageHomework: isTeacher || isAdmin,
                                day: lessonDay(lessons[i].data),
                                color: i.isEven
                                    ? const Color(0xffece8ff)
                                    : const Color(0xffddf5ea),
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

class HomeworkScreen extends StatelessWidget {
  const HomeworkScreen({
    super.key,
    required this.canManage,
    required this.lessonId,
    required this.lessonTitle,
    this.embedded = false,
  });

  final bool canManage;
  final String lessonId;
  final String lessonTitle;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    if (canManage) {
      final builder = HomeworkBuilder(
        lessonId: lessonId,
        lessonTitle: lessonTitle,
      );
      if (embedded) return builder;
      return Scaffold(
        appBar: AppBar(title: const Text('Homework studio')),
        body: SafeArea(child: builder),
      );
    }
    final content = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        embedded ? 40 : 24,
        32,
        embedded ? 36 : 24,
        40,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            canManage ? 'Homework builder' : 'Homework',
            style: const TextStyle(
              color: ink,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            lessonTitle,
            style: const TextStyle(color: blue, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            canManage
                ? 'Create and manage homework for your students.'
                : 'Your assignments and quizzes will appear here.',
            style: const TextStyle(color: muted, fontSize: 15),
          ),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xffece8ff),
                  child: Icon(Icons.assignment_outlined, color: blue),
                ),
                const SizedBox(height: 18),
                Text(
                  canManage
                      ? 'Homework builder is coming soon'
                      : 'No homework yet',
                  style: const TextStyle(
                    color: ink,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  canManage
                      ? 'You will be able to create assignments and quizzes here.'
                      : 'When your teacher shares an assignment, you can view it and complete its quizzes here.',
                  style: const TextStyle(color: muted, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (embedded) return content;
    return Scaffold(
      appBar: AppBar(title: const Text('Homework')),
      body: SafeArea(child: content),
    );
  }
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
    required this.lessonId,
    required this.isTeacher,
    this.canManageHomework = false,
    required this.day,
    required this.color,
  });
  final Map<String, dynamic> lesson;
  final String lessonId;
  final bool isTeacher;
  final bool canManageHomework;
  final String day;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 235),
    padding: const EdgeInsets.all(24),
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$day${lessonDate(lesson)}  •  ${lessonTime(lesson)}',
                    style: const TextStyle(
                      color: blue,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isTeacher &&
                    lesson['scheduledAt'] is Timestamp &&
                    (lesson['scheduledAt'] as Timestamp).toDate().isAfter(
                      DateTime.now(),
                    ))
                  TextButton(
                    onPressed: () => _openLessonEditor(
                      context,
                      lessonId,
                      lesson,
                      editTitle: true,
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: blue,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(44, 36),
                    ),
                    child: const Text('Edit'),
                  ),
              ],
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
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () =>
                      _openLessonImages(context, lessonId, lesson, isTeacher),
                  style: FilledButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('View materials'),
                ),
                _homeworkButton(context, lessonId, lesson, canManageHomework),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

Widget _homeworkButton(
  BuildContext context,
  String lessonId,
  Map<String, dynamic> lesson,
  bool canManage,
) => FilledButton(
  onPressed: () => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => HomeworkScreen(
        canManage: canManage,
        lessonId: lessonId,
        lessonTitle: lesson['title'] as String,
      ),
    ),
  ),
  style: FilledButton.styleFrom(
    backgroundColor: Colors.white,
    foregroundColor: ink,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  ),
  child: const Text('Homework'),
);

Widget _rescheduleButton(
  BuildContext context,
  String lessonId,
  Map<String, dynamic> lesson,
) => OutlinedButton.icon(
  onPressed: () => _openLessonEditor(context, lessonId, lesson),
  icon: const Icon(Icons.edit_calendar_outlined, size: 18),
  label: const Text('Edit date & time'),
);

void _openLessonEditor(
  BuildContext context,
  String lessonId,
  Map<String, dynamic> lesson, {
  bool editTitle = false,
}) {
  showDialog<void>(
    context: context,
    builder: (_) => RescheduleLessonDialog(
      lessonId: lessonId,
      initial: (lesson['scheduledAt'] as Timestamp).toDate().toLocal(),
      initialTitle: editTitle ? lesson['title'] as String : null,
    ),
  );
}

class RescheduleLessonDialog extends StatefulWidget {
  const RescheduleLessonDialog({
    super.key,
    required this.lessonId,
    required this.initial,
    this.initialTitle,
  });
  final String lessonId;
  final DateTime initial;
  final String? initialTitle;
  @override
  State<RescheduleLessonDialog> createState() => _RescheduleLessonDialogState();
}

class _RescheduleLessonDialogState extends State<RescheduleLessonDialog> {
  late DateTime selected;
  late final TextEditingController title;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    selected = widget.initial;
    title = TextEditingController(text: widget.initialTitle ?? '');
  }

  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last = DateTime(2100, 12, 31);
    final current = DateTime(selected.year, selected.month, selected.day);
    final chosen = await showDatePicker(
      context: context,
      initialDate: current.isBefore(today)
          ? today
          : (current.isAfter(last) ? last : current),
      firstDate: today,
      lastDate: last,
    );
    if (chosen != null && mounted) {
      setState(() {
        selected = DateTime(
          chosen.year,
          chosen.month,
          chosen.day,
          selected.hour,
          selected.minute,
        );
        error = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final chosen = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selected),
    );
    if (chosen != null && mounted) {
      setState(() {
        selected = DateTime(
          selected.year,
          selected.month,
          selected.day,
          chosen.hour,
          chosen.minute,
        );
        error = null;
      });
    }
  }

  Future<void> _save() async {
    if (widget.initialTitle != null && title.text.trim().isEmpty) {
      setState(() => error = 'Enter a lesson name.');
      return;
    }
    if (!selected.isAfter(DateTime.now())) {
      setState(() => error = 'Choose a future date and time.');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await FirebaseFunctions.instanceFor(region: 'europe-central2')
          .httpsCallable('rescheduleLesson')
          .call({
            'lessonId': widget.lessonId,
            'scheduledAtMillis': selected.millisecondsSinceEpoch,
            if (widget.initialTitle != null) 'title': title.text.trim(),
          });
      if (mounted) Navigator.of(context).pop();
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        setState(() => error = e.message ?? 'Could not update the lesson.');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Could not update the lesson. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.initialTitle != null ? 'Edit lesson' : 'Edit date & time',
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.initialTitle != null) ...[
            TextField(
              controller: title,
              enabled: !saving,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Lesson name'),
            ),
            const SizedBox(height: 12),
          ],
          const Text('Choose a future date and time in your local time zone.'),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: Text(
              MaterialLocalizations.of(context).formatMediumDate(selected),
            ),
            onTap: saving ? null : _pickDate,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.access_time),
            title: Text(
              MaterialLocalizations.of(context)
                  .formatTimeOfDay(TimeOfDay.fromDateTime(selected)),
            ),
            onTap: saving ? null : _pickTime,
          ),
          if (error != null)
            Text(error!, style: const TextStyle(color: Colors.red)),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: saving ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: saving ? null : _save,
        child: Text(saving ? 'Saving...' : 'Save'),
      ),
    ],
  );
}

void _openLessonHistory(BuildContext context, bool canManage) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LessonHistoryScreen(canManage: canManage),
    ),
  );
}

void _openLessonImages(
  BuildContext context,
  String lessonId,
  Map<String, dynamic> lesson,
  bool isTeacher,
) {
  final screen = LessonImagesScreen(
    lessonId: lessonId,
    title: lesson['title'] as String,
    isTeacher: isTeacher,
  );
  if (kIsWeb && MediaQuery.sizeOf(context).width >= 900) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 850,
          height: MediaQuery.sizeOf(context).height * .8,
          child: screen,
        ),
      ),
    );
  } else {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

String lessonDay(Map<String, dynamic> lesson) {
  final scheduledAt = lesson['scheduledAt'];
  if (scheduledAt is Timestamp) {
    const days = [
      'MONDAY',
      'TUESDAY',
      'WEDNESDAY',
      'THURSDAY',
      'FRIDAY',
      'SATURDAY',
      'SUNDAY',
    ];
    return days[scheduledAt.toDate().toLocal().weekday - 1];
  }
  return lesson['weekday'] == 6 ? 'SATURDAY' : 'SUNDAY';
}

String lessonTime(Map<String, dynamic> lesson) {
  String time(DateTime value) {
    final date = value.toLocal();
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  final start = lesson['scheduledAt'];
  final end = lesson['endsAt'];
  if (start is Timestamp) {
    return end is Timestamp
        ? '${time(start.toDate())}–${time(end.toDate())}'
        : time(start.toDate());
  }
  return '${lesson['startTime']}–${lesson['endTime']}';
}

String lessonDate(Map<String, dynamic> lesson) {
  final value = lesson['scheduledAt'];
  if (value is! Timestamp) return '';
  final date = value.toDate().toLocal();
  return ' ${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
}

class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.lesson,
    required this.lessonId,
    required this.isTeacher,
    this.canManageHomework = false,
    required this.color,
    required this.decorationAsset,
  });
  final Map<String, dynamic> lesson;
  final String lessonId;
  final bool isTeacher;
  final bool canManageHomework;
  final Color color;
  final String decorationAsset;
  @override
  Widget build(BuildContext context) {
    final weekday = lessonDay(lesson);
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
                      '$weekday${lessonDate(lesson)}  •  ${lessonTime(lesson)}',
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
          const SizedBox(height: 19),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _homeworkButton(context, lessonId, lesson, canManageHomework),
              FilledButton(
                onPressed: () =>
                    _openLessonImages(context, lessonId, lesson, isTeacher),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: ink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Materials'),
              ),
              if (isTeacher &&
                  lesson['scheduledAt'] is Timestamp &&
                  (lesson['scheduledAt'] as Timestamp).toDate().isAfter(
                    DateTime.now(),
                  ))
                _rescheduleButton(context, lessonId, lesson),
            ],
          ),
        ],
      ),
    );
  }
}
