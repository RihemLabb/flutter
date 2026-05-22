import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

class DetailsScreen extends StatefulWidget {
  final String cryptoName;
  final Function(String) onDelete;

  const DetailsScreen({
    super.key,
    required this.cryptoName,
    required this.onDelete,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  bool isLoading = true;
  Map<String, dynamic>? cryptoData;

  @override
  void initState() {
    super.initState();
    fetchCryptoData();
  }

  Future<void> fetchCryptoData() async {
    try {
      final response = await http.get(
        Uri.parse(
          "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&ids=${widget.cryptoName.toLowerCase()}&order=market_cap_desc&per_page=1&page=1&sparkline=false",
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data.isNotEmpty) {
          setState(() {
            cryptoData = data[0];
            isLoading = false;
          });
        } else {
          setState(() {
            cryptoData = {
              "name": widget.cryptoName,
              "symbol": widget.cryptoName.substring(0, 3).toUpperCase(),
              "current_price": 100.00,
              "market_cap": 1000000000,
              "total_volume": 50000000,
              "price_change_percentage_24h": 5.2,
              "high_24h": 110.00,
              "low_24h": 95.00,
              "max_supply": 21000000,
              "circulating_supply": 19000000,
              "image": "",
            };
            isLoading = false;
          });
        }
      } else {
        throw Exception("API Error");
      }
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> openWebPage() async {
    final url = Uri.parse(
        "https://www.coingecko.com/en/coins/${widget.cryptoName.toLowerCase()}");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  String formatNumber(num? number) {
    if (number == null) return "N/A";
    if (number >= 1e9) return "${(number / 1e9).toStringAsFixed(2)}B";
    if (number >= 1e6) return "${(number / 1e6).toStringAsFixed(2)}M";
    if (number >= 1e3) return "${(number / 1e3).toStringAsFixed(2)}K";
    return number.toString();
  }

  Widget buildInfoItem(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F3F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF7931A).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFF7931A), size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget detailRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFFF7931A)),
              const SizedBox(width: 10),
              Text(title,
                  style: const TextStyle(color: Colors.grey, fontSize: 14)),
            ],
          ),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  fontSize: 14)),
        ],
      ),
    );
  }

  Widget divider() {
    return const Divider(height: 0.5, color: Color(0xFF2A2F4F));
  }

  @override
  Widget build(BuildContext context) {
    final isPositive = (cryptoData?["price_change_percentage_24h"] ?? 0) >= 0;

    return isLoading == true
        ? const Scaffold(
            backgroundColor: Color(0xFF0D0F26),
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF7931A)),
              ),
            ),
          )
        : Scaffold(
            backgroundColor: const Color(0xFF0D0F26),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 250,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFF7931A), Color(0xFFE2761B)],
                          ),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.currency_bitcoin,
                                  size: 60,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                cryptoData!["symbol"]?.toUpperCase() ?? "",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 40,
                        left: 16,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(Icons.arrow_back,
                                color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF0D0F26),
                    ),
                    child: Transform.translate(
                      offset: const Offset(0, -30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1F3F),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: const Color(0xFFF7931A)
                                          .withOpacity(0.5)),
                                ),
                                child: cryptoData!["image"] != null &&
                                        cryptoData!["image"]
                                            .toString()
                                            .isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: Image.network(
                                          cryptoData!["image"],
                                          fit: BoxFit.contain,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const Icon(
                                                Icons.currency_bitcoin,
                                                size: 40,
                                                color: Color(0xFFF7931A));
                                          },
                                        ),
                                      )
                                    : const Center(
                                        child: Icon(Icons.currency_bitcoin,
                                            size: 40, color: Color(0xFFF7931A)),
                                      ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cryptoData!["name"] ??
                                            widget.cryptoName,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1A1F3F),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                  color: const Color(0xFFF7931A)
                                                      .withOpacity(0.3)),
                                            ),
                                            child: Text(
                                              "\$${cryptoData!["current_price"]?.toString() ?? "0"}",
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFFF7931A),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: isPositive
                                                  ? Colors.green
                                                      .withOpacity(0.15)
                                                  : Colors.red
                                                      .withOpacity(0.15),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  isPositive
                                                      ? Icons.arrow_upward
                                                      : Icons.arrow_downward,
                                                  size: 14,
                                                  color: isPositive
                                                      ? Colors.green
                                                      : Colors.red,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  "${isPositive ? "+" : ""}${cryptoData!["price_change_percentage_24h"]?.toStringAsFixed(2) ?? "0"}%",
                                                  style: TextStyle(
                                                    color: isPositive
                                                        ? Colors.green
                                                        : Colors.red,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: 2.2,
                            children: [
                              buildInfoItem(
                                  'Market Cap',
                                  '\$${formatNumber(cryptoData!["market_cap"] ?? 0)}',
                                  Icons.business_center),
                              buildInfoItem(
                                  '24h Volume',
                                  '\$${formatNumber(cryptoData!["total_volume"] ?? 0)}',
                                  Icons.volume_up),
                              buildInfoItem(
                                  '24h High',
                                  '\$${cryptoData!["high_24h"]?.toString() ?? "N/A"}',
                                  Icons.trending_up),
                              buildInfoItem(
                                  '24h Low',
                                  '\$${cryptoData!["low_24h"]?.toString() ?? "N/A"}',
                                  Icons.trending_down),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1F3F),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color:
                                      const Color(0xFFF7931A).withOpacity(0.3)),
                            ),
                            padding: const EdgeInsets.all(16),
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'More Details',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                detailRow(
                                    'Max Supply',
                                    formatNumber(
                                        cryptoData!["max_supply"] ?? 0),
                                    Icons.storage),
                                divider(),
                                detailRow(
                                    'Circulating Supply',
                                    formatNumber(
                                        cryptoData!["circulating_supply"] ?? 0),
                                    Icons.currency_exchange),
                                divider(),
                                detailRow(
                                    'Market Cap Rank',
                                    cryptoData!["market_cap_rank"]
                                            ?.toString() ??
                                        "N/A",
                                    Icons.leaderboard),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          GestureDetector(
                            onTap: () {
                              openWebPage();
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFF7931A),
                                    Color(0xFFE2761B)
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.open_in_browser,
                                      color: Colors.white),
                                  SizedBox(width: 8),
                                  Text(
                                    "View on CoinGecko",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: () {
                              widget.onDelete(widget.cryptoName);
                              Navigator.pop(context);
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: Colors.red, width: 1.5),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text(
                                    "Delete",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}
