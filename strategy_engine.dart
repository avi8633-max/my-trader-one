import 'dart:math';
import 'models.dart';

class StrategyEngine {
  double _ema(List<double> values, int period) {
    if (values.length < period) return values.isEmpty ? 0 : values.last;
    final k = 2 / (period + 1);
    double result = values.take(period).reduce((a, b) => a + b) / period;
    for (final value in values.skip(period)) {
      result = value * k + result * (1 - k);
    }
    return result;
  }

  double _rsi(List<double> closes, {int period = 14}) {
    if (closes.length <= period) return 50;
    double gains = 0, losses = 0;
    for (int i = closes.length - period; i < closes.length; i++) {
      final change = closes[i] - closes[i - 1];
      if (change >= 0) { gains += change; } else { losses -= change; }
    }
    if (losses == 0) return 100;
    final rs = gains / losses;
    return 100 - (100 / (1 + rs));
  }

  StrategySignal evaluate(String symbol, List<Candle> candles) {
    if (candles.length < 25) {
      return StrategySignal(symbol: symbol, action: SignalAction.wait, reason: 'Waiting for at least 25 candles.', createdAt: DateTime.now());
    }
    final closes = candles.map((c) => c.close).toList();
    final fast = _ema(closes, 9);
    final slow = _ema(closes, 21);
    final rsi = _rsi(closes);
    final atr = _atr(candles);
    if (fast > slow && rsi >= 50 && rsi <= 68) {
      return StrategySignal(symbol: symbol, action: SignalAction.buy, reason: 'Demo condition: EMA9 above EMA21, RSI ${rsi.toStringAsFixed(1)}, ATR ${atr.toStringAsFixed(2)}.', createdAt: DateTime.now());
    }
    if (fast < slow && rsi >= 32 && rsi < 50) {
      return StrategySignal(symbol: symbol, action: SignalAction.sell, reason: 'Demo condition: EMA9 below EMA21, RSI ${rsi.toStringAsFixed(1)}, ATR ${atr.toStringAsFixed(2)}.', createdAt: DateTime.now());
    }
    return StrategySignal(symbol: symbol, action: SignalAction.wait, reason: 'No qualifying EMA/RSI setup. RSI ${rsi.toStringAsFixed(1)}.', createdAt: DateTime.now());
  }

  double _atr(List<Candle> candles, {int period = 14}) {
    if (candles.length < 2) return 0;
    final ranges = <double>[];
    for (int i = 1; i < candles.length; i++) {
      final c = candles[i], p = candles[i - 1];
      ranges.add(max(c.high - c.low, max((c.high - p.close).abs(), (c.low - p.close).abs())));
    }
    final tail = ranges.length > period ? ranges.sublist(ranges.length - period) : ranges;
    return tail.reduce((a, b) => a + b) / tail.length;
  }
}
