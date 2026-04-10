import 'package:flutter/material.dart';
import '../screens/onboarding_screen.dart';
import '../screens/published_stories_screen.dart';
import '../screens/your_worlds_screen.dart';
import '../screens/create_world_screen.dart';
import '../screens/choose_characters_screen.dart';
import '../screens/password_reset_screen.dart';
import '../screens/set_new_password_screen.dart';
import '../screens/login_screen.dart';
import '../screens/create_account_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/check_your_mail_screen.dart';

class AppRoutes {
  static const onboarding = '/';
  static const published = '/published';
  static const yourWorlds = '/your-worlds';
  static const createWorld = '/create-world';
  static const chooseCharacters = '/choose-characters';
  static const passwordReset = '/password-reset';
  static const setNewPassword = '/set-new-password';
  static const login = '/login';
  static const createAccount = '/create-account';
  static const forgotPassword = '/forgot-password';
  static const checkYourMail = '/check-your-mail';

  static final Map<String, WidgetBuilder> routes = {
    onboarding: (_) => const OnboardingScreen(),
    published: (_) => const PublishedStoriesScreen(),
    yourWorlds: (_) => const YourWorldsScreen(),
    createWorld: (_) => const CreateWorldScreen(),
    passwordReset: (_) => const PasswordResetScreen(),
    setNewPassword: (_) => const SetNewPasswordScreen(),
    login: (_) => const LoginPage(),
    createAccount: (_) => const CreateAccountPage(),
    forgotPassword: (_) => const ForgotPasswordPage(),
    checkYourMail: (_) => const CheckYourMailPage(),

    // ← FIXED: reads world from navigation arguments
    chooseCharacters: (context) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ??
          {};
      final world = args['world'] as Map<String, dynamic>? ?? {};
      return ChooseCharactersScreen(
        worldId: world['id']?.toString() ?? '',
        world: world,
      );
    },
  };
}
