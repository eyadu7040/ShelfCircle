import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'screens/auth.dart';
import 'screens/home.dart';
import 'screens/catalog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? problem;
  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    if (options.projectId.isEmpty)
      throw StateError('This build needs a Firebase project.');
    await Firebase.initializeApp(options: options);
  } catch (e) {
    problem = e.toString();
  }
  runApp(ProviderScope(child: ShelfCircle(problem: problem)));
}

class ShelfCircle extends StatelessWidget {
  final String? problem;
  const ShelfCircle({super.key, this.problem});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ShelfCircle',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff285546)),
      scaffoldBackgroundColor: const Color(0xfffaf8ef),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xfffaf8ef)),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    home: problem != null
        ? Builder(
            builder: (context) => Scaffold(
              appBar: AppBar(title: const Text('ShelfCircle')),
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Campus exchange is unavailable.'),
                    Text(problem!),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CatalogScreen(),
                        ),
                      ),
                      child: const Text('Browse the book catalog'),
                    ),
                  ],
                ),
              ),
            ),
          )
        : StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, s) {
              if (s.connectionState == ConnectionState.waiting)
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              return s.data == null
                  ? const AuthScreen()
                  : HomeScreen(key: ValueKey(s.data!.uid));
            },
          ),
  );
}
