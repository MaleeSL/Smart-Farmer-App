import 'package:flutter/material.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  bool isDarkMode = false;

  final List<Map<String, dynamic>> marketItems = [
    {
      "name": "Rice (Nadu)",
      "unit": "Per kg",
      "price": "220.00",
      "oldPrice": "210.00",
      "change": "+4.8%",
      "isUp": true,
      "icon": Icons.rice_bowl,
      "region": "Polonnaruwa",
    },
    {
      "name": "Coconut",
      "unit": "Per nut",
      "price": "120.00",
      "oldPrice": "110.00",
      "change": "+9.1%",
      "isUp": true,
      "icon": Icons.eco,
      "region": "Kurunegala",
    },
    {
      "name": "Tea Leaves",
      "unit": "Per kg",
      "price": "340.00",
      "oldPrice": "355.00",
      "change": "-4.2%",
      "isUp": false,
      "icon": Icons.local_florist,
      "region": "Nuwara Eliya",
    },
    {
      "name": "Rubber",
      "unit": "Per kg",
      "price": "185.00",
      "oldPrice": "180.00",
      "change": "+2.8%",
      "isUp": true,
      "icon": Icons.spa,
      "region": "Kegalle",
    },
    {
      "name": "Tomato",
      "unit": "Per kg",
      "price": "280.00",
      "oldPrice": "300.00",
      "change": "-6.7%",
      "isUp": false,
      "icon": Icons.local_pizza,
      "region": "Dambulla",
    },
    {
      "name": "Big Onion",
      "unit": "Per kg",
      "price": "260.00",
      "oldPrice": "250.00",
      "change": "+4.0%",
      "isUp": true,
      "icon": Icons.circle,
      "region": "Jaffna",
    },
  ];

  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF121212) : const Color(0xFFF7F9F7);

  Color get cardColor =>
      isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

  Color get textColor =>
      isDarkMode ? Colors.white : Colors.black;

  Color get subTextColor =>
      isDarkMode ? Colors.white70 : Colors.grey.shade600;

  Color get headerChipColor =>
      isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey.shade200;

  Color get iconBgColor =>
      isDarkMode ? const Color(0xFF2B2B2B) : const Color(0xFFFFF9E7);

  void _toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  void _showAddMarketItemDialog() {
    final nameController = TextEditingController();
    final unitController = TextEditingController();
    final priceController = TextEditingController();
    final regionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Add New Crop Price",
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _buildDialogField(nameController, "Crop Name"),
                const SizedBox(height: 12),
                _buildDialogField(unitController, "Unit (ex: Per kg)"),
                const SizedBox(height: 12),
                _buildDialogField(priceController, "Price"),
                const SizedBox(height: 12),
                _buildDialogField(regionController, "Region"),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty ||
                    unitController.text.trim().isEmpty ||
                    priceController.text.trim().isEmpty ||
                    regionController.text.trim().isEmpty) {
                  return;
                }

                setState(() {
                  marketItems.insert(0, {
                    "name": nameController.text.trim(),
                    "unit": unitController.text.trim(),
                    "price": priceController.text.trim(),
                    "oldPrice": priceController.text.trim(),
                    "change": "0.0%",
                    "isUp": true,
                    "icon": Icons.agriculture,
                    "region": regionController.text.trim(),
                  });
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("New market item added")),
                );
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  void _showEditPriceDialog(int index) {
    final item = marketItems[index];
    final priceController = TextEditingController(text: item["price"]);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Update Price",
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: priceController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              labelText: "New Price",
              labelStyle: TextStyle(color: subTextColor),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: subTextColor),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.green),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final newPriceText = priceController.text.trim();
                final oldPrice = double.tryParse(item["price"]) ?? 0.0;
                final newPrice = double.tryParse(newPriceText);

                if (newPrice == null) return;

                double percentChange = 0.0;
                if (oldPrice != 0) {
                  percentChange = ((newPrice - oldPrice) / oldPrice) * 100;
                }

                setState(() {
                  marketItems[index]["oldPrice"] = item["price"];
                  marketItems[index]["price"] = newPrice.toStringAsFixed(2);
                  marketItems[index]["isUp"] = newPrice >= oldPrice;

                  if (percentChange >= 0) {
                    marketItems[index]["change"] =
                        "+${percentChange.toStringAsFixed(1)}%";
                  } else {
                    marketItems[index]["change"] =
                        "${percentChange.toStringAsFixed(1)}%";
                  }
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("${item["name"]} price updated"),
                  ),
                );
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: subTextColor),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: subTextColor),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.green),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          "Market Prices",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        backgroundColor: cardColor,
        foregroundColor: textColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            onPressed: _toggleTheme,
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: textColor,
            ),
          ),
          IconButton(
            onPressed: _showAddMarketItemDialog,
            icon: Icon(Icons.add_circle_outline, color: textColor),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMarketHeader(),
            const SizedBox(height: 20),
            _buildSummaryCard(),
            const SizedBox(height: 20),

            ...List.generate(
              marketItems.length,
              (index) => _marketItem(
                index,
                marketItems[index]["name"],
                marketItems[index]["unit"],
                marketItems[index]["price"],
                marketItems[index]["oldPrice"],
                marketItems[index]["change"],
                marketItems[index]["isUp"],
                marketItems[index]["icon"],
                marketItems[index]["region"],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddMarketItemDialog,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMarketHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "LIVE MARKET",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: subTextColor,
            letterSpacing: 1.2,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: headerChipColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            "Sri Lanka Regional Average",
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1F2A1F) : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Market Overview",
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Track Sri Lankan crop prices, add new items, update values, and monitor changed market rates easily.",
            style: TextStyle(
              color: subTextColor,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _summaryMiniCard("Items", marketItems.length.toString()),
              const SizedBox(width: 10),
              _summaryMiniCard(
                "Updated",
                marketItems
                    .where((item) => item["price"] != item["oldPrice"])
                    .length
                    .toString(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryMiniCard(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF2D3A2D) : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: subTextColor,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _marketItem(
    int index,
    String name,
    String unit,
    String price,
    String oldPrice,
    String change,
    bool isUp,
    IconData icon,
    String region,
  ) {
    final bool isEdited = price != oldPrice;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDarkMode
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.brown[400], size: 24),
              ),
              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "$unit • $region",
                      style: TextStyle(
                        color: subTextColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Rs. $price",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        isUp ? Icons.trending_up : Icons.trending_down,
                        size: 14,
                        color: isUp ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        change,
                        style: TextStyle(
                          color: isUp ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          if (isEdited) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDarkMode
                    ? const Color(0xFF2A2A2A)
                    : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Previous Price: Rs. $oldPrice  →  Updated Price: Rs. $price",
                style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showEditPriceDialog(index),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text("Edit Price"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,
                    side: BorderSide(color: isDarkMode ? Colors.white24 : Colors.black12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}