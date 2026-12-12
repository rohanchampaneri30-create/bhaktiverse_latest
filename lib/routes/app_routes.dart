import 'package:get/get.dart';

import '../features/auth/forgot_password_view.dart';
import '../features/auth/login_view.dart';
import '../features/auth/register_view.dart';
import '../features/gita/gita_view.dart';
import '../features/home/home_view.dart';
import '../features/japa/japa_view.dart';
import '../features/meditation/meditation_view.dart';
import '../features/music/music_view.dart';
import '../features/profile/profile_view.dart';
import '../features/quiz/quiz_view.dart';
import '../features/splash/splash_view.dart';

class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const gita = '/gita';
  static const music = '/music';
  static const meditation = '/meditation';
  static const quiz = '/quiz';
  static const profile = '/profile';
  static const japa = '/japa';

  static final pages = [
    GetPage(name: splash, page: () => const SplashView()),
    GetPage(name: login, page: () => const LoginView()),
    GetPage(name: register, page: () => const RegisterView()),
    GetPage(name: forgotPassword, page: () => const ForgotPasswordView()),
    GetPage(name: home, page: () => const HomeView()),
    GetPage(name: gita, page: () => const GitaView()),
    GetPage(name: music, page: () => const MusicView()),
    GetPage(name: meditation, page: () => const MeditationView()),
    GetPage(name: quiz, page: () => const QuizView()),
    GetPage(name: profile, page: () => const ProfileView()),
    GetPage(name: japa, page: () => const JapaMalaView()),
  ];
}
