import 'dart:async';
import 'package:rxdart/rxdart.dart';
import 'package:project2/domain/stock_data.dart';
import 'package:project2/domain/utils.dart';

/// StockService - Serviciu care gestionează datele acțiunilor folosind Stream-uri
///
/// CE ESTE UN STREAM?
/// Un stream e ca un "tub" prin care curg date. Te abonezi la tub și primești
/// automat fiecare dată nouă care trece prin el.
///
/// CE ESTE BehaviorSubject?
/// E un tip special de stream (din rxdart) care:
/// 1. Ține minte ultima valoare emisă
/// 2. Când te abonezi, primești imediat ultima valoare (nu aștepți)
/// 3. Poți adăuga valori noi oricând cu .add()

class StockService {
  // ========== SINGLETON PATTERN ==========
  // Facem serviciul "singleton" = există O SINGURĂ instanță în toată aplicația
  // De ce? Ca toate părțile aplicației să folosească ACELAȘI stream de date

  static final StockService _instance = StockService._internal();

  // Când scrii StockService(), primești mereu aceeași instanță
  factory StockService() => _instance;

  // Constructor privat (nu poate fi apelat din exterior)
  StockService._internal();

  // ========== STREAM-URILE ==========

  /// Stream pentru LISTA de acțiuni (cele 10 companii)
  /// BehaviorSubject<List<StockData>> înseamnă: "un stream care emite liste de StockData"
  final BehaviorSubject<List<StockData>> _stockListSubject =
      BehaviorSubject<List<StockData>>.seeded(
          []); // .seeded([]) = valoare inițială goală

  /// Stream pentru CASH-ul disponibil
  final BehaviorSubject<double> _cashSubject =
      BehaviorSubject<double>.seeded(0.0);

  /// Stream pentru ACHIZIȚIILE utilizatorului
  final BehaviorSubject<List<Map<String, dynamic>>> _purchasesSubject =
      BehaviorSubject<List<Map<String, dynamic>>>.seeded([]);

  // ========== GETTERS PENTRU STREAM-URI ==========
  // Expunem stream-urile ca "read-only" (nu poate nimeni să le modifice direct)

  /// Stream-ul pentru lista de acțiuni - folosit cu StreamBuilder în UI
  Stream<List<StockData>> get stockListStream => _stockListSubject.stream;

  /// Stream-ul pentru cash
  Stream<double> get cashStream => _cashSubject.stream;

  /// Stream-ul pentru achiziții
  Stream<List<Map<String, dynamic>>> get purchasesStream =>
      _purchasesSubject.stream;

  /// Ultima valoare din stream (pentru acces sincron când ai nevoie)
  List<StockData> get currentStockList => _stockListSubject.value;
  double get currentCash => _cashSubject.value;

  // ========== TIMER PENTRU AUTO-REFRESH ==========
  Timer? _refreshTimer;

  // ========== LISTA DE SIMBOLURI ==========
  final List<String> _symbols = [
    'AAPL',
    'IBM',
    'HPE',
    'MSFT',
    'ORCL',
    'GOOGL',
    'META',
    'X',
    'INTC',
    'AMZN'
  ];

  // ========== METODELE PRINCIPALE ==========

  /// Inițializează serviciul - apelat o singură dată la pornirea aplicației
  Future<void> initialize() async {
    print('📊 StockService: Initializing...');

    // Încarcă datele inițiale
    await fetchAllStocks();

    // Pornește actualizarea automată la fiecare 15 secunde
    startAutoRefresh();

    print('✅ StockService: Initialized successfully');
  }

  /// Oprește serviciul și eliberează resursele
  void dispose() {
    _refreshTimer?.cancel();
    _stockListSubject.close();
    _cashSubject.close();
    _purchasesSubject.close();
    print('🛑 StockService: Disposed');
  }

  /// Pornește actualizarea automată
  void startAutoRefresh() {
    // Anulează timer-ul vechi dacă există
    _refreshTimer?.cancel();

    // Creează un timer nou care se execută la fiecare 15 secunde
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      print('🔄 StockService: Auto-refreshing stock data...');
      fetchAllStocks();
    });
  }

  /// Oprește actualizarea automată
  void stopAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  /// Încarcă datele pentru TOATE acțiunile
  Future<void> fetchAllStocks() async {
    List<StockData> stockList = [];

    for (String symbol in _symbols) {
      try {
        // Ia datele de pe internet (sau fallback)
        Map<dynamic, dynamic> data = await fetchStockData(symbol);

        // Creează obiectul StockData
        StockData stockData = StockData(symbol: symbol, data: data);

        // Salvează și în Hive (pentru persistență)
        StockDataBox.addData(stockData);

        // Adaugă în lista temporară
        stockList.add(stockData);
      } catch (e) {
        print('❌ Error fetching $symbol: $e');

        // Încearcă să ia din cache (Hive)
        StockData? cached = StockDataBox.getData(symbol);
        if (cached != null) {
          stockList.add(cached);
        }
      }
    }

    // ========== AICI E MAGIA STREAM-URILOR! ==========
    // Când adăugăm date în subject, TOȚI cei abonați primesc automat update
    _stockListSubject.add(stockList);

    print('📈 StockService: Emitted ${stockList.length} stocks to stream');
  }

  /// Actualizează cash-ul în stream
  void updateCash(double newCash) {
    _cashSubject.add(newCash);
    print('💰 StockService: Cash updated to \$${newCash.toStringAsFixed(2)}');
  }

  /// Obține datele pentru un singur simbol
  StockData? getStockData(String symbol) {
    try {
      return currentStockList.firstWhere((stock) => stock.symbol == symbol);
    } catch (e) {
      // Dacă nu e în stream, încearcă din Hive
      return StockDataBox.getData(symbol);
    }
  }

  /// Forțează un refresh manual (pentru pull-to-refresh)
  Future<void> refresh() async {
    print('🔃 StockService: Manual refresh triggered');
    await fetchAllStocks();
  }
}
