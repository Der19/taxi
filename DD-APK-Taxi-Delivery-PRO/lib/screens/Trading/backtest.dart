import 'package:flutter/material.dart';
import '../../Services/trading/backtest_service.dart';

class BacktestPage extends StatefulWidget {
  final String token;
  final List<String> tickers;
  const BacktestPage({
    required this.token,
    required this.tickers,
    super.key,
  });

  @override
  State<BacktestPage> createState() => _BacktestPageState();
}

class _BacktestPageState extends State<BacktestPage> {
  late Future<List<dynamic>> _backtestResults;
  final DateTime _defaultStartDate = DateTime(2023, 1, 1);
  final DateTime _defaultEndDate = DateTime(2023, 12, 31);

  @override
  void initState() {
    super.initState();
    _loadBacktestResults();
  }

  void _loadBacktestResults() {
    setState(() {
      _backtestResults = BacktestService().fetchBacktestResults(
        widget.token,
        widget.tickers,
        _formatDate(_defaultStartDate),
        _formatDate(_defaultEndDate),
      );
    });
  }

  String _formatDate(DateTime date) =>
      "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Résultats Backtest'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBacktestResults,
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _backtestResults,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildErrorWidget(snapshot.error.toString());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          return _buildResultsList(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Erreur de chargement',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
            onPressed: _loadBacktestResults,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Aucun résultat disponible',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Essayez avec d\'autres paramètres',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsList(List<dynamic> results) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final item = results[index];

        // 1. Récupérer et parser chaque valeur numérique
        final performance = double.tryParse(
          item['Performance (%)']?.toString() ?? '',
        ) ??
            0.0;
        final sharpe = double.tryParse(
          item['Sharpe Ratio']?.toString() ?? '',
        ) ??
            0.0;
        final drawdown = double.tryParse(
          item['Max Drawdown (%)']?.toString() ?? '',
        ) ??
            0.0;

        final isPositive = performance >= 0;

        return Card(
          elevation: 2,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 16,
            ),
            title: Text(
              item['Symbol']?.toString() ?? 'N/A',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                // 2. toStringAsFixed sur un double
                Text('Ratio Sharpe: ${sharpe.toStringAsFixed(2)}'),
                Text('Drawdown max: ${drawdown.toStringAsFixed(2)}%'),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${performance.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: isPositive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Icon(
                  isPositive ? Icons.trending_up : Icons.trending_down,
                  color: isPositive ? Colors.green : Colors.red,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}
