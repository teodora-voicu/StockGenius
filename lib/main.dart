import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:project2/components/app_bar.dart';
import 'package:project2/components/nav_app_bar.dart';
import 'package:project2/domain/firebase_service.dart';
import 'package:project2/domain/stock_purchase.dart';
import 'package:project2/domain/stock_service.dart';
import 'package:project2/screens/firebase_auth_page.dart';
import 'package:project2/screens/home_page.dart';
import 'package:project2/screens/profile_page.dart';
import 'domain/stock_data.dart';
import 'package:project2/domain/notification_service.dart';

String userName = '';
bool loggedIn = false;

// Instanțe globale ale serviciilor
final StockService stockService = StockService();
final FirebaseService firebaseService = FirebaseService();
final NotificationService notificationService = NotificationService();

// ========== SCHIMBĂ ASTA LA true PENTRU A FORȚA SIGN OUT ==========
const bool FORCE_SIGN_OUT = true; // Pune true când vrei să te deloghezi
// ==================================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inițializare Firebase
  await FirebaseService.initialize();

  // ========== FORȚEAZĂ SIGN OUT DACĂ E SETAT ==========
  if (FORCE_SIGN_OUT) {
    print('🚨 FORCE_SIGN_OUT is enabled - signing out...');
    await firebaseService.signOut();
  }

  // Inițializare Hive
  await Hive.initFlutter();
  await Hive.openBox<double>('accountCash');
  await StockDataBox.init();
  await StockPurchaseBox.init();

  // Inițializare StockService
  await stockService.initialize();
  await notificationService.initialize();

  // Verifică dacă e logat
  if (firebaseService.isLoggedIn && !FORCE_SIGN_OUT) {
    print('🔐 User already logged in: ${firebaseService.currentUser?.email}');
    userName = await firebaseService.getUserName();
    loggedIn = true;
    print('👤 User name: $userName');
  } else {
    print('🔓 No user logged in');
    loggedIn = false;
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  // Asta permite schimbarea temei din orice parte a aplicației
  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // ⭐ STAREA TEMEI: light sau dark
  ThemeMode _themeMode = ThemeMode.light;

  // ⭐ GETTER PENTRU A VERIFICA MODUL CURENT
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // ⭐ FUNCȚIE PENTRU A SCHIMBA TEMA
  void toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STOCK GENIUS',
      debugShowCheckedModeBanner: false,

      // ⭐ TEMA LIGHT (ziua)
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF444444),
        ),
      ),

      // ⭐ TEMA DARK (noaptea)
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
        ),
      ),

      // ⭐ MODUL CURENT (light/dark/system)
      themeMode: _themeMode,

      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController(initialPage: 0);

  @override
  void dispose() {
    _pageController.dispose();
    stockService.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dacă nu e logat, arată pagina de autentificare
    if (!loggedIn) {
      return FirebaseAuthPage(
        onAuthSuccess: (name) {
          print('✅ Auth success callback, name: $name');
          setState(() {
            userName = name;
            loggedIn = true;
          });
        },
      );
    }

    // Aplicația principală
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'STOCK GENIUS',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w400,
            letterSpacing: 2.20,
          ),
        ),
        actions: [
          // ⭐ BUTON DARK MODE
          IconButton(
            icon: Icon(
              MyApp.of(context)?.isDarkMode ?? false
                  ? Icons.light_mode // Soare când e dark
                  : Icons.dark_mode, // Lună când e light
            ),
            onPressed: () {
              MyApp.of(context)?.toggleTheme();
            },
            tooltip: 'Toggle Dark Mode',
          ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: <Widget>[
          const MyHomePage(title: 'STOCK LIST', accountCreated: true),
          ProfilePage(title: 'My Stocks', name: userName),
        ],
      ),
      bottomNavigationBar: NavAppBar(
        currentIndex: _selectedIndex,
        pageController: _pageController,
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: () async {
          bool? confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Sign Out'),
              content:
                  Text('Sign out from ${firebaseService.currentUser?.email}?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Sign Out'),
                ),
              ],
            ),
          );

          if (confirm == true) {
            await firebaseService.signOut();
            _showMessage('Signed out successfully');
            setState(() {
              loggedIn = false;
              userName = '';
            });
          }
        },
        backgroundColor: Colors.red[100],
        child: const Icon(Icons.logout, color: Colors.red),
      ),
    );
  }
}
