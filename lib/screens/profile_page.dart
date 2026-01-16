import 'package:flutter/material.dart';
import 'package:project2/components/sell_stock.dart';
import 'package:project2/main.dart';

import '../domain/stock_data.dart';
import '../domain/stock_purchase.dart';
import '../main.dart'; // Pentru notificationService

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.title, required this.name});
  final String title;
  final String name;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  List<Map<String, dynamic>> userPurchases = [];
  double accountCash = 0;
  double stocksValue = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // ========== ÎNCARCĂ DIN FIREBASE ==========
      double cash = await firebaseService.getCash();
      List<Map<String, dynamic>> purchases =
          await firebaseService.getAllPurchases();

      // Calculează valoarea totală a acțiunilor
      double totalStocksValue = 0;
      for (var purchase in purchases) {
        String symbol = purchase['symbol'];
        int quantity = purchase['quantity'] ?? 0;

        StockData? stockData = StockDataBox.getData(symbol);
        if (stockData != null && stockData.data['close'] != null) {
          List<double> stockValues =
              (stockData.data['close'] as List<dynamic>).cast<double>();
          totalStocksValue += quantity * stockValues.last;
        }
      }

      setState(() {
        accountCash = cash;
        userPurchases = purchases;
        stocksValue = totalStocksValue;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() => _isLoading = false);
    }
  }

  final List<Map<String, dynamic>> stocks = [
    {'symbol': 'AAPL', 'acronym': 'AAPL', 'name': 'Apple Inc.'},
    {
      'symbol': 'IBM',
      'acronym': 'IBM',
      'name': 'International Business Machines Corporation'
    },
    {
      'symbol': 'HPE',
      'acronym': 'HPE',
      'name': 'Hewlett Packard Enterprise Company'
    },
    {'symbol': 'MSFT', 'acronym': 'MSFT', 'name': 'Microsoft Corporation'},
    {'symbol': 'ORCL', 'acronym': 'ORCL', 'name': 'Oracle Corporation'},
    {'symbol': 'GOOGL', 'acronym': 'GOOGL', 'name': 'Alphabet Inc.'},
    {'symbol': 'META', 'acronym': 'META', 'name': 'Meta Platforms, Inc.'},
    {'symbol': 'X', 'acronym': 'X', 'name': 'United States Steel Corporation'},
    {'symbol': 'INTC', 'acronym': 'INTC', 'name': 'Intel Corporation'},
    {'symbol': 'AMZN', 'acronym': 'AMZN', 'name': 'Amazon.com, Inc.'},
  ];

  @override
  Widget build(BuildContext context) {
    double accountValue = accountCash + stocksValue;
    Color accountValueColor =
        accountValue >= 100000 ? Colors.green : Colors.red;

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.green),
        ),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: Column(
          children: [
            // ========== HEADER CU INFO CONT ==========
            Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surfaceVariant
                    .withOpacity(0.3),
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).dividerColor,
                  ),
                ),
              ),
              child: Column(
                children: [
                  // Indicator Cloud Sync
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_done,
                          size: 16, color: Colors.green[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Synced with Firebase',
                        style:
                            TextStyle(fontSize: 12, color: Colors.green[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Account Value
                  RichText(
                    text: TextSpan(
                      text: 'Account Value: ',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: '\$${accountValue.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 17,
                            color: accountValueColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),

                  // Available Cash
                  RichText(
                    text: TextSpan(
                      text: 'Available Cash: ',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: '\$${accountCash.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),

                  // User info
                  const SizedBox(height: 8),
                  Text(
                    'Logged in as: ${widget.name}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            // ========== LISTA DE ACHIZIȚII ==========
            Expanded(
              child: userPurchases.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_bag_outlined,
                              size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            "No stocks yet",
                            style: TextStyle(
                                fontSize: 18, color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Buy some stocks to see them here",
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[400]),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: userPurchases.length,
                      separatorBuilder: (context, index) => const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Divider(
                            height: 0, color: Color.fromRGBO(230, 230, 230, 1)),
                      ),
                      itemBuilder: (context, index) {
                        Map<String, dynamic> purchase = userPurchases[index];
                        String symbol = purchase['symbol'] ?? '';
                        int quantity = purchase['quantity'] ?? 0;
                        double valueBought =
                            (purchase['valueBought'] as num?)?.toDouble() ??
                                0.0;

                        Map<String, dynamic> stock = stocks.firstWhere(
                          (element) => element['symbol'] == symbol,
                          orElse: () => {
                            'symbol': symbol,
                            'acronym': symbol,
                            'name': 'Unknown'
                          },
                        );
                        final String acronym = stock['acronym'];

                        StockData? stockData = StockDataBox.getData(symbol);

                        double currentGain = 0, currentValue = 0;
                        List<double>? stockValues;
                        if (stockData != null &&
                            stockData.data['close'] != null) {
                          stockValues =
                              (stockData.data['close'] as List<dynamic>)
                                  .cast<double>();
                          currentValue = quantity * stockValues.last;
                          currentGain = currentValue - valueBought;
                        }

                        Color textColor = currentGain > 0
                            ? Colors.green
                            : (currentGain < 0 ? Colors.red : Colors.grey);

                        return _buildPurchaseItem(
                          context: context,
                          symbol: symbol,
                          acronym: acronym,
                          quantity: quantity,
                          valueBought: valueBought,
                          stockValues: stockValues,
                          currentValue: currentValue,
                          currentGain: currentGain,
                          textColor: textColor,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurchaseItem({
    required BuildContext context,
    required String symbol,
    required String acronym,
    required int quantity,
    required double valueBought,
    required List<double>? stockValues,
    required double currentValue,
    required double currentGain,
    required Color textColor,
  }) {
    return GestureDetector(
      onTap: () async {
        // Dialog pentru vânzare
        int? soldQuantity = await showDialog<int>(
          context: context,
          builder: (context) => _SellDialogFirebase(
            symbol: symbol,
            quantity: quantity,
            valueBought: valueBought,
            currentPrice: stockValues?.last ?? 0,
          ),
        );

        if (soldQuantity != null && soldQuantity > 0) {
          double currentPrice = stockValues?.last ?? 0;
          double saleValue = soldQuantity * currentPrice;
          double costBasis = (valueBought / quantity) * soldQuantity;
          double profit = saleValue - costBasis;

          // Vinde prin Firebase
          bool success = await firebaseService.sellPurchase(
            symbol: symbol,
            quantityToSell: soldQuantity,
            currentPrice: currentPrice,
          );

          if (success) {
            // ⭐ TRIMITE NOTIFICARE DE VÂNZARE
            await notificationService.showSellNotification(
              symbol: symbol,
              quantity: soldQuantity,
              saleValue: saleValue,
              profit: profit,
            );

            _loadData(); // Reîncarcă datele
          }
        }
      },
      child: ListTile(
        leading: Image.asset(
          'assets/images/$symbol.png',
          width: 50,
          height: 50,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 50,
              height: 50,
              color: Colors.grey[300],
              child: const Icon(Icons.business, size: 30),
            );
          },
        ),
        title: Text(acronym),
        subtitle: Text(
          'Stocks: $quantity | \$${stockValues?.last.toStringAsFixed(2) ?? "N/A"}',
          style: const TextStyle(fontSize: 11),
        ),
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '\$${currentValue.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              '${currentGain >= 0 ? '+' : ''}\$${currentGain.toStringAsFixed(2)}  ${valueBought > 0 ? (currentGain / valueBought * 100).toStringAsFixed(2) : 0}%',
              style: TextStyle(
                  fontSize: 14, color: textColor, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== DIALOG PENTRU VÂNZARE (folosește Firebase) ==========
class _SellDialogFirebase extends StatefulWidget {
  final String symbol;
  final int quantity;
  final double valueBought;
  final double currentPrice;

  const _SellDialogFirebase({
    required this.symbol,
    required this.quantity,
    required this.valueBought,
    required this.currentPrice,
  });

  @override
  State<_SellDialogFirebase> createState() => _SellDialogFirebaseState();
}

class _SellDialogFirebaseState extends State<_SellDialogFirebase> {
  int _sellQuantity = 0;

  @override
  Widget build(BuildContext context) {
    double sellValue = _sellQuantity * widget.currentPrice;
    double costBasis = widget.quantity > 0
        ? (widget.valueBought / widget.quantity) * _sellQuantity
        : 0;
    double gain = sellValue - costBasis;

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Sell ${widget.symbol}'),
          Text('Own: ${widget.quantity}', style: const TextStyle(fontSize: 14)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Quantity to sell',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _sellQuantity = int.tryParse(value) ?? 0;
              });
            },
          ),
          if (_sellQuantity > 0) ...[
            const SizedBox(height: 16),
            Text('Sale Value: \$${sellValue.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Text(
              gain >= 0
                  ? 'Profit: +\$${gain.toStringAsFixed(2)}'
                  : 'Loss: -\$${(-gain).toStringAsFixed(2)}',
              style: TextStyle(
                color: gain >= 0 ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _sellQuantity > 0 && _sellQuantity <= widget.quantity
              ? () => Navigator.pop(context, _sellQuantity)
              : null,
          child: const Text('Sell'),
        ),
      ],
    );
  }
}
