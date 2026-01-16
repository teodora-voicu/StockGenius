import 'package:hive/hive.dart';

class StockData {
  final String symbol;
  final Map<dynamic, dynamic> data;

  StockData({required this.symbol, required this.data});
}

class StockDataAdapter extends TypeAdapter<StockData> {
  @override
  final typeId = 0;

  @override
  StockData read(BinaryReader reader) {
    final fieldsCount = reader.readByte();
    final Map<dynamic, dynamic> fields = {};
    for (var i = 0; i < fieldsCount; i++) {
      final key = reader.readString();
      final value = reader.read();
      fields[key] = value;
    }
    return StockData(
      symbol: fields['symbol'] as String,
      data: fields['data'] as Map<dynamic, dynamic>,
    );
  }

  @override
  void write(BinaryWriter writer, StockData obj) {
    writer.writeByte(2);
    writer.writeString('symbol');
    writer.write(obj.symbol);
    writer.writeString('data');
    writer.write(obj.data);
  }
}

class StockDataBox {
  static const String boxName = 'stockData';

  static Future<void> init() async {
    Hive.registerAdapter(StockDataAdapter());
    await Hive.openBox<StockData>(boxName);
  }

  static Box<StockData> get box => Hive.box<StockData>(boxName);

  static void addData(StockData data) {
    box.put(data.symbol, data);
  }

  static StockData? getData(String symbol) {
    return box.get(symbol);
  }


}