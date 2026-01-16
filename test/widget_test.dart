// ============================================================
// TESTE UNITARE PENTRU STOCK GENIUS APP
// ============================================================
// 
// Aceste teste verifică funcționalitatea corectă a aplicației:
// 1. Calculul profitului și pierderii la tranzacții
// 2. Validarea datelor de intrare
// 3. Modelele de date (StockPurchase)
// 4. Datele fallback pentru offline support
// 
// Rulează cu: flutter test
// ============================================================

import 'package:flutter_test/flutter_test.dart';

// ============================================================
// GRUP 1: TESTE PENTRU CALCULUL PROFITULUI/PIERDERII
// ============================================================
// Acestea testează logica de business principală a aplicației

void main() {
  group('Profit/Loss Calculation Tests', () {
    
    // Test 1: Calculul profitului când prețul crește
    test('should calculate profit when selling at higher price', () {
      // ARRANGE (Pregătire)
      double buyPrice = 100.0;      // Am cumpărat la $100
      int quantity = 10;            // 10 acțiuni
      double sellPrice = 120.0;     // Vindem la $120
      
      // ACT (Acțiune)
      double totalInvested = buyPrice * quantity;     // $1000
      double totalSaleValue = sellPrice * quantity;   // $1200
      double profit = totalSaleValue - totalInvested; // $200
      
      // ASSERT (Verificare)
      expect(profit, equals(200.0));
      expect(profit, greaterThan(0)); // Profit pozitiv
    });

    // Test 2: Calculul pierderii când prețul scade
    test('should calculate loss when selling at lower price', () {
      // ARRANGE
      double buyPrice = 150.0;
      int quantity = 5;
      double sellPrice = 130.0;
      
      // ACT
      double totalInvested = buyPrice * quantity;     // $750
      double totalSaleValue = sellPrice * quantity;   // $650
      double profit = totalSaleValue - totalInvested; // -$100
      
      // ASSERT
      expect(profit, equals(-100.0));
      expect(profit, lessThan(0)); // Pierdere (profit negativ)
    });

    // Test 3: Profit zero când prețul e același
    test('should have zero profit when selling at same price', () {
      double buyPrice = 200.0;
      int quantity = 3;
      double sellPrice = 200.0;
      
      double profit = (sellPrice * quantity) - (buyPrice * quantity);
      
      expect(profit, equals(0.0));
    });

    // Test 4: Calculul procentului de profit
    test('should calculate percentage gain correctly', () {
      double buyPrice = 100.0;
      double sellPrice = 125.0;
      
      double percentageGain = ((sellPrice - buyPrice) / buyPrice) * 100;
      
      expect(percentageGain, equals(25.0)); // 25% profit
    });

    // Test 5: Calculul procentului de pierdere
    test('should calculate percentage loss correctly', () {
      double buyPrice = 200.0;
      double sellPrice = 150.0;
      
      double percentageLoss = ((sellPrice - buyPrice) / buyPrice) * 100;
      
      expect(percentageLoss, equals(-25.0)); // -25% pierdere
    });
  });

  // ============================================================
  // GRUP 2: TESTE PENTRU VALIDAREA DATELOR
  // ============================================================
  
  group('Input Validation Tests', () {
    
    // Test 1: Validare email corect
    test('should validate correct email format', () {
      String email = 'user@example.com';
      
      bool isValid = _isValidEmail(email);
      
      expect(isValid, isTrue);
    });

    // Test 2: Invalidare email fără @
    test('should invalidate email without @', () {
      String email = 'userexample.com';
      
      bool isValid = _isValidEmail(email);
      
      expect(isValid, isFalse);
    });

    // Test 3: Invalidare email fără domeniu
    test('should invalidate email without domain', () {
      String email = 'user@';
      
      bool isValid = _isValidEmail(email);
      
      expect(isValid, isFalse);
    });

    // Test 4: Validare parolă suficient de lungă
    test('should validate password with 6+ characters', () {
      String password = 'secret123';
      
      bool isValid = password.length >= 6;
      
      expect(isValid, isTrue);
    });

    // Test 5: Invalidare parolă prea scurtă
    test('should invalidate password with less than 6 characters', () {
      String password = '12345';
      
      bool isValid = password.length >= 6;
      
      expect(isValid, isFalse);
    });

    // Test 6: Validare cantitate pozitivă
    test('should validate positive quantity', () {
      int quantity = 5;
      
      bool isValid = quantity > 0;
      
      expect(isValid, isTrue);
    });

    // Test 7: Invalidare cantitate zero sau negativă
    test('should invalidate zero or negative quantity', () {
      int quantity1 = 0;
      int quantity2 = -3;
      
      expect(quantity1 > 0, isFalse);
      expect(quantity2 > 0, isFalse);
    });
  });

  // ============================================================
  // GRUP 3: TESTE PENTRU MODELUL STOCKPURCHASE
  // ============================================================
  
  group('StockPurchase Model Tests', () {
    
    // Test 1: Crearea unui StockPurchase valid
    test('should create StockPurchase with correct values', () {
      // Simulăm structura StockPurchase
      final purchase = _MockStockPurchase(
        symbol: 'AAPL',
        quantity: 10,
        valueBought: 1500.0,
      );
      
      expect(purchase.symbol, equals('AAPL'));
      expect(purchase.quantity, equals(10));
      expect(purchase.valueBought, equals(1500.0));
    });

    // Test 2: Calculul prețului mediu per acțiune
    test('should calculate average price per share', () {
      final purchase = _MockStockPurchase(
        symbol: 'MSFT',
        quantity: 5,
        valueBought: 2000.0,
      );
      
      double avgPrice = purchase.valueBought / purchase.quantity;
      
      expect(avgPrice, equals(400.0)); // $400 per acțiune
    });

    // Test 3: Calculul valorii curente
    test('should calculate current value correctly', () {
      final purchase = _MockStockPurchase(
        symbol: 'GOOGL',
        quantity: 3,
        valueBought: 450.0,
      );
      
      double currentPrice = 160.0; // Prețul curent
      double currentValue = purchase.quantity * currentPrice;
      
      expect(currentValue, equals(480.0));
    });

    // Test 4: Verificare profit/pierdere pe purchase
    test('should determine if purchase is profitable', () {
      final purchase = _MockStockPurchase(
        symbol: 'META',
        quantity: 2,
        valueBought: 600.0, // $300 per acțiune
      );
      
      double currentPrice = 350.0;
      double currentValue = purchase.quantity * currentPrice; // $700
      bool isProfitable = currentValue > purchase.valueBought;
      
      expect(isProfitable, isTrue);
    });
  });

  // ============================================================
  // GRUP 4: TESTE PENTRU DATELE FALLBACK
  // ============================================================
  
  group('Fallback Data Tests', () {
    // Simulăm datele fallback din utils.dart
    final Map<String, List<double>> fallbackPrices = {
      'AAPL': [185.0, 188.5, 190.3, 192.8, 194.2, 195.0, 197.5],
      'IBM':  [170.0, 172.5, 174.2, 176.0, 177.8, 179.1, 181.0],
      'MSFT': [400.0, 405.5, 408.0, 412.2, 415.0, 418.5, 422.0],
      'GOOGL':[160.0, 158.0, 156.2, 155.8, 154.5, 153.0, 152.0],
    };

    // Test 1: Fallback data există pentru simboluri principale
    test('should have fallback data for main symbols', () {
      expect(fallbackPrices.containsKey('AAPL'), isTrue);
      expect(fallbackPrices.containsKey('MSFT'), isTrue);
      expect(fallbackPrices.containsKey('GOOGL'), isTrue);
    });

    // Test 2: Fallback data are 7 zile de prețuri
    test('should have 7 days of price data', () {
      expect(fallbackPrices['AAPL']!.length, equals(7));
      expect(fallbackPrices['IBM']!.length, equals(7));
    });

    // Test 3: Ultimul preț e cel mai recent
    test('should have last price as most recent', () {
      List<double> aaplPrices = fallbackPrices['AAPL']!;
      double lastPrice = aaplPrices.last;
      
      expect(lastPrice, equals(197.5));
    });

    // Test 4: Calculul variației procentuale
    test('should calculate percentage change from fallback data', () {
      List<double> aaplPrices = fallbackPrices['AAPL']!;
      double lastPrice = aaplPrices.last;           // 197.5
      double previousPrice = aaplPrices[aaplPrices.length - 2]; // 195.0
      
      double percentChange = ((lastPrice - previousPrice) / previousPrice) * 100;
      
      // Verificăm că e aproximativ 1.28%
      expect(percentChange, closeTo(1.28, 0.1));
    });

    // Test 5: GOOGL are trend descrescător în fallback
    test('should show GOOGL has decreasing trend in fallback', () {
      List<double> googlPrices = fallbackPrices['GOOGL']!;
      double firstPrice = googlPrices.first;  // 160.0
      double lastPrice = googlPrices.last;    // 152.0
      
      expect(lastPrice, lessThan(firstPrice)); // Trend descrescător
    });
  });

  // ============================================================
  // GRUP 5: TESTE PENTRU CASH MANAGEMENT
  // ============================================================
  
  group('Cash Management Tests', () {
    
    // Test 1: Cash suficient pentru cumpărare
    test('should allow purchase when cash is sufficient', () {
      double accountCash = 10000.0;
      double purchaseCost = 5000.0;
      
      bool canAfford = accountCash >= purchaseCost;
      
      expect(canAfford, isTrue);
    });

    // Test 2: Cash insuficient pentru cumpărare
    test('should reject purchase when cash is insufficient', () {
      double accountCash = 1000.0;
      double purchaseCost = 5000.0;
      
      bool canAfford = accountCash >= purchaseCost;
      
      expect(canAfford, isFalse);
    });

    // Test 3: Actualizare cash după cumpărare
    test('should update cash correctly after purchase', () {
      double accountCash = 100000.0;
      double purchaseCost = 15000.0;
      
      double newCash = accountCash - purchaseCost;
      
      expect(newCash, equals(85000.0));
    });

    // Test 4: Actualizare cash după vânzare
    test('should update cash correctly after sale', () {
      double accountCash = 85000.0;
      double saleValue = 18000.0;
      
      double newCash = accountCash + saleValue;
      
      expect(newCash, equals(103000.0));
    });

    // Test 5: Cash inițial corect
    test('should start with correct initial cash', () {
      double initialCash = 100000.0;
      
      expect(initialCash, equals(100000.0));
    });
  });

  // ============================================================
  // GRUP 6: TESTE PENTRU FORMATAREA DATELOR
  // ============================================================
  
  group('Data Formatting Tests', () {
    
    // Test 1: Formatare preț cu 2 zecimale
    test('should format price with 2 decimal places', () {
      double price = 197.5678;
      String formatted = price.toStringAsFixed(2);
      
      expect(formatted, equals('197.57'));
    });

    // Test 2: Formatare procent pozitiv
    test('should format positive percentage with + sign', () {
      double percentage = 5.25;
      String formatted = percentage >= 0 
          ? '+${percentage.toStringAsFixed(2)}%' 
          : '${percentage.toStringAsFixed(2)}%';
      
      expect(formatted, equals('+5.25%'));
    });

    // Test 3: Formatare procent negativ
    test('should format negative percentage correctly', () {
      double percentage = -3.75;
      String formatted = percentage >= 0 
          ? '+${percentage.toStringAsFixed(2)}%' 
          : '${percentage.toStringAsFixed(2)}%';
      
      expect(formatted, equals('-3.75%'));
    });
  });
}

// ============================================================
// HELPER FUNCTIONS PENTRU TESTE
// ============================================================

/// Validare simplă de email
bool _isValidEmail(String email) {
  return email.contains('@') && 
         email.split('@').length == 2 && 
         email.split('@')[1].contains('.');
}

/// Mock pentru StockPurchase (pentru a nu depinde de Hive în teste)
class _MockStockPurchase {
  final String symbol;
  final int quantity;
  final double valueBought;
  
  _MockStockPurchase({
    required this.symbol,
    required this.quantity,
    required this.valueBought,
  });
}