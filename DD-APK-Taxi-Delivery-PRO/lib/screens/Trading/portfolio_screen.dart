// lib/screens/Trading/portfolio_screen.dart

import 'package:flutter/material.dart';
import '../../services/trading/portfolio_service.dart';

class PortfolioScreen extends StatefulWidget {
  final String token;

  const PortfolioScreen({required this.token, super.key});

  @override
  _PortfolioScreenState createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final PortfolioService _portfolioService = PortfolioService();
  List<Map<String, dynamic>> _portfolio = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPortfolio();
  }

  Future<void> _loadPortfolio() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1) récupère les containers
      final containers = await _portfolioService.fetchContainers(widget.token);
      if (containers.isEmpty) {
        setState(() {
          _portfolio = [];
          _isLoading = false;
        });
        return;
      }

      // 2) prend le premier id
      final containerId = containers.first['id'] as int;

      // 3) charge les positions
      final positions = await _portfolioService.fetchPositions(widget.token, containerId);

      setState(() {
        _portfolio = positions;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Erreur loading portfolio: $e");
      setState(() {
        _errorMessage = "Erreur lors du chargement du portefeuille";
        _isLoading = false;
      });
    }
  }

  Widget _buildPortfolioItem(Map<String, dynamic>? item) {
    if (item == null) {
      return const SizedBox.shrink();
    }

    // Le backend doit renvoyer un nested obj "stock": { symbol, ... }
    final stockMap = item['stock'] as Map<String, dynamic>?;
    final symbol = stockMap?['symbol']?.toString() ?? 'Inconnu';
    final qty = item['quantity']?.toString() ?? '0';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        title: Text(symbol, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Quantité: $qty"),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // TODO: naviguer vers le détail de la position si besoin
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mon Portefeuille"),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : _portfolio.isEmpty
          ? const Center(child: Text("Votre portefeuille est vide"))
          : RefreshIndicator(
        onRefresh: _loadPortfolio,
        child: ListView.builder(
          itemCount: _portfolio.length,
          itemBuilder: (context, index) {
            final item = _portfolio[index];
            return _buildPortfolioItem(item);
          },
        ),
      ),
    );
  }
}
