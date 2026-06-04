// F:\All_Projects\Projects_2024\DDBank_transfert_APK-23_24-main1\DDBank_transfert_APK-23_24-main\lib\Shared_Configs\shared_config.dart
// shared_config.dart

class SharedConfig {
  // Configuration de base
  // static const String BASE_URL = "https://api-dinngdonng.madjindo.com:9000/";
  static const String BASE_URL = "http://127.0.0.1:8000/";

  // Backend Madjindo (Spring Boot local)
  static const String MADJINDO_BASE_URL = "http://127.0.0.1:8080";

  static const String WS_BASE_URL  = "wss://dinngdonng.madjindo.com:9000";
  // static const String WS_BASE_URL  = "ws://dinngdonng.madjindo.com:9000";     192.168.1.166:9000
  static const String heartbeatEndpoint = "coucou";
  
  // WebSocket avec validation des entrées
  static String getWebSocketUrl(String accountNumber) {
    assert(accountNumber.isNotEmpty, "Le numéro de compte ne peut pas être vide");
    return "$WS_BASE_URL/ws/ddbank/account/${Uri.encodeComponent(accountNumber)}/";
  }
}

class ApiEndpoints {
  // Helper pour construire les URLs
  static String _buildUrl(String endpoint) => "${SharedConfig.BASE_URL}$endpoint";

  // === Trading ===
  static String alpacaTrade() => _buildUrl("ddfinance/alpaca-trade/");
  static String executeTrade() => _buildUrl("ddfinance/execute-trade/");
  static String backtest() => _buildUrl("ddfinance/backtest/");

  // === IA ===
  static String recommendStocks() => _buildUrl("ddfinance/ai/recommend/");
  static String globalScore(String symbol) => _buildUrl("ddfinance/ai/global-score/${Uri.encodeComponent(symbol)}/");

  // === Stocks ===
  static String stockData(String symbol) => _buildUrl("ddfinance/stocks/${Uri.encodeComponent(symbol)}/");
  static String buyStock() => _buildUrl("ddfinance/buy/");

  // === ViewSets ===
  static String portfolioContainers() => _buildUrl("ddfinance/portfolio-containers/");
  static String positions(int containerId) =>
      _buildUrl("ddfinance/portfolio-containers/$containerId/positions/");
  static String trades() => _buildUrl("ddfinance/trades/");
  static String transactions() => _buildUrl("ddfinance/transactions/");

  // === Utilitaires ===
  static String getHeartbeat() => _buildUrl(SharedConfig.heartbeatEndpoint);

  static String tickers() => _buildUrl("ddfinance/tickers/");


}
