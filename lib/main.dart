import 'package:flutter/material.dart';
import 'package:dertbuddy/Screens/avatar_controller.dart';
import 'package:dertbuddy/Screens/home_screen.dart';
import 'package:dertbuddy/Screens/login_screen.dart';
import 'package:dertbuddy/Screens/theme_controller.dart';
import 'package:dertbuddy/Screens/user_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppAvatarController.loadSavedAvatar();
  await UserSession.loadSession();
  await AppThemeController.loadSavedTheme(userId: UserSession.userId.value);
  runApp(const DertBuddy());
}

class DertBuddy extends StatelessWidget {
  const DertBuddy({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppThemeController.themeMode,
      builder: (context, currentMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            brightness: Brightness.light,
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF9EA2D8),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF9EA2D8),
          ),
          home: ValueListenableBuilder<int?>(
            valueListenable: UserSession.userId,
            builder: (context, userId, _) {
              if (userId != null && userId > 0) {
                return const HomeScreen();
              }
              return const LoginScreen();
            },
          ),
        );
      },
    );
  }
}
