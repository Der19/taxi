import 'package:flutter/material.dart';
import '../../Models/trading/global_score.dart';
import '../../Services/trading/global_score_service.dart';

class GlobalScorePage extends StatefulWidget {
  final String token;
  final String symbol;

  const GlobalScorePage({
    required this.token,
    required this.symbol,
    super.key,
  });

  @override
  State<GlobalScorePage> createState() => _GlobalScorePageState();
}

class _GlobalScorePageState extends State<GlobalScorePage> {
  late Future<GlobalScore> _globalScoreFuture;
  final GlobalScoreService _scoreService = GlobalScoreService();

  @override
  void initState() {
    super.initState();
    _loadGlobalScore();
  }

  Future<void> _loadGlobalScore() async {
    setState(() {
      _globalScoreFuture = _fetchScoreData();
    });
  }

  Future<GlobalScore> _fetchScoreData() async {
    try {
      final response = await _scoreService.fetchGlobalScore(
        widget.token,
        widget.symbol,
      );
      return GlobalScore.fromJson(response);
    } catch (e) {
      throw Exception('Erreur de chargement: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Score Global - ${widget.symbol.toUpperCase()}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadGlobalScore,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: FutureBuilder<GlobalScore>(
        future: _globalScoreFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildErrorWidget(snapshot.error.toString());
          }

          if (!snapshot.hasData) {
            return _buildEmptyState();
          }

          return _buildScoreCard(snapshot.data!);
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
          ElevatedButton(
            onPressed: _loadGlobalScore,
            child: const Text('Réessayer'),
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
            'Aucune donnée disponible',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Symbole: ${widget.symbol.toUpperCase()}',
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard(GlobalScore score) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildScoreItem(
                label: 'Rendement',
                value: '${score.rendement.toStringAsFixed(2) ?? 'N/A'}%',
                icon: Icons.trending_up,
                color: Colors.green,
              ),
              const Divider(height: 30),
              _buildScoreItem(
                label: 'Risque',
                value: '${score.risque.toStringAsFixed(2) ?? 'N/A'}%',
                icon: Icons.warning_amber_rounded,
                color: Colors.orange,
              ),
              const Divider(height: 30),
              _buildScoreItem(
                label: 'Sentiment',
                value: score.emotion ?? 'N/A',
                icon: _getEmotionIcon(score.emotion),
                color: _getEmotionColor(score.emotion),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getEmotionColor(String? emotion) {
    final emo = emotion?.toLowerCase() ?? '';
    if (emo.contains('positif')) return Colors.green;
    if (emo.contains('négatif')) return Colors.red;
    return Colors.grey;
  }

  IconData _getEmotionIcon(String? emotion) {
    final emo = emotion?.toLowerCase() ?? '';
    if (emo.contains('positif')) return Icons.sentiment_satisfied_alt;
    if (emo.contains('négatif')) return Icons.sentiment_very_dissatisfied;
    return Icons.sentiment_neutral;
  }
}
