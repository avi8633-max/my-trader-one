# MY TRADER — Stage plan

## Stage A: Android foundation (this project)
- Dark UI and navigation
- Paper-only strategy demonstration
- Risk settings and trade history

## Stage B: Data correctness
- Replace synthetic candles with a verified market-data source
- Validate timestamps, symbol tokens, market sessions and missing ticks
- Add tests and historical backtesting with realistic fees/slippage

## Stage C: Secure broker connectivity
- Build backend authentication and token lifecycle
- Keep API secrets out of the mobile app
- Confirm Angel One-approved hosting and static-IP arrangement
- Read-only profile/funds/positions and streaming market data first

## Stage D: Paper execution
- Simulated order lifecycle using real market data
- Reject stale signals, duplicate orders and out-of-session requests
- Daily stop, max trades and kill switch
- Audit log and reconciliation

## Stage E: Live trading (not enabled)
Only consider after broker/regulatory confirmation, test completion, explicit user approval and a separate secure deployment review. Do not promise profits.
