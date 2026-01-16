// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:project2/main.dart'; // Pentru stockService
import 'package:project2/screens/stock_graph_page.dart';
import '../components/buy_stocks_dialog.dart';
import '../components/snackbars.dart';
import '../domain/stock_data.dart';
import '../domain/stock_purchase.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage(
      {super.key, required this.title, required this.accountCreated});
  final String title;
  final bool accountCreated;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? selectedSymbol1;
  String? selectedSymbol2;
  bool isComparing = false;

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
    return Scaffold(
      // ========== NOU: StreamBuilder înlocuiește vechea logică ==========
      // StreamBuilder "ascultă" stream-ul și reconstruiește UI-ul automat
      // când vin date noi
      body: StreamBuilder<List<StockData>>(
        // 1. Conectăm la stream-ul din StockService
        stream: stockService.stockListStream,

        // 2. builder se apelează de fiecare dată când vin date noi
        builder: (context, snapshot) {
          // ========== GESTIONAREA STĂRILOR STREAM-ULUI ==========

          // Stare 1: Așteaptă date (loading)
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.green),
                  SizedBox(height: 16),
                  Text('Loading stock data...'),
                ],
              ),
            );
          }

          // Stare 2: Eroare
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => stockService.refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Stare 3: Avem date!
          // snapshot.data conține List<StockData> din stream
          final List<StockData> stockDataList = snapshot.data ?? [];

          // Construim lista vizuală
          return RefreshIndicator(
            // Pull-to-refresh folosește StockService
            onRefresh: () => stockService.refresh(),
            child: ListView.separated(
              itemCount: stocks.length,
              separatorBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Divider(
                  height: 0,
                  color: Theme.of(context).dividerColor,
                ),
              ),
              itemBuilder: (context, index) {
                final stock = stocks[index];
                final String symbol = stock['symbol'];
                final String acronym = stock['acronym'];
                final String name = stock['name'];

                // ========== NOU: Căutăm datele în lista din stream ==========
                StockData? stockData;
                try {
                  stockData = stockDataList.firstWhere(
                    (s) => s.symbol == symbol,
                  );
                } catch (e) {
                  // Dacă nu găsim în stream, încercăm din Hive
                  stockData = StockDataBox.getData(symbol);
                }

                // Calculăm prețurile și diferența procentuală
                double lastClosePrice = 0.0;
                double previousClosePrice = 0.0;
                double percentageDiff = 0.0;

                if (stockData != null && stockData.data['close'] != null) {
                  List<dynamic> closes = stockData.data['close'];
                  if (closes.length >= 2) {
                    lastClosePrice =
                        (closes[closes.length - 1] as num).toDouble();
                    previousClosePrice =
                        (closes[closes.length - 2] as num).toDouble();
                    if (previousClosePrice != 0) {
                      percentageDiff = ((lastClosePrice - previousClosePrice) /
                              previousClosePrice) *
                          100;
                    }
                  }
                }

                lastClosePrice =
                    double.parse(lastClosePrice.toStringAsFixed(2));
                Color diffColor =
                    percentageDiff >= 0 ? Colors.green : Colors.red;

                return Column(
                  children: [
                    if (isComparing && index == 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 5, bottom: 10),
                        child: Text(
                            'Select another stock to compare with $selectedSymbol1'),
                      ),
                    GestureDetector(
                      onTap: () {
                        if (!isComparing) {
                          setState(() {
                            selectedSymbol1 = stock['symbol'];
                          });
                          if (stockData != null) {
                            _showStockBottomSheet(symbol, stockData);
                          }
                        } else if (isComparing &&
                            selectedSymbol1 != stock['symbol']) {
                          setState(() {
                            selectedSymbol2 = stock['symbol'];
                            isComparing = false;
                          });

                          StockData? stockData1 =
                              stockService.getStockData(selectedSymbol1!);
                          StockData? stockData2 =
                              stockService.getStockData(selectedSymbol2!);
                          showComparison(stockData1, stockData2);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            ErrorSnackbar(
                              errorText: "Cannot compare the same stock.",
                              context: context,
                            ),
                          );
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10.0, horizontal: 15),
                        child: Container(
                          color: Colors.transparent,
                          child: Row(
                            children: [
                              Image.asset(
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
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      acronym,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      name,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: 20, right: 5),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '\$$lastClosePrice',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15),
                                    ),
                                    // ========== NOU: Indicator vizual că datele sunt "live" ==========
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${percentageDiff >= 0 ? '+' : ''}${percentageDiff.toStringAsFixed(2)}%',
                                          style: TextStyle(
                                              color: diffColor, fontSize: 15),
                                        ),
                                        const SizedBox(width: 4),
                                        // Punct verde care indică conexiunea la stream
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: Colors.green,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _showStockBottomSheet(String symbol, StockData stockData) {
    List<double>? stockValues =
        (stockData.data['close'] as List<dynamic>).cast<double>();
    double stockValue = stockValues.last;
    print("stockValue $stockValue");

    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) {
        return SizedBox(
          height: 550,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              StockGraph(
                selectedSymbol1: symbol,
                selectedName1: stocks.firstWhere(
                    (element) => element['symbol'] == symbol)['name'] as String,
                selectedSymbol2: selectedSymbol2,
                selectedName2: selectedSymbol2 != null
                    ? stocks.firstWhere((element) =>
                        element['symbol'] == selectedSymbol2)['name'] as String
                    : null,
                stockData1: stockData,
                stockData2: null,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selectedSymbol2 == null)
                    ElevatedButton(
                      onPressed: () => {
                        setState(() {
                          isComparing = true;
                          Navigator.pop(context);
                        })
                      },
                      child: const Text('Compare with another stock'),
                    )
                  else
                    Expanded(
                      child: Text(
                          'Comparing with ${stocks.firstWhere((element) => element['symbol'] == selectedSymbol2)['name']}'),
                    ),
                  const SizedBox(width: 10),
                  if (widget.accountCreated)
                    ElevatedButton(
                      onPressed: () {
                        showDialog<int?>(
                          context: context,
                          builder: (BuildContext context) {
                            return BuyStockDialog(
                                stockValue: stockValue, symbol: symbol);
                          },
                        ).then((value) {
                          if (value != null) {
                            int quantity = value;

                            StockData? stockData = StockDataBox.getData(symbol);
                            if (stockData != null &&
                                stockData.data['close'] != null) {
                              List<double> stockValues =
                                  (stockData.data['close'] as List<dynamic>)
                                      .cast<double>();

                              double valueBought = quantity * stockValues.last;

                              StockPurchase? existingPurchase =
                                  StockPurchaseBox.getPurchase(symbol);

                              if (existingPurchase != null) {
                                int newQuantity =
                                    existingPurchase.quantity + quantity;
                                double newValueBought =
                                    existingPurchase.valueBought + valueBought;

                                StockPurchaseBox.updatePurchase(StockPurchase(
                                  symbol: symbol,
                                  quantity: newQuantity,
                                  valueBought: newValueBought,
                                ));
                              } else {
                                StockPurchaseBox.addPurchase(StockPurchase(
                                  symbol: symbol,
                                  quantity: quantity,
                                  valueBought: valueBought,
                                ));
                              }
                            } else {
                              print(
                                  'Failed to fetch stock data for symbol: $symbol');
                            }
                          }
                        });
                      },
                      child: const Text('Buy Stocks'),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void showComparison(StockData? stockData1, StockData? stockData2) {
    if (stockData1 != null && stockData2 != null) {
      showModalBottomSheet(
        context: context,
        builder: (context) {
          return StockGraph(
            selectedSymbol1: selectedSymbol1!,
            selectedName1: stocks.firstWhere(
                    (element) => element['symbol'] == selectedSymbol1)['name']
                as String,
            selectedSymbol2: selectedSymbol2!,
            selectedName2: stocks.firstWhere(
                    (element) => element['symbol'] == selectedSymbol2)['name']
                as String,
            stockData1: stockData1,
            stockData2: stockData2,
          );
        },
      ).whenComplete(() {
        setState(() {
          isComparing = false;
          selectedSymbol1 = null;
          selectedSymbol2 = null;
        });
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to fetch stock data for comparison."),
        ),
      );
    }
  }
}
