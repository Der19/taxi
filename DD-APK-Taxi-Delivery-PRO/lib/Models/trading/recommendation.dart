// lib/models/trading/recommendation.dart

class Recommendation {
  final String symbol;
  final String name;           // Nouveau champ ajouté
  final double perf;
  final double sharpe;
  final double drawdown;
  final String sentiment;
  final String recommendation;  // "✅ Acheter" / "🔍 Surveiller" / "❌ Éviter"
  final String category;        // "best" ou "worst"
  final String website;         // Nouveau champ ajouté

  Recommendation({
    required this.symbol,
    required this.name,        // Nouveau champ
    required this.perf,
    required this.sharpe,
    required this.drawdown,
    required this.sentiment,
    required this.recommendation,
    required this.category,
    required this.website,     // Nouveau champ
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    return Recommendation(
      symbol: json['Symbol'] as String,
      name: json['name'] as String? ?? json['Symbol'] as String, // Fallback sur symbol si name absent
      perf: (json['perf'] as num).toDouble(),
      sharpe: (json['sharpe'] as num).toDouble(),
      drawdown: (json['drawdown'] as num).toDouble(),
      sentiment: json['sentiment'] as String? ?? 'Neutre',
      recommendation: json['Recommandation Finale'] as String? ?? '–',
      category: json['category'] as String? ?? 'best',
      website: json['website'] as String? ?? '', // Valeur par défaut vide
    );
  }

  // Optionnel: méthode pour déterminer si c'est une recommandation d'achat
  bool get isBuyRecommendation => recommendation.contains('✅');
}
