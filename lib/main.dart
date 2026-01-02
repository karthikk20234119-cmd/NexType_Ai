import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nextype/theme.dart';
import 'package:nextype/nav.dart';
import 'package:nextype/providers/app_provider.dart';
import 'package:nextype/pages/system_keyboard_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp.router(
        title: 'NexType AI Keyboard',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: AppRouter.router,
      ),
    );
  }
}

@pragma('vm:entry-point')
void keyboardMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KeyboardApp());
}

class KeyboardApp extends StatelessWidget {
  const KeyboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'NexType Input',
        debugShowCheckedModeBanner: false,
        theme: darkTheme, // Force dark theme for consistency
        home: Material(child: SystemKeyboardPage()),
      ),
    );
  }
}
