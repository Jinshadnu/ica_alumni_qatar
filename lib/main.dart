import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:ica_alumni_qatar/presentation/pages/splash/splash_page.dart';
import 'package:ica_alumni_qatar/presentation/providers/alumni_provider.dart';
import 'package:ica_alumni_qatar/presentation/providers/auth_provider.dart';
import 'package:ica_alumni_qatar/presentation/providers/career_provider.dart';
import 'package:ica_alumni_qatar/presentation/providers/excom_provider.dart';
import 'package:ica_alumni_qatar/presentation/providers/event_provider.dart';
import 'package:ica_alumni_qatar/presentation/providers/form_provider.dart';
import 'package:ica_alumni_qatar/presentation/providers/media_provider.dart';
import 'package:ica_alumni_qatar/presentation/providers/service_provider.dart';
import 'package:ica_alumni_qatar/presentation/providers/souq_provider.dart';
import 'package:ica_alumni_qatar/presentation/routes/app_router.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF388E3C); // Darker green from logo
    const accentGreen = Color(0xFF8BC34A); // Lighter green from logo
    const surface = Colors.white;
    const onSurface = Color(0xFF212121); // Darker text for readability

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AlumniProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => MediaProvider()),
        ChangeNotifierProvider(create: (_) => CareerProvider()),
        ChangeNotifierProvider(create: (_) => ExcomProvider()),
        ChangeNotifierProvider(create: (_) => FormProvider()),
        ChangeNotifierProvider(create: (_) => SouqProvider()),
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
      ],
      child: MaterialApp(
        title: 'ICA Alumni Qatar',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme(
            brightness: Brightness.light,
            primary: primaryGreen,
            onPrimary: Colors.white,
            secondary: accentGreen,
            onSecondary: Colors.white,
            surface: surface,
            onSurface: onSurface,
            surfaceContainer: Color(0xFFF3F4F6),
            surfaceContainerHighest: Color(0xFFE7E9EC),
            outline: Color(0xFFC7C5D0),
            outlineVariant: Color(0xFFE7E7EC),
            error: Color(0xFFBA1A1A),
            onError: Colors.white,
          ),
          scaffoldBackgroundColor: surface,
          appBarTheme: const AppBarTheme(
            backgroundColor: primaryGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: surface,
            selectedItemColor: primaryGreen,
            unselectedItemColor: Color(0xFF757575),
            type: BottomNavigationBarType.fixed,
            elevation: 8,
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryGreen,
              side: const BorderSide(color: primaryGreen),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: primaryGreen,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: primaryGreen, width: 1.5),
            ),
            labelStyle: const TextStyle(color: Color(0xFF757575)),
            prefixIconColor: const Color(0xFF757575),
          ),
          useMaterial3: true,
        ),
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: const SplashPage(),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'You have pushed the button this many times:',
            ),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
