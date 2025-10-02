import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NetworkTestScreen extends StatefulWidget {
  @override
  _NetworkTestScreenState createState() => _NetworkTestScreenState();
}

class _NetworkTestScreenState extends State<NetworkTestScreen> {
  String result = 'Tap to test network connectivity';
  bool isLoading = false;

  Future<void> testNetworkConnectivity() async {
    setState(() {
      isLoading = true;
      result = 'Testing network connectivity...';
    });

    final urls = [
      'http://10.253.48.186:8080/v1/api/courts',
      'http://10.253.48.186:8080/v1/api/courts',
    ];

    for (int i = 0; i < urls.length; i++) {
      try {
        final response = await http.get(
          Uri.parse(urls[i]),
          headers: {'Accept': 'application/json'},
        ).timeout(const Duration(seconds: 10));

        setState(() {
          result = '✅ Success with URL [$i]:\n${urls[i]}\nStatus: ${response.statusCode}\nData: ${response.body.substring(0, 100)}...';
          isLoading = false;
        });
        return;
        
      } catch (e) {
        print('❌ Failed URL [$i]: $e');
        if (i == urls.length - 1) {
          setState(() {
            result = '❌ All URLs failed:\n${urls.join('\n')}\nError: $e';
            isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Network Test'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton(
              onPressed: isLoading ? null : testNetworkConnectivity,
              child: Text(isLoading ? 'Testing...' : 'Test Network'),
            ),
            SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  result,
                  style: TextStyle(fontSize: 14, fontFamily: 'monospace'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
