import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:project2/domain/stock_purchase.dart';

class SellStock extends StatefulWidget {
  final StockPurchase purchase;
  final List<double>? stockValues;

  const SellStock({
    super.key,
    required this.purchase,
    required this.stockValues,
  });

  @override
  State<SellStock> createState() => _SellStockState();
}

class _SellStockState extends State<SellStock> {
  int stocksToSell = 0;
  double valueInvested = 0;
  double? currentValue = 0;
  double currentGain = 0;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [const Text("Sell Stocks"), Text("Stocks: ${widget.purchase.quantity}")],
        ),
        titleTextStyle: const TextStyle(fontSize: 20, color: Colors.black87),
        content: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Enter number of stocks to sell',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      stocksToSell = int.tryParse(value) ?? 0;
                      if (stocksToSell > widget.purchase.quantity) {
                        Fluttertoast.showToast(
                          msg: 'You Do Not Have that Much Stocks!',
                          toastLength: Toast.LENGTH_SHORT,
                          gravity: ToastGravity.BOTTOM,
                          timeInSecForIosWeb: 1,
                          backgroundColor: Colors.red,
                          textColor: Colors.white,
                          fontSize: 16.0,
                        );
                      } else if (stocksToSell > 0) {
                        valueInvested = (widget.purchase.valueBought / widget.purchase.quantity) * stocksToSell;
                        currentValue = (stocksToSell * widget.stockValues!.last);
                        currentGain = currentValue! - valueInvested;
                      } else {
                        valueInvested = 0;
                        currentValue = 0;
                        currentGain = 0;
                      }
                    });
                  },
                ),
                const SizedBox(height: 10),
                Visibility(
                  visible: stocksToSell > 0,
                  child: Text('Value Invested: \$${valueInvested.toStringAsFixed(2)}'),
                ),
                const SizedBox(height: 10),
                Visibility(
                  visible: stocksToSell > 0,
                  child: Text('Current Value: \$${currentValue!.toStringAsFixed(2)}'),
                ),
                const SizedBox(height: 10),
                Visibility(
                  visible: stocksToSell > 0,
                  child: Text(
                    currentGain >= 0
                        ? 'Gain: \$${currentGain.toStringAsFixed(2)}'
                        : 'Loss: \$${(-currentGain).toStringAsFixed(2)}',
                    style: TextStyle(
                      color: currentGain >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              ]),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(null);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (stocksToSell > widget.purchase.quantity) {
                Fluttertoast.showToast(
                  msg: 'You Do Not Have that Much Stocks!',
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                  timeInSecForIosWeb: 1,
                  backgroundColor: Colors.red,
                  textColor: Colors.white,
                  fontSize: 16.0,
                );
              } else {
                int newQuantity = widget.purchase.quantity - stocksToSell;
                double newValueBought = widget.purchase.valueBought - valueInvested;

                StockPurchase? purchase = StockPurchaseBox.getPurchase(widget.purchase.symbol);
                if (newQuantity == 0) {
                  await StockPurchaseBox.removePurchase(purchase!);
                } else {
                  await StockPurchaseBox.updatePurchase(StockPurchase(
                    symbol: widget.purchase.symbol,
                    quantity: newQuantity,
                    valueBought: newValueBought,
                  ));
                }

                Navigator.pop(context);
              }
            },
            child: const Text('Sell Stocks'),
          ),
        ]);
  }
}
