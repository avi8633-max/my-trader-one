import 'package:flutter/material.dart';
import 'models.dart';
import 'paper_engine.dart';
import 'strategy_engine.dart';

void main() => runApp(const MyTraderApp());

class MyTraderApp extends StatefulWidget {
  const MyTraderApp({super.key});
  @override
  State<MyTraderApp> createState() => _MyTraderAppState();
}

class _MyTraderAppState extends State<MyTraderApp> {
  final PaperEngine engine = PaperEngine();
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MY TRADER',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF080D18),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD7AE58),
          brightness: Brightness.dark,
          surface: const Color(0xFF111A2B),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF111A2B),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF26334A)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF080D18),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF111A2B),
          indicatorColor: const Color(0xFF493A20),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
        useMaterial3: true,
      ),
      home: AnimatedBuilder(
        animation: engine,
        builder: (context, _) => Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.auto_graph, color: Color(0xFFD7AE58)),
                SizedBox(width: 9),
                Text('MY TRADER', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Chip(
                  avatar: const Icon(Icons.shield_outlined, size: 16, color: Color(0xFFD7AE58)),
                  label: const Text('PAPER MODE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  side: const BorderSide(color: Color(0xFF66532F)),
                  backgroundColor: const Color(0xFF211D16),
                ),
              )
            ],
          ),
          body: IndexedStack(
            index: tab,
            children: [
              DashboardPage(engine: engine),
              SignalsPage(engine: engine),
              TradesPage(engine: engine),
              SettingsPage(engine: engine),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (v) => setState(() => tab = v),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.bolt_outlined), selectedIcon: Icon(Icons.bolt), label: 'Signals'),
              NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Trades'),
              NavigationDestination(icon: Icon(Icons.tune), label: 'Settings'),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final PaperEngine engine;
  const DashboardPage({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    final pnl = engine.realizedPnl;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Good trading starts with discipline.', style: TextStyle(color: Color(0xFF9AA8BD))),
        const SizedBox(height: 14),
        Card(child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('PAPER ACCOUNT EQUITY', style: TextStyle(color: Color(0xFF9AA8BD), fontSize: 11, letterSpacing: 1.1)),
            const SizedBox(height: 8),
            Text('₹${engine.equity.toStringAsFixed(2)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Row(children: [
              _Metric(label: 'Today P&L', value: '₹${pnl.toStringAsFixed(2)}', color: pnl >= 0 ? const Color(0xFF36C995) : Colors.redAccent),
              const SizedBox(width: 22),
              _Metric(label: 'Trades today', value: '${engine.tradesToday}/2', color: Colors.white),
            ])
          ]),
        )),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _RiskTile(title: 'Daily loss limit', value: '₹${engine.dailyLossLimit.toStringAsFixed(0)}', icon: Icons.shield_outlined)),
          const SizedBox(width: 10),
          Expanded(child: _RiskTile(title: 'Risk / trade', value: '₹${engine.riskPerTrade.toStringAsFixed(0)}', icon: Icons.account_balance_wallet_outlined)),
        ]),
        const SizedBox(height: 18),
        const _SectionTitle('AUTOMATION CONTROL'),
        Card(child: SwitchListTile(
          value: engine.autoPaperEnabled,
          activeColor: const Color(0xFFD7AE58),
          title: const Text('Automatic paper trading', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('Simulated orders only. No broker orders are sent.'),
          onChanged: engine.setAutoPaper,
        )),
        const SizedBox(height: 12),
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _SectionTitle('SYSTEM STATUS'),
            const SizedBox(height: 10),
            const _StatusLine(label: 'Strategy engine', status: 'Ready (demo data)', good: true),
            const _StatusLine(label: 'Angel One connection', status: 'Not connected', good: false),
            const _StatusLine(label: 'Live order execution', status: 'Disabled', good: false),
            const _StatusLine(label: 'Market feed', status: 'Demo candles only', good: false),
          ]),
        )),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => engine.generateDemoSignal(),
          icon: const Icon(Icons.play_arrow),
          label: const Text('RUN DEMO STRATEGY'),
        ),
        const SizedBox(height: 10),
        const Text('Important: this build uses simulated market data. It is not connected to NSE or Angel One and cannot place real trades.', style: TextStyle(color: Color(0xFFFFC56E), fontSize: 12)),
      ],
    );
  }
}

class SignalsPage extends StatelessWidget {
  final PaperEngine engine;
  const SignalsPage({super.key, required this.engine});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const _SectionTitle('LATEST STRATEGY SIGNAL'),
      Card(child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(engine.lastSignal?.symbol ?? 'NIFTY 50', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(engine.lastSignal?.action.name.toUpperCase() ?? 'WAIT', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: engine.lastSignal?.action == SignalAction.buy ? const Color(0xFF36C995) : engine.lastSignal?.action == SignalAction.sell ? Colors.redAccent : const Color(0xFFD7AE58))),
          const SizedBox(height: 8),
          Text(engine.lastSignal?.reason ?? 'Run the demo strategy to generate a sample signal.'),
          const Divider(height: 24),
          const Text('Rules: EMA 9 / EMA 21, RSI 14 and ATR 14. This is an educational rules-based example, not a validated profitable AI model.', style: TextStyle(color: Color(0xFF9AA8BD), fontSize: 12)),
        ]),
      )),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: engine.generateDemoSignal, icon: const Icon(Icons.bolt), label: const Text('GENERATE DEMO SIGNAL')),
    ],
  );
}

class TradesPage extends StatelessWidget {
  final PaperEngine engine;
  const TradesPage({super.key, required this.engine});
  @override
  Widget build(BuildContext context) {
    if (engine.trades.isEmpty) {
      return const Center(child: Text('No paper trades yet.\nRun the demo strategy from Home.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9AA8BD))));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: engine.trades.length,
      itemBuilder: (context, i) {
        final t = engine.trades[i];
        return Card(child: ListTile(
          leading: Icon(t.side == TradeSide.buy ? Icons.trending_up : Icons.trending_down, color: t.side == TradeSide.buy ? const Color(0xFF36C995) : Colors.redAccent),
          title: Text('${t.symbol} • ${t.side.name.toUpperCase()}'),
          subtitle: Text('${t.time.toLocal()}'.split('.').first),
          trailing: Text('₹${t.pnl.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, color: t.pnl >= 0 ? const Color(0xFF36C995) : Colors.redAccent)),
        ));
      },
    );
  }
}

class SettingsPage extends StatelessWidget {
  final PaperEngine engine;
  const SettingsPage({super.key, required this.engine});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const _SectionTitle('RISK SETTINGS'),
      Card(child: Column(children: [
        ListTile(title: const Text('Starting paper capital'), trailing: Text('₹${engine.startingCapital.toStringAsFixed(0)}')),
        const Divider(height: 1),
        ListTile(title: const Text('Maximum daily loss'), trailing: Text('₹${engine.dailyLossLimit.toStringAsFixed(0)}')),
        const Divider(height: 1),
        ListTile(title: const Text('Risk per trade'), trailing: Text('₹${engine.riskPerTrade.toStringAsFixed(0)}')),
        const Divider(height: 1),
        ListTile(title: const Text('Maximum trades per day'), trailing: Text('${engine.maxTradesPerDay}')),
      ])),
      const SizedBox(height: 16),
      const _SectionTitle('BROKER CONNECTION'),
      const Card(child: ListTile(
        leading: Icon(Icons.link_off, color: Colors.orangeAccent),
        title: Text('Angel One SmartAPI'),
        subtitle: Text('Not connected. Integration will be added after secure backend setup and paper testing.'),
      )),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: engine.resetPaperAccount, icon: const Icon(Icons.restart_alt), label: const Text('RESET PAPER ACCOUNT')),
      const SizedBox(height: 16),
      const Text('Never place broker credentials, TOTP secrets, JWT tokens or feed tokens inside the mobile app source. Use a secure backend.', style: TextStyle(color: Color(0xFFFFC56E), fontSize: 12)),
    ],
  );
}

class _Metric extends StatelessWidget {
  final String label, value; final Color color;
  const _Metric({required this.label, required this.value, required this.color});
  @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(color: Color(0xFF9AA8BD), fontSize: 11)),
    Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 17)),
  ]);
}
class _RiskTile extends StatelessWidget {
  final String title, value; final IconData icon;
  const _RiskTile({required this.title, required this.value, required this.icon});
  @override Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: const Color(0xFFD7AE58)), const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      Text(title, style: const TextStyle(color: Color(0xFF9AA8BD), fontSize: 11)),
    ]),
  ));
}
class _SectionTitle extends StatelessWidget {
  final String text; const _SectionTitle(this.text);
  @override Widget build(BuildContext context) => Text(text, style: const TextStyle(color: Color(0xFFD7AE58), fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w800));
}
class _StatusLine extends StatelessWidget {
  final String label, status; final bool good;
  const _StatusLine({required this.label, required this.status, required this.good});
  @override Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Icon(good ? Icons.check_circle : Icons.info_outline, size: 16, color: good ? const Color(0xFF36C995) : Colors.orangeAccent),
      const SizedBox(width: 8), Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
      Text(status, style: const TextStyle(color: Color(0xFF9AA8BD), fontSize: 11)),
    ]),
  );
}
