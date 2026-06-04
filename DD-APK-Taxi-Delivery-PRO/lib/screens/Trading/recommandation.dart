import 'package:flutter/material.dart';
import '../../Models/trading/recommendation.dart';
import '../../services/trading/recommendation_service.dart';
import '../../widgets/recommendation_card.dart';

class RecommendationPage extends StatefulWidget {
  final String token;
  const RecommendationPage({required this.token, super.key});

  @override
  _RecommendationPageState createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<RecommendationPage> {
  late Future<List<Recommendation>> _recommendationsFuture;
  final RecommendationService _service = RecommendationService();
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    setState(() => _isRefreshing = true);
    try {
      _recommendationsFuture = _service
          .fetchRecommendations(widget.token)
          .then((data) => data
          .map((item) => Recommendation.fromJson(item))
          .toList());
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommandations IA'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _loadRecommendations,
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadRecommendations,
        child: FutureBuilder<List<Recommendation>>(
          future: _recommendationsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !_isRefreshing) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _buildError(context, snapshot.error.toString());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildEmpty();
            }
            final recs = snapshot.data!;
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: recs.length,
              itemBuilder: (context, i) => RecommendationCard(recs[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _buildError(BuildContext ctx, String msg) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 48, color: Colors.red),
        const SizedBox(height: 16),
        Text('Erreur de chargement', style: Theme.of(ctx).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _loadRecommendations, child: const Text('Réessayer')),
      ],
    ),
  );

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.search_off, size: 48, color: Colors.grey),
        SizedBox(height: 16),
        Text('Aucune recommandation disponible'),
        SizedBox(height: 8),
        Text('Revenez plus tard pour de nouvelles recommandations'),
      ],
    ),
  );
}
