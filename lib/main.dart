import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/font%20slider/font_size_provider.dart';
import 'package:grad3/models/patient_model.dart';
import 'package:grad3/patient/forget%20Password/reset_password.dart';
import 'package:grad3/signUp/signUpAs.dart';
import 'package:provider/provider.dart';

// 1. Define the navigatorKey globally
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => FontSizeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _appLinks = AppLinks();
  final Patient _startupPatient = Patient(
    name: 'Patient',
    patientId: '',
    email: '',
    password: '',
    age: 0,
    gender: '',
    phone: '',
    city: '',
    address: '',
    hospitalAddress: '',
    chronicDiseases: '',
  );

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  void _initDeepLinks() async {
    // Handle links when app is in background/foreground
    _appLinks.uriLinkStream.listen((uri) {
      debugPrint("Foreground Link: $uri");
      _navigateBasedOnUri(uri);
    });

    // Handle the "Cold Start" (when app was closed)
    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      await Future.delayed(const Duration(milliseconds: 500));
      debugPrint("Cold Start Link: $initialUri");
      _navigateBasedOnUri(initialUri);
    }
  }

  void _navigateBasedOnUri(Uri uri) {
    debugPrint("Checking path: ${uri.path}");
    // Match the path you put in your AndroidManifest
    if (uri.scheme == 'alzaware' && uri.host == 'resetpassword') {
      // Navigate using the global key
      navigatorKey.currentState?.pushNamed(
        '/reset-password',
        arguments: uri, // Pass the whole URI so the screen can extract the token
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep your font scaling logic here
    final scale = context.watch<FontSizeProvider>().scale;

    return MaterialApp(
      navigatorKey: navigatorKey, // PLUG IN THE KEY
      debugShowCheckedModeBanner: false,
      title: 'AlzAware',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kTextPrimary),
        scaffoldBackgroundColor: kPrimary,
        appBarTheme: const AppBarTheme(
          backgroundColor: kTextPrimary,
          foregroundColor: Colors.white,
          iconTheme: IconThemeData(color: Colors.white),
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kAccent,
            foregroundColor: Colors.white,
          ),
        ),
        fontFamily: GoogleFonts.poppins().fontFamily,
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaleFactor: scale,
          ),
          child: child!,
        );
      },
      // Launch directly into the patient home page.
      initialRoute: '/',
      routes: {
        '/': (context) => SignUpAsPage(),
        '/reset-password': (context) => const ResetPasswordScreen(),
      },
    );
  }
}