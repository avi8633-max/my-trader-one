# MY TRADER — Flutter Android starter

A dark-mode Android app foundation for a rules-based trading assistant. The current build is **paper-only** and uses synthetic demo candles. It does not connect to NSE, Angel One, or any broker and cannot place live orders.

## Current features
- Dark MY TRADER dashboard
- Paper equity and P&L display
- EMA 9 / EMA 21 and RSI 14 signal example, with ATR 14 displayed
- Automatic simulated paper-trade toggle
- ₹10,000 starting paper balance
- ₹300 daily loss cap
- ₹100 risk-per-trade setting
- Maximum two paper trades per day
- Trade history, settings, broker connection status

## Build requirements
Install Flutter SDK and Android SDK on a computer or use a supported cloud build service. A phone browser alone cannot run `flutter build apk`.

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

APK output:
`build/app/outputs/flutter-apk/app-release.apk`

## Important limitations
- Demo candles are synthetic.
- Paper trade P&L outcomes are randomized illustrations, not strategy backtest results.
- Options contract selection, lot sizing, expiry handling, brokerage, taxes, slippage, exchange data and order-book reconciliation are not implemented.
- The strategy is not a trained AI model and has no demonstrated profitability.
- No live trading or Angel One integration is included.

## Secure integration architecture (next phase)
Keep Angel One credentials and session tokens on a secured backend, never in the APK or source repository. The mobile app should call authenticated backend endpoints. Before implementing order placement, confirm Angel One's current hosting, static-IP, API-key, order-type and regulatory requirements for this specific use case. Live orders must remain disabled until explicit user approval and extensive testing.

See `docs/STAGE_3_PLAN.md` and `backend/README.md`.
