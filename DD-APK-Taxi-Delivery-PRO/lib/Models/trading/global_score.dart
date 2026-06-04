class GlobalScore {
  final String symbol;
  final double rendement;
  final double risque;
  final String emotion;

  GlobalScore({
    required this.symbol,
    required this.rendement,
    required this.risque,
    required this.emotion,
  });

  factory GlobalScore.fromJson(Map<String, dynamic> json) {
    return GlobalScore(
      symbol: json['symbol'],
      rendement: (json['rendement'] as num).toDouble(),
      risque: (json['risque'] as num).toDouble(),
      emotion: json['emotion'] ?? 'Neutre',
    );
  }
}
