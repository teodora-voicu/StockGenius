import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

/// API key-ul de la Financial Modeling Prep
const String _fmpApiKey = 'EsIC9ArpvD8TziXWvAI0J63pxwPeCjY5';

/// Random generator pentru variația prețurilor
final Random _random = Random();

/// Prețuri de bază pentru fallback (valori medii realiste)
const Map<String, double> kBasePrices = {
  'AAPL': 195.0,
  'IBM': 175.0,
  'HPE': 17.0,
  'MSFT': 415.0,
  'ORCL': 122.0,
  'GOOGL': 155.0,
  'META': 345.0,
  'X': 33.5,
  'INTC': 39.0,
  'AMZN': 182.0,
};

/// Generează o variație aleatorie între -maxPercent și +maxPercent
double _randomVariation(double basePrice, {double maxPercent = 2.0}) {
  // Generează un număr între -maxPercent și +maxPercent
  double percentChange = (_random.nextDouble() * 2 - 1) * maxPercent;
  return basePrice * (1 + percentChange / 100);
}

/// Generează 7 zile de prețuri cu trend și variație
List<double> _generatePriceHistory(String symbol) {
  double basePrice = kBasePrices[symbol] ?? 100.0;
  List<double> prices = [];
  
  // Generează un trend ușor (pozitiv sau negativ)
  double trendDirection = _random.nextBool() ? 1.0 : -1.0;
  double trendStrength = _random.nextDouble() * 0.5; // 0-0.5% per zi
  
  double currentPrice = basePrice * (1 - trendDirection * trendStrength * 3.5 / 100);
  
  for (int i = 0; i < 7; i++) {
    // Adaugă variație zilnică
    double dailyVariation = (_random.nextDouble() * 2 - 1) * 1.5; // ±1.5%
    currentPrice = currentPrice * (1 + (trendDirection * trendStrength + dailyVariation) / 100);
    
    // Rotunjim la 2 zecimale
    prices.add(double.parse(currentPrice.toStringAsFixed(2)));
  }
  
  return prices;
}

/// Cache pentru prețurile generate (se regenerează la fiecare apel)
Map<String, List<double>> _cachedFallbackPrices = {};
DateTime _lastGenerated = DateTime.now().subtract(const Duration(hours: 1));

/// Obține prețuri fallback cu variație
Map<String, List<double>> get kFallbackClosePrices {
  // Regenerează prețurile dacă au trecut mai mult de 10 secunde
  if (DateTime.now().difference(_lastGenerated).inSeconds > 10) {
    _cachedFallbackPrices = {
      for (var symbol in kBasePrices.keys) symbol: _generatePriceHistory(symbol)
    };
    _lastGenerated = DateTime.now();
    print('🔄 Fallback prices regenerated with new variations');
  }
  return _cachedFallbackPrices;
}

/// Ia prețurile pentru un simbol de pe Financial Modeling Prep API
Future<Map<dynamic, dynamic>> fetchStockData(String symbol) async {
  final String url =
      'https://financialmodelingprep.com/api/v3/historical-price-full/$symbol?apikey=$_fmpApiKey';

  try {
    final response = await http.get(Uri.parse(url)).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        print('⏱️ Timeout for $symbol');
        throw Exception('Timeout');
      },
    );

    print('📡 HTTP ${response.statusCode} for $symbol');

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body) as Map<String, dynamic>;
      final List<dynamic>? historical = decoded['historical'] as List<dynamic>?;

      if (historical != null && historical.isNotEmpty) {
        final List<double> closes = historical
            .take(7)
            .map<double>((day) => (day['close'] as num).toDouble())
            .toList()
            .reversed
            .toList();

        print('✅ Real data for $symbol: $closes');
        return {'close': closes};
      }
    } else if (response.statusCode == 403) {
      print('🔒 HTTP 403 for $symbol - API limit reached or invalid key');
    }
  } catch (e) {
    print('❌ Error fetching $symbol: $e');
  }

  // Fallback cu variație
  print('📦 Using fallback for $symbol');
  final fallback = kFallbackClosePrices[symbol] ?? _generatePriceHistory(symbol);
  return {'close': fallback};
}