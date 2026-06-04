import 'package:flutter/material.dart';
import 'portfolio_screen.dart';
import 'recommandation.dart';
import 'backtest.dart';

class TradingTabController extends StatefulWidget {
  final String token;
  final List<String> tickers;

  const TradingTabController({
    required this.token,
    required this.tickers,
    super.key,
  });

  @override
  State<TradingTabController> createState() => _TradingTabControllerState();
}

class _TradingTabControllerState extends State<TradingTabController> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = _buildPages();
  }

  List<Widget> _buildPages() {
    return [
      PortfolioScreen(token: widget.token),
      RecommendationPage(token: widget.token),
      BacktestPage(token: widget.token, tickers: widget.tickers),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  BottomNavigationBar _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      selectedItemColor: Colors.blueAccent,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.pie_chart_outline),
          activeIcon: Icon(Icons.pie_chart),
          label: 'Portfolio',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.recommend_outlined),
          activeIcon: Icon(Icons.recommend),
          label: 'IA',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.analytics_outlined),
          activeIcon: Icon(Icons.analytics),
          label: 'Backtest',
        ),
      ],
    );
  }
}
