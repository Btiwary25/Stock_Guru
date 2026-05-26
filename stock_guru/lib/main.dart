import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() => runApp(StockPredictorApp());

class StockPredictorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stock Trading Starter',
      home: StockHomePage(),
    );
  }
}

class StockHomePage extends StatefulWidget {
  @override
  _StockHomePageState createState() => _StockHomePageState();
}

class _StockHomePageState extends State<StockHomePage> {
  String _result = '';
  String sessionId = 'abc123'; // Replace this with dynamic ID if needed

  Future<void> _startTradingSession() async {
    final requestBody = {
      "stock_symbol": "TCS.NS",
      "initial_capital": 10000,
      "mode": "testing",
      "num_days": 50,
      "news_query": "TCS stock news",
      "model_name": "stock_trading_model",
      "intraday": false
    };

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/trading/start/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      setState(() {
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          sessionId = data['session_id'] ?? sessionId;
          _result = '📈 Trading Started!\n\n' +
              const JsonEncoder.withIndent('  ').convert(data);
        } else {
          _result = '❌ Error: ${response.statusCode}\n${response.body}';
        }
      });
    } catch (e) {
      setState(() {
        _result = '❌ Exception occurred: $e';
      });
    }
  }

  Future<void> _fetchTradingStatus() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/trading/status/$sessionId/'),
        headers: {'Content-Type': 'application/json'},
      );

      setState(() {
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          _result = '📊 Session Status:\n\n' +
              const JsonEncoder.withIndent('  ').convert(data);
        } else {
          _result = '❌ Error: ${response.statusCode}\n${response.body}';
        }
      });
    } catch (e) {
      setState(() {
        _result = '❌ Exception occurred while fetching status: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Stock Trading Session Starter')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _startTradingSession,
                    child: Text('Start Trading'),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _fetchTradingStatus,
                    child: Text('Get Status'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(_result),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
