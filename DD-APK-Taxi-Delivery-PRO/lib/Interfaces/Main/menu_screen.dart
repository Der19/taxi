import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../screens/Trading/auto_trading_screen.dart';
import '../../screens/Trading/manual_trading_screen.dart';
import '../../screens/Trading/trading_tab_controller.dart';
import '../Auth/login.dart';
// import '../ChatCall/ChatAndCallScreen.dart';
// import '../Ecommerce/ecommerce_screen.dart';
// import '../Transfer/transfer_home.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  static const List<String> _defaultTickers = ['AAPL', 'MSFT', 'GOOG'];

  @override
  Widget build(BuildContext context) {
    final List<MenuItemData> menuItems = [
      MenuItemData(
        label: "Transferts d'argent",
        icon: Icons.attach_money,
        // route: const TransferHome(),
      ),
      MenuItemData(
        label: "Finance / Bourse",
        icon: Icons.show_chart,
      ),
      // MenuItemData(
      //   label: "Chat & Call",
      //   icon: Icons.chat,
      //   route: ChatAndCallScreen(userId: ''),
      // ),
      // MenuItemData(
      //   label: "E-commerce",
      //   icon: Icons.shopping_cart,
      //   route: const EcommerceScreen(),
      // ),
      MenuItemData(
        label: "Trading Manuel",
        icon: Icons.handshake,
        requiresToken: true,
        routeBuilder: (token) => ManualTradingScreen(token: token),
      ),
      MenuItemData(
        label: "Trading Auto",
        icon: Icons.rocket_launch,
        requiresToken: true,
        routeBuilder: (token) => AutoTradingScreen(
          token: token,
          tickers: _defaultTickers,
        ),
      ),
      MenuItemData(
        label: "Trading (Global)",
        icon: Icons.stacked_line_chart,
        requiresToken: true,
        routeBuilder: (token) => TradingTabController(
          token: token,
          tickers: _defaultTickers,
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Principal'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.9,
          children: menuItems
              .map((item) => MenuItemCard(item: item))
              .toList(),
        ),
      ),
    );
  }
}

class MenuItemCard extends StatefulWidget {
  final MenuItemData item;

  const MenuItemCard({required this.item, super.key});

  @override
  State<MenuItemCard> createState() => _MenuItemCardState();
}

class _MenuItemCardState extends State<MenuItemCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => _handleTapUp(),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 100),
        scale: _isPressed ? 0.95 : 1.0,
        child: Card(
          elevation: _isPressed ? 1 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: _isPressed
                  ? theme.primaryColor.withOpacity(0.05)
                  : Colors.transparent,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.item.icon,
                      size: 40,
                      color: _getIconColor(theme),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.item.label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: _getTextColor(theme),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getIconColor(ThemeData theme) {
    return widget.item.isDisabled
        ? theme.disabledColor
        : theme.primaryColor;
  }

  Color _getTextColor(ThemeData theme) {
    return widget.item.isDisabled
        ? theme.disabledColor
        : theme.textTheme.titleMedium?.color ?? Colors.black;
  }

  Future<void> _handleTapUp() async {
    setState(() => _isPressed = false);
    await Future.delayed(const Duration(milliseconds: 50));
    _handleMenuItemTap();
  }

  void _handleMenuItemTap() {
    if (widget.item.isDisabled) {
      _showNotImplementedSnackbar();
      return;
    }

    if (widget.item.requiresToken) {
      _verifyAuthentication();
    } else {
      _navigateToScreen(widget.item.route!);
    }
  }

  Future<void> _verifyAuthentication() async {
    final token = await _getTokenFromHive();

    if (token != null) {
      _navigateToScreen(widget.item.buildRouteWithToken(token));
    } else {
      await _showAuthErrorAndRedirect();
    }
  }

  Future<String?> _getTokenFromHive() async {
    try {
      final loginBox = Hive.box('login');
      return loginBox.get('token');
    } catch (e) {
      debugPrint('Hive read error: $e');
      return null;
    }
  }

  void _navigateToScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _showNotImplementedSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.item.label} - Disponible prochainement'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Future<void> _showAuthErrorAndRedirect() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Session expirée - Redirection...'),
        duration: Duration(seconds: 1),
      ),
    );

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
    );
  }
}

class MenuItemData {
  final String label;
  final IconData icon;
  final Widget? route;
  final bool requiresToken;
  final Widget Function(String token)? routeBuilder;

  bool get isDisabled => route == null && routeBuilder == null;

  const MenuItemData({
    required this.label,
    required this.icon,
    this.route,
    this.requiresToken = false,
    this.routeBuilder,
  }) : assert(
  !requiresToken || route != null || routeBuilder != null,
  'Pour les écrans sécurisés, fournir soit route soit routeBuilder',
  );

  Widget buildRouteWithToken(String token) {
    return routeBuilder?.call(token) ?? route!;
  }
}
