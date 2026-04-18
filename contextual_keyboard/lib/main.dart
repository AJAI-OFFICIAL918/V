import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/ai_provider.dart';
import 'providers/keyboard_provider.dart';
import 'features/keyboard/keyboard_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KeyboardApp());
}

class KeyboardApp extends StatelessWidget {
  const KeyboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AIProvider()),
        ChangeNotifierProvider(create: (_) => KeyboardProvider()),
      ],
      child: MaterialApp(
        title: 'Contextual AI Keyboard',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4A90D9),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        // Future enhancement: Determine if launched via MainActivity or KeyboardService
        // and route to the appropriate screen. For now, assume it's the Keyboard Service.
        // A standard approach is checking a MethodChannel initialization flag.
        builder: (context, child) {
          // If the app is launched as a keyboard, we want its background empty and layout tight
          return const Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: KeyboardView(), // Main keyboard interface
              ),
            ),
          );
        },
      ),
    );
  }
}
