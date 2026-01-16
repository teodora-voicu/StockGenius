import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../main.dart'; // Pentru firebaseService

class BuyStockDialog extends StatefulWidget {
  final double stockValue;
  final String symbol; // NOU: adăugăm simbolul

  const BuyStockDialog({
    super.key,
    required this.stockValue,
    required this.symbol, // NOU
  });

  @override
  BuyStockDialogState createState() => BuyStockDialogState();
}

class BuyStockDialogState extends State<BuyStockDialog> {
  int quantity = 0;
  double accountCash = 0.0;
  bool _isLoading = true;
  bool _isPurchasing = false;

  @override
  void initState() {
    super.initState();
    _fetchAccountCash();
  }

  Future<void> _fetchAccountCash() async {
    // ========== ÎNCARCĂ CASH-UL DIN FIREBASE ==========
    double cash = await firebaseService.getCash();
    setState(() {
      accountCash = cash;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AlertDialog(
        content: SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    double totalCost = quantity * widget.stockValue;
    bool canAfford = totalCost <= accountCash && quantity > 0;

    return AlertDialog(
      title: const Text('Buy Stocks'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Available: \$${accountCash.toStringAsFixed(2)}',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          const Text(
            'How many do you want to buy?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                    hintText: 'Quantity',
                  ),
                  onChanged: (value) {
                    setState(() {
                      quantity = int.tryParse(value) ?? 0;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 100,
                child: Text(
                  "\$${totalCost.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: canAfford ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ],
          ),
          if (!canAfford && quantity > 0) ...[
            const SizedBox(height: 8),
            const Text(
              'Insufficient funds',
              style: TextStyle(color: Colors.red),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: !canAfford || _isPurchasing
              ? null
              : () async {
                  setState(() => _isPurchasing = true);

                  // ========== CUMPĂRĂ PRIN FIREBASE ==========
                  bool success = await firebaseService.addPurchase(
                    symbol: widget.symbol,
                    quantity: quantity,
                    valueBought: totalCost,
                  );

                  if (success) {
                    // ⭐ TRIMITE NOTIFICARE DE CUMPĂRARE
                    await notificationService.showPurchaseNotification(
                      symbol: widget.symbol,
                      quantity: quantity,
                      totalCost: totalCost,
                    );

                    Fluttertoast.showToast(
                      msg: 'Successfully bought $quantity ${widget.symbol}!',
                      backgroundColor: Colors.green,
                      textColor: Colors.white,
                    );
                    Navigator.of(context).pop(quantity);
                  } else {
                    Fluttertoast.showToast(
                      msg: 'Purchase failed',
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                    );
                    setState(() => _isPurchasing = false);
                  }
                },
          child: _isPurchasing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Confirm'),
        ),
      ],
    );
  }
}
