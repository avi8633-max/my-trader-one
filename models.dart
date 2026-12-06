enum SignalAction { buy, sell, wait }
enum TradeSide { buy, sell }

class StrategySignal {
  final String symbol;
  final SignalAction action;
  final String reason;
  final DateTime createdAt;
  const StrategySignal({required this.symbol, required this.action, required this.reason, required this.createdAt});
}

class PaperTrade {
  final String symbol;
  final TradeSide side;
  final double pnl;
  final DateTime time;
  const PaperTrade({required this.symbol, required this.side, required this.pnl, required this.time});
}

class Candle {
  final double open, high, low, close;
  final DateTime time;
  const Candle({required this.open, required this.high, required this.low, required this.close, required this.time});
}
