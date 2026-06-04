import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../Shared_Configs/shared_config.dart';

class TradingHome extends StatefulWidget {
  const TradingHome({super.key});


  @override
  State<TradingHome> createState() => _TradingHomeState();
}

class _TradingHomeState extends State<TradingHome> {
  // Variables d'état
  bool _isLoading = true;
  Map<String, dynamic> _portfolioData = {};
  WebSocketChannel? _webSocketChannel;
  StreamSubscription? _webSocketSubscription;

  // Configuration des actions rapides
  static const _quickActions = [
    _QuickAction(
      icon: Icons.show_chart,
      label: 'Marché',
      route: '/market',
    ),
    _QuickAction(
      icon: Icons.account_balance_wallet,
      label: 'Portefeuille',
      route: '/portfolio',
    ),
    _QuickAction(
      icon: Icons.auto_awesome,
      label: 'Recommandations',
      route: '/recommendations',
    ),
    _QuickAction(
      icon: Icons.settings,
      label: 'Paramètres',
      route: '/settings',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  @override
  void dispose() {
    _cleanUp();
    super.dispose();
  }

  Future<void> _initializeScreen() async {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await _loadInitialData();
  }
  Future<void> _loadInitialData() async {
    try {
      // 1. Charger les données du portefeuille depuis l'API
      final portfolioResponse = await _fetchPortfolioData();
      setState(() {
        _portfolioData = portfolioResponse;
      });

      // 2. Initialiser la connexion WebSocket
      _initWebSocketConnection();

      // 3. Charger d'autres données nécessaires
      await _loadMarketData();

    } catch (e) {
      debugPrint('Erreur chargement données: $e');
      // Afficher un message d'erreur à l'utilisateur
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de chargement: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<Map<String, dynamic>> _fetchPortfolioData() async {
    // Implémentez votre appel API ici
    // Exemple:
    // final response = await http.get(Uri.parse('${SharedConfig.BASE_URL}portfolio'));
    // return json.decode(response.body);

    return {
      'balance': 24582.37,
      'performance': 12.4,
      'assets': 14,
      'lastUpdate': DateTime.now().toIso8601String(),
    };
  }

  Future<void> _loadMarketData() async {
    // Charger des données de marché supplémentaires si nécessaire
  }

  void _initWebSocketConnection() {
    try {
      // Fermer toute connexion existante
      _cleanUpWebSocket();

      // Créer une nouvelle connexion WebSocket
      _webSocketChannel = WebSocketChannel.connect(
        Uri.parse(SharedConfig.WS_BASE_URL),
      );

      // Écouter les messages entrants
      _webSocketSubscription = _webSocketChannel?.stream.listen(
            (message) {
          final data = json.decode(message);
          _handleWebSocketMessage(data);
        },
        onError: (error) {
          debugPrint('Erreur WebSocket: $error');
          _reconnectWebSocket();
        },
      );

    } catch (e) {
      debugPrint('Erreur initialisation WebSocket: $e');
    }
  }

  void _handleWebSocketMessage(Map<String, dynamic> message) {
    // Traiter les messages WebSocket en temps réel
    if (message['type'] == 'portfolio_update') {
      setState(() {
        _portfolioData = message['data'];
      });
    }
    // Ajouter d'autres handlers selon vos besoins
  }

  void _reconnectWebSocket() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) _initWebSocketConnection();
    });
  }

  void _cleanUp() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    _cleanUpWebSocket();
  }

  void _cleanUpWebSocket() {
    _webSocketSubscription?.cancel();
    _webSocketChannel?.sink.close();
    _webSocketChannel = null;
    _webSocketSubscription = null;
  }


  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Tableau de Bord Trading'),
      backgroundColor: Colors.blueAccent,
      elevation: 0,
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none),
          onPressed: () => Navigator.pushNamed(context, '/notifications'),
        ),
      ],
    );
  }

// Mettez à jour _buildBalanceCard pour utiliser _portfolioData
  Widget _buildBalanceCard() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Solde Disponible',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${_portfolioData['balance']?.toStringAsFixed(2) ?? '0.00'}',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem(
                  label: 'Performance',
                  value: '${_portfolioData['performance']?.toStringAsFixed(1) ?? '0'}%',
                  color: (_portfolioData['performance'] ?? 0) >= 0
                      ? Colors.green.shade600
                      : Colors.red.shade600,
                ),
                _buildStatItem(
                  label: 'Actifs',
                  value: '${_portfolioData['assets'] ?? '0'}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    Color? color,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          value,
          style: TextStyle(
            color: color ?? Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(_QuickAction action) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, action.route),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(action.icon, size: 32, color: Colors.blueAccent),
            const SizedBox(height: 8),
            Text(
              action.label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actions Rapides',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: _quickActions
              .map((action) => _buildQuickActionButton(action))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildMainActionButton() {
    return ElevatedButton.icon(
      icon: const Icon(Icons.trending_up),
      label: const Text(
        'COMMENCER À TRADER',
        style: TextStyle(letterSpacing: 1),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onPressed: () => Navigator.pushNamed(context, '/trading'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildBalanceCard(),
            const SizedBox(height: 24),
            _buildQuickActionsSection(),
            const SizedBox(height: 24),
            _buildMainActionButton(),
          ],
        ),
      ),
    );
  }
}

// Modèle pour les actions rapides
class _QuickAction {
  final IconData icon;
  final String label;
  final String route;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.route,
  });
}
