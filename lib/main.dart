import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(CryptoApp());
}

class CryptoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: CryptoHomePage(),
    );
  }
}

class CryptoHomePage extends StatefulWidget {
  @override
  State<CryptoHomePage> createState() => _CryptoHomePageState();
}

class _CryptoHomePageState extends State<CryptoHomePage> {
  List cryptoList = [];
  List filteredList = [];
  bool isLoading = true;
  String errorMessage = "";
  bool showSearch = false;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCryptoData();
  }

  Future<void> fetchCryptoData() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      final url = Uri.parse("https://api.coinlore.net/api/tickers/");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          cryptoList = data["data"] ?? [];
          filteredList = cryptoList;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = "Failed: ${response.statusCode}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error: $e";
        isLoading = false;
      });
    }
  }

  void filterSearch(String query) {
    final results = cryptoList.where((coin) {
      final name = (coin["name"] ?? "").toString().toLowerCase();
      final symbol = (coin["symbol"] ?? "").toString().toLowerCase();
      final searchLower = query.toLowerCase();
      return name.contains(searchLower) || symbol.contains(searchLower);
    }).toList();

    setState(() {
      filteredList = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Crypto Tracker"),
        actions: [
          IconButton(
            icon: Icon(showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                showSearch = !showSearch;
                if (!showSearch) {
                  filteredList = cryptoList;
                  searchController.clear();
                }
              });
            },
          ),
          IconButton(icon: Icon(Icons.refresh), onPressed: fetchCryptoData),
        ],
      ),

      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            accountName: Text("Himanshu Chavda", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21, color: Colors.white)),
            accountEmail: Text("king148@gmail.com", style: TextStyle(fontSize: 18, color: Colors.white)),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: ClipOval(
                child: Image.network(
                  "https://static.wikia.nocookie.net/fastandfurious/images/0/00/Paul.png/revision/latest/smart/width/250/height/250?cb=20150221185329",
                  fit: BoxFit.cover,
                  width: 90,
                  height: 90,
                ),
              ),
            ),
          ),
          ListTile(leading: Icon(Icons.home), title: Text("Home"), onTap: () {}),
          ListTile(leading: Icon(Icons.history), title: Text("History"), onTap: () {}),
          ListTile(leading: Icon(Icons.file_open), title: Text("Watch List"), onTap: () {}),
          ListTile(leading: Icon(Icons.logout), title: Text("Logout"), onTap: () {}),
          ],
        ),
      ),

      body: Column(
        children: [
          if (showSearch)
            Padding(
              padding: EdgeInsets.all(8.0),
              child: TextField(
                controller: searchController,
                onChanged: filterSearch,
                decoration: InputDecoration(
                  hintText: "Search coin",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : errorMessage.isNotEmpty
                ? Center(child: Text(errorMessage, style: TextStyle(color: Colors.red)))
                : ListView.builder(
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final coin = filteredList[index];
                final isUp = (double.tryParse(
                    coin["percent_change_24h"].toString()) ??
                    0) >=
                    0;

                return ListTile(
                  leading: CircleAvatar(
                    child: Text((coin["symbol"] ?? "?")[0]),
                  ),
                  title: Text("${coin["name"]} (${coin["symbol"]})"),
                  subtitle: Text(
                    "Price: \$${coin["price_usd"]} | 24h: ${coin["percent_change_24h"]}%",
                    style: TextStyle(
                      color: isUp ? Colors.green : Colors.red,
                    ),
                  ),
                  trailing: Icon(
                    isUp ? Icons.arrow_upward : Icons.arrow_downward,
                    color: isUp ? Colors.green : Colors.red,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DetailPage(coin: Map.from(coin)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  final Map<String, dynamic> coin;

  DetailPage({required this.coin});

  @override
  Widget build(BuildContext context) {
    final isUp =
        (double.tryParse(coin["percent_change_24h"].toString()) ?? 0) >= 0;

    return Scaffold(
      appBar: AppBar(title: Text(coin["name"] ?? "Unknown")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Symbol: ${coin["symbol"]}"),
            Text("Price USD: \$${coin["price_usd"]}"),
            Text("Price BTC: ${coin["price_btc"]}"),
            Text(
              "24h Change: ${coin["percent_change_24h"]}%",
              style: TextStyle(color: isUp ? Colors.green : Colors.red),
            ),
            Text("Market Cap: \$${coin["market_cap_usd"]}"),
            Text("Volume 24h: \$${coin["volume24"]}"),
          ],
        ),
      ),
    );
  }
}