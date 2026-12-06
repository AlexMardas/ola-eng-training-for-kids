import 'dart:ui';

class SignInStrings {
  const SignInStrings(this._values);
  final List<String> _values;

  static SignInStrings forLocale(Locale locale) =>
      SignInStrings(_translations[locale.languageCode] ?? _translations['en']!);

  String get hello => _values[0];
  String get tagline => _values[1];
  String get welcome => _values[2];
  String get subtitle => _values[3];
  String get login => _values[4];
  String get loginHint => _values[5];
  String get loginRequired => _values[6];
  String get password => _values[7];
  String get passwordHint => _values[8];
  String get passwordRequired => _values[9];
  String get networkError => _values[10];
  String get authError => _values[11];
  String get go => _values[12];

  static const _translations = <String, List<String>>{
    'en': [
      'hello,\nEnglish!',
      'Little lessons. Big adventures.',
      'Welcome back',
      'Let’s learn something new today.',
      'LOGIN',
      'Your login',
      'Enter your login',
      'PASSWORD',
      'Your password',
      'Enter your password',
      'Check your connection and try again.',
      'Login or password is incorrect. Please try again.',
      'Let’s go  →',
    ],
    'pl': [
      'Cześć,\nangielski!',
      'Małe lekcje. Wielkie przygody.',
      'Witaj ponownie',
      'Nauczmy się dziś czegoś nowego.',
      'LOGIN',
      'Twój login',
      'Wpisz login',
      'HASŁO',
      'Twoje hasło',
      'Wpisz hasło',
      'Sprawdź połączenie i spróbuj ponownie.',
      'Nieprawidłowy login lub hasło. Spróbuj ponownie.',
      'Zaczynamy  →',
    ],
    'ru': [
      'Привет,\nанглийский!',
      'Маленькие уроки. Большие приключения.',
      'С возвращением!',
      'Давай узнаем сегодня что-то новое.',
      'ЛОГИН',
      'Твой логин',
      'Введи логин',
      'ПАРОЛЬ',
      'Твой пароль',
      'Введи пароль',
      'Проверь подключение к интернету и попробуй снова.',
      'Неверный логин или пароль. Попробуй снова.',
      'Поехали  →',
    ],
    'uk': [
      'Привіт,\nанглійська!',
      'Маленькі уроки. Великі пригоди.',
      'З поверненням!',
      'Дізнаймося сьогодні щось нове.',
      'ЛОГІН',
      'Твій логін',
      'Введи логін',
      'ПАРОЛЬ',
      'Твій пароль',
      'Введи пароль',
      'Перевір підключення до інтернету та спробуй ще раз.',
      'Неправильний логін або пароль. Спробуй ще раз.',
      'Поїхали  →',
    ],
  };
}
