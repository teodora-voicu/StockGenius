import 'package:hive/hive.dart';
import '../domain/stock_data.dart';

class StockPurchase {
  final String symbol;
  int quantity;
  double valueBought;

  StockPurchase({
    required this.symbol,
    required this.quantity,
    required this.valueBought,
  });
}

class StockPurchaseAdapter extends TypeAdapter<StockPurchase> {
  @override
  final int typeId = 1;

  @override
  StockPurchase read(BinaryReader reader) {
    return StockPurchase(
      symbol: reader.readString(),
      quantity: reader.readInt(),
      valueBought: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, StockPurchase obj) {
    writer.writeString(obj.symbol);
    writer.writeInt(obj.quantity);
    writer.writeDouble(obj.valueBought);
  }
}

class StockPurchaseBox {
  static const String boxName = 'stockPurchase';

  static Future<void> init() async {
    Hive.registerAdapter(StockPurchaseAdapter());
    await Hive.openBox<StockPurchase>(boxName);
    await Hive.openBox<double>('accountCash');
  }

  static Box<StockPurchase> get box => Hive.box<StockPurchase>(boxName);
  static Box<double> get cashBox => Hive.box<double>('accountCash');

  static double get accountCash => cashBox.get('value', defaultValue: 0.0) ?? 0.0;

  static Future<void> updateAccountCash(double change) async {
    double newValue = accountCash + change;
    await cashBox.put('value', newValue);
  }

  static Future<bool> addPurchase(StockPurchase purchase) async {
    if (accountCash >= purchase.valueBought) {
      await box.add(purchase);
      await updateAccountCash(-purchase.valueBought);
      return true;
    } else {
      return false;
    }
  }

  static StockPurchase? getPurchase(String symbol) {
    for (var purchase in box.values) {
      if (purchase.symbol == symbol) {
        return purchase;
      }
    }
    return null;
  }

  static Future<void> removePurchase(StockPurchase purchase) async {
    final index = box.values.toList().indexWhere((p) => p.symbol == purchase.symbol);
    if (index != -1) {
      // Get the current market value of the stocks
      StockData? stockData = StockDataBox.getData(purchase.symbol);
      if (stockData != null && stockData.data['close'] != null) {
        List<double> stockValues = (stockData.data['close'] as List<dynamic>).cast<double>();
        double currentMarketValue = purchase.quantity * stockValues.last;
        await box.deleteAt(index);
        await updateAccountCash(currentMarketValue);
      }
    }
  }

  static Future<void> updatePurchase(StockPurchase purchase) async {
    final index = box.values.toList().indexWhere((p) => p.symbol == purchase.symbol);
    if (index != -1) {
      StockPurchase oldPurchase = box.getAt(index)!;

      StockData? stockData = StockDataBox.getData(oldPurchase.symbol);
      if (stockData != null && stockData.data['close'] != null) {
        List<double> stockValues = (stockData.data['close'] as List<dynamic>).cast<double>();
        double currentMarketPrice = stockValues.last;

        int quantityChange = oldPurchase.quantity - purchase.quantity;
        double valueChange = quantityChange * currentMarketPrice;

        if (accountCash + valueChange >= 0) {
          await box.putAt(index, purchase);
          await updateAccountCash(valueChange);
        } else {
          throw Exception('Insufficient funds to update the purchase');
        }
      }
    }
  }

  static List<StockPurchase> getAllPurchases() {
    return box.values.toList();
  }
}
