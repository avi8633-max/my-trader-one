import 'dart:math';
import 'package:flutter/foundation.dart';
import 'models.dart';
import 'strategy_engine.dart';

class PaperEngine extends ChangeNotifier {
  final double startingCapital = 10000;
  final double dailyLossLimit = 300;
  final double riskPerTrade = 100;
  final int maxTradesPerDay = 2;
  final StrategyEngine strategy = StrategyEngine();
  final List<PaperTrade> trades = [];
  StrategySignal? lastSignal;
  bool autoPaperEnabled = true;
  double realizedPnl = 0;

  double get equity => startingCapital + realizedPnl;
  int get tradesToday => trades.where((t) => _sameDay(t.time, DateTime.now())).length;
  bool get dailyStopHit => realizedPnl <= -dailyLossLimit;

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  void setAutoPaper(bool value) {
    autoPaperEnabled = value;
    notifyListeners();
  }

  void generateDemoSignal() {
    final now = DateTime.now();
    final random = Random(now.millisecondsSinceEpoch);
    double price = 24000;
    final candles = <Candle>[];
    for (int i = 0; i < 40; i++) {
      final drift = i < 22 ? 2.4 : 1.2;
      final change = (random.nextDouble() - 0.43) * 18 + drift;
      final open = price;
      price += change;
      candles.add(Candle(open: open, close: price, high: max(open, price) + random.nextDouble() * 5, low: min(open, price) - random.nextDouble() * 5, time: now.subtract(Duration(minutes: 40 - i))));
    }
    lastSignal = strategy.evaluate('NIFTY 50 (DEMO)', candles);
    if (autoPaperEnabled && lastSignal!.action != SignalAction.wait) {
      _simulateTrade(lastSignal!.action == SignalAction.buy ? TradeSide.buy : TradeSide.sell);
    }
    notifyListeners();
  }

  void _simulateTrade(TradeSide side) {
    if (dailyStopHit || tradesToday >= maxTradesPerDay) return;
    final random = Random(DateTime.now().microsecondsSinceEpoch);
    // Illustrative random outcome only; not a market-price simulation or performance forecast.
    final magnitude = random.nextDouble() * riskPerTrade;
    final pnl = random.nextBool() ? magnitude : -magnitude;
    trades.insert(0, PaperTrade(symbol: 'NIFTY 50 (DEMO)', side: side, pnl: pnl, time: DateTime.now()));
    realizedPnl += pnl;
    if (realizedPnl < -dailyLossLimit) realizedPnl = -dailyLossLimit;
  }

  void resetPaperAccount() {
    trades.clear();
    realizedPnl = 0;
    lastSignal = null;
    autoPaperEnabled = true;
    notifyListeners();
  }
}
