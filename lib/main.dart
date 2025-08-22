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
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List cryptoList = [];
  List filteredList = [];
  bool isLoading = true;
  bool showSearch = false;
  String errorMessage = "";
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
          errorMessage = "Failed to load data (Status ${response.statusCode})";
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
        title: Text("Live Crypto Tracker"),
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
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchCryptoData,
          ),
        ],
      ),

      drawer: Drawer(
        child: Column(children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            accountName: Text("Himanshu Chavda", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white)),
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
          ListTile(leading: Icon(Icons.home, color: Colors.black), title: Text("Home"), textColor: Colors.black, onTap: () {}),
          ListTile(leading: Icon(Icons.file_open, color: Colors.black), title: Text("watch List"), textColor: Colors.black, onTap: () {}),
          ListTile(leading: Icon(Icons.history, color: Colors.black), title: Text("Buy Coin History"), textColor: Colors.black, onTap: () {}),
          ListTile(leading: Icon(Icons.contact_phone_sharp, color: Colors.black), title: Text("Contact us"), textColor: Colors.black, onTap: () {}),
          ListTile(leading: Icon(Icons.logout, color: Colors.black), title: Text("Logout"), textColor: Colors.black, onTap: () {}),
        ]),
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
                  hintText: "Search by name or symbol",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : errorMessage.isNotEmpty
                ? Center(
              child: Text(errorMessage,
                  style: TextStyle(color: Colors.red)),
            )
                : ListView.builder(
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final coin = filteredList[index];
                final isUp = (double.tryParse(
                    coin["percent_change_24h"].toString()) ??
                    0) >=
                    0;

                return Card(
                  margin: EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        (coin["symbol"] ?? "?")
                            .toString()
                            .substring(0, 1),
                      ),
                    ),
                    title: Text(
                        "${coin["name"] ?? "Unknown"} (${coin["symbol"] ?? "?"})"),
                    subtitle: Row(
                      children: [
                        Text(
                          "Price: \$${coin["price_usd"] ?? "0"} | 24h: ${coin["percent_change_24h"] ?? "0"}%",
                          style: TextStyle(
                            color: isUp ? Colors.green : Colors.red,
                          ),
                        ),
                        SizedBox(width: 5),
                        Icon(
                          isUp
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: isUp ? Colors.green : Colors.red,
                          size: 18,
                        )
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailPage(
                              coin: Map<String, dynamic>.from(coin)),
                        ),
                      );
                    },
                  ),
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
      appBar: AppBar(
        title: Text(coin["name"] ?? "Unknown"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Symbol: ${coin["symbol"] ?? "N/A"}",
                    style: TextStyle(fontSize: 18)),
                SizedBox(height: 8),
                Text("Price USD: \$${coin["price_usd"] ?? "0"}",
                    style: TextStyle(fontSize: 18)),
                SizedBox(height: 8),
                Text("Price BTC: ${coin["price_btc"] ?? "0"}",
                    style: TextStyle(fontSize: 18)),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      "24h Change: ${coin["percent_change_24h"] ?? "0"}%",
                      style: TextStyle(
                          fontSize: 18,
                          color: isUp ? Colors.green : Colors.red),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      isUp ? Icons.arrow_upward : Icons.arrow_downward,
                      color: isUp ? Colors.green : Colors.red,
                      size: 20,
                    )
                  ],
                ),
                SizedBox(height: 8),
                Text("Market Cap: \$${coin["market_cap_usd"] ?? "0"}",
                    style: TextStyle(fontSize: 18)),
                SizedBox(height: 8),
                Text("Volume (24h): \$${coin["volume24"] ?? "0"}",
                    style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
