import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto_app/screens/details_screen.dart';
import 'package:crypto_app/utils/responsive.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> cryptocurrencies = [];
  bool isLoadingCryptos = true;
  int _selectedNavIndex = 0;

  final List<String> defaultCryptos = [
    "bitcoin",
    "ethereum",
    "binancecoin",
    "solana",
    "cardano",
    "ripple",
    "dogecoin",
    "polkadot",
    "litecoin",
    "chainlink"
  ];

  final TextEditingController nameController = TextEditingController();
  final TextEditingController symbolController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  Future<void> fetchCryptocurrencies() async {
    try {
      final response = await http.get(
        Uri.parse(
            "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&ids=${defaultCryptos.join(',')}&order=market_cap_desc&per_page=20&page=1&sparkline=false"),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        setState(() {
          cryptocurrencies = data.map((item) {
            return {
              "name": item["name"],
              "id": item["id"],
              "symbol": item["symbol"].toUpperCase(),
              "description": "${item["name"]} is a leading cryptocurrency",
              "currentPrice": item["current_price"],
              "isFavorite": false,
              "imageUrl": item["image"],
            };
          }).toList();
          isLoadingCryptos = false;
        });
        loadFavorites();
      }
    } catch (e) {
      print("Error fetching cryptos: $e");
      setState(() {
        isLoadingCryptos = false;
      });
    }
  }

  Widget buildCryptoItem(
      Map<String, dynamic> crypto, int index, BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final itemHeight = Responsive.itemHeight(context);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailsScreen(
              cryptoName: crypto["id"] ?? crypto["name"].toLowerCase(),
              onDelete: deleteCrypto,
            ),
          ),
        );
      },
      child: Container(
        height: itemHeight,
        margin: EdgeInsets.only(
          bottom: Responsive.responsive(
              context: context, mobile: 12, tablet: 16, desktop: 20),
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F3F),
          borderRadius: BorderRadius.circular(Responsive.responsive(
              context: context, mobile: 16, tablet: 20, desktop: 24)),
          border: Border.all(color: const Color(0xFFF7931A).withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Responsive.responsive(
                    context: context, mobile: 16, tablet: 20, desktop: 24)),
                bottomLeft: Radius.circular(Responsive.responsive(
                    context: context, mobile: 16, tablet: 20, desktop: 24)),
              ),
              child: SizedBox(
                width: Responsive.responsive(
                    context: context, mobile: 100, tablet: 120, desktop: 140),
                height: itemHeight,
                child: crypto["imageUrl"].toString().isNotEmpty
                    ? Image.network(
                        crypto["imageUrl"],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildCryptoPlaceholder(crypto["symbol"]);
                        },
                      )
                    : _buildCryptoPlaceholder(crypto["symbol"]),
              ),
            ),
            const SizedBox(width: 12),
            // Info section (responsive)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: Responsive.responsive(
                      context: context, mobile: 12, tablet: 16, desktop: 20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            crypto["name"],
                            style: TextStyle(
                              fontSize: Responsive.fontSize(context,
                                  mobile: 16, tablet: 18, desktop: 20),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              cryptocurrencies[index]['isFavorite'] =
                                  !cryptocurrencies[index]['isFavorite'];
                            });
                            saveFavorites();
                          },
                          child: Icon(
                            crypto["isFavorite"] == true
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: crypto["isFavorite"] == true
                                ? const Color(0xFFF7931A)
                                : Colors.grey,
                            size: Responsive.responsive(
                                context: context,
                                mobile: 20,
                                tablet: 22,
                                desktop: 24),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      crypto["symbol"],
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context,
                            mobile: 11, tablet: 12, desktop: 13),
                        color: Colors.grey[400],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.responsive(
                            context: context,
                            mobile: 8,
                            tablet: 10,
                            desktop: 12),
                        vertical: Responsive.responsive(
                            context: context, mobile: 4, tablet: 5, desktop: 6),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7931A).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "\$${crypto["currentPrice"].toString()}",
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context,
                              mobile: 13, tablet: 14, desktop: 16),
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFF7931A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCryptoPlaceholder(String symbol) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF7931A), Color(0xFFE2761B)],
        ),
      ),
      child: Center(
        child: Text(
          symbol[0],
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Future<void> saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = cryptocurrencies
        .where((c) => c["isFavorite"] == true)
        .map<String>((c) => c["name"])
        .toList();
    await prefs.setStringList("crypto_favorites", favorites);
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final storedFavorites = prefs.getStringList("crypto_favorites") ?? [];
    setState(() {
      for (var crypto in cryptocurrencies) {
        crypto["isFavorite"] = storedFavorites.contains(crypto["name"]);
      }
    });
  }

  void showAddCryptoBottomSheet() {
    final isMobile = Responsive.isMobile(context);
    final bottomSheetHeight =
        isMobile ? null : MediaQuery.of(context).size.height * 0.6;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1F3F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return SizedBox(
          height: bottomSheetHeight,
          child: Padding(
            padding: EdgeInsets.only(
              left: Responsive.padding(context).left,
              right: Responsive.padding(context).right,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Add Cryptocurrency",
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context,
                        mobile: 20, tablet: 22, desktop: 24),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.currency_bitcoin,
                        color: Color(0xFFF7931A)),
                    labelText: "Cryptocurrency Name",
                    labelStyle: const TextStyle(color: Colors.grey),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[800]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFF7931A)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: symbolController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.tag, color: Color(0xFFF7931A)),
                    labelText: "Symbol (e.g., BTC)",
                    labelStyle: const TextStyle(color: Colors.grey),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[800]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFF7931A)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: priceController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.attach_money,
                        color: Color(0xFFF7931A)),
                    labelText: "Current Price (USD)",
                    labelStyle: const TextStyle(color: Colors.grey),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[800]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFF7931A)),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: Responsive.responsive(
                      context: context,
                      mobile: double.infinity,
                      tablet: 400,
                      desktop: 500),
                  child: GestureDetector(
                    onTap: () {
                      if (nameController.text.isNotEmpty &&
                          symbolController.text.isNotEmpty &&
                          priceController.text.isNotEmpty) {
                        setState(() {
                          cryptocurrencies.add({
                            "name": nameController.text,
                            "id": nameController.text.toLowerCase(),
                            "symbol": symbolController.text.toUpperCase(),
                            "description": "A new cryptocurrency added by user",
                            "currentPrice": double.parse(priceController.text),
                            "isFavorite": false,
                            "imageUrl": "",
                          });
                        });
                        nameController.clear();
                        symbolController.clear();
                        priceController.clear();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cryptocurrency added successfully!'),
                            backgroundColor: Color(0xFFF7931A),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please fill all fields'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        vertical: Responsive.responsive(
                            context: context,
                            mobile: 14,
                            tablet: 16,
                            desktop: 18),
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF7931A), Color(0xFFE2761B)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.save, color: Colors.white, size: 22),
                          SizedBox(width: 8),
                          Text(
                            "Save Cryptocurrency",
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void deleteCrypto(String cryptoName) {
    setState(() {
      cryptocurrencies.removeWhere((crypto) => crypto["name"] == cryptoName);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$cryptoName removed from list'),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchCryptocurrencies();
  }

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.padding(context);
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);
    final isDesktop = Responsive.isDesktop(context);

    List<Map<String, dynamic>> displayedCryptos = [];
    if (_selectedNavIndex == 0) {
      displayedCryptos = cryptocurrencies;
    } else if (_selectedNavIndex == 1) {
      displayedCryptos =
          cryptocurrencies.where((c) => c["isFavorite"] == true).toList();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F26),
      appBar: isDesktop
          ? null
          : AppBar(
              title: Text(
                _selectedNavIndex == 0 ? 'Crypto Portfolio' : 'Favorites',
                style: TextStyle(
                  fontSize:
                      Responsive.fontSize(context, mobile: 18, tablet: 20),
                ),
              ),
              backgroundColor: const Color(0xFF1A1F3F),
              elevation: 0,
              actions: [
                if (_selectedNavIndex == 0)
                  IconButton(
                    onPressed: showAddCryptoBottomSheet,
                    icon: const Icon(Icons.add, color: Color(0xFFF7931A)),
                  ),
              ],
            ),
      body: Row(
        children: [
          // Navigation Rail for tablet/desktop
          if (isTablet || isDesktop)
            Container(
              width: isDesktop ? 80 : 72,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1F3F),
                border: Border(
                  right: BorderSide(
                      color: const Color(0xFFF7931A).withOpacity(0.2)),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildNavItem(Icons.home, 0, 'Home'),
                  const SizedBox(height: 20),
                  _buildNavItem(Icons.favorite, 1, 'Favorites'),
                  const SizedBox(height: 20),
                  _buildNavItem(Icons.person, 2, 'Profile'),
                ],
              ),
            ),
          Expanded(
            child: Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isMobile && _selectedNavIndex == 0) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Crypto Portfolio',
                              style: TextStyle(
                                fontSize: Responsive.fontSize(context,
                                    mobile: 24, tablet: 28),
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Track your favorite cryptocurrencies',
                              style: TextStyle(
                                  color: Colors.grey[400], fontSize: 14),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: showAddCryptoBottomSheet,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF7931A), Color(0xFFE2761B)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.add,
                                color: Colors.white, size: 24),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (isMobile && _selectedNavIndex == 1) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Favorite Cryptocurrencies',
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context,
                            mobile: 24, tablet: 28),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Your most watched coins',
                      style: TextStyle(color: Colors.grey[400], fontSize: 14),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Expanded(
                    child: isLoadingCryptos
                        ? const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFF7931A)),
                            ),
                          )
                        : displayedCryptos.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.favorite_border,
                                      size: 64,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      _selectedNavIndex == 1
                                          ? 'No favorites yet'
                                          : 'No cryptocurrencies available',
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (_selectedNavIndex == 1)
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            _selectedNavIndex = 0;
                                          });
                                        },
                                        child: const Text(
                                          'Add some favorites',
                                          style: TextStyle(
                                              color: Color(0xFFF7931A)),
                                        ),
                                      ),
                                  ],
                                ),
                              )
                            : GridView.builder(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount:
                                      Responsive.gridColumns(context),
                                  crossAxisSpacing: Responsive.responsive(
                                      context: context,
                                      mobile: 12,
                                      tablet: 16,
                                      desktop: 20),
                                  mainAxisSpacing: Responsive.responsive(
                                      context: context,
                                      mobile: 12,
                                      tablet: 16,
                                      desktop: 20),
                                  childAspectRatio: Responsive.responsive(
                                      context: context,
                                      mobile: 1.2,
                                      tablet: 1.3,
                                      desktop: 1.4),
                                ),
                                itemCount: displayedCryptos.length,
                                itemBuilder: (context, index) {
                                  return buildCryptoItem(
                                      displayedCryptos[index],
                                      cryptocurrencies
                                          .indexOf(displayedCryptos[index]),
                                      context);
                                },
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
              currentIndex: _selectedNavIndex,
              onTap: (index) {
                setState(() {
                  _selectedNavIndex = index;
                });
              },
              backgroundColor: const Color(0xFF1A1F3F),
              selectedItemColor: const Color(0xFFF7931A),
              unselectedItemColor: Colors.grey,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.favorite), label: 'Favorites'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.person), label: 'Profile'),
              ],
            )
          : null,
    );
  }

  Widget _buildNavItem(IconData icon, int index, String label) {
    final isSelected = _selectedNavIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedNavIndex = index;
        });
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFF7931A).withOpacity(0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isSelected ? const Color(0xFFF7931A) : Colors.grey,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isSelected ? const Color(0xFFF7931A) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
