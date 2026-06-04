import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Models/trading/recommendation.dart';

extension ColorUtils on Color {
  Color darken([double amount = .1]) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}

class RecommendationCard extends StatelessWidget {
  final Recommendation rec;

  const RecommendationCard(this.rec, {super.key});

  @override
  Widget build(BuildContext context) {
    final isBest      = rec.category == 'best';
    final bgColor     = isBest ? Colors.green.shade50 : Colors.red.shade50;
    final accentColor = isBest ? Colors.green : Colors.red;

    return Card(
      color: bgColor,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accentColor,
          child: Text(
            rec.symbol,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        // Affiche maintenant le nom complet
        title: Text(
          rec.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: accentColor,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Perf.: ${rec.perf.toStringAsFixed(2)} %"),
            Text("Sharpe: ${rec.sharpe.toStringAsFixed(2)}"),
            Text("Drawdown: ${rec.drawdown.toStringAsFixed(2)} %"),
            Text("Sentiment: ${rec.sentiment}"),
          ],
        ),
        isThreeLine: true,
        // Bouton “Acheter” qui ouvre le site web
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          onPressed: rec.website.isNotEmpty
              ? () async {
            final uri = Uri.parse(rec.website);
            if (await canLaunchUrl(uri)) {
              await launchUrl(
                uri,
                mode: LaunchMode.externalApplication,
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Impossible d'ouvrir le site")),
              );
            }
          }
              : null,
          child: const Text("Acheter"),
        ),
      ),
    );
  }
}
