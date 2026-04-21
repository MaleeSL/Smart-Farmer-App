import 'package:flutter/material.dart';
import 'weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService weatherService = WeatherService();
  final TextEditingController searchController = TextEditingController();

  WeatherData? weather;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCurrentLocationWeather();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadCurrentLocationWeather() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await weatherService.getWeatherByCurrentLocation();
      setState(() {
        weather = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> searchWeather() async {
    final query = searchController.text.trim();

    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a city name")),
      );
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await weatherService.getWeatherBySearch(query);
      setState(() {
        weather = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF121212) : const Color(0xFFF7F9F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: isDarkMode ? Colors.white : Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Weather Advisory",
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? _buildError(isDarkMode)
              : weather == null
                  ? const Center(child: Text("No weather data"))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSearchBar(isDarkMode),
                          const SizedBox(height: 20),
                          _buildMainWeatherHeader(),
                          const SizedBox(height: 25),
                          _buildFarmingMetrics(isDarkMode),
                          const SizedBox(height: 25),
                          Text(
                            "7-DAY FORECAST",
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color:
                                  isDarkMode ? Colors.white70 : Colors.grey,
                              fontSize: 13,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 15),
                          ...weather!.forecast.map(
                            (item) => _forecastItem(
                              weatherService.formatDay(item['day']),
                              weatherService
                                  .getWeatherLabel(item['weatherCode']),
                              "${(item['max'] as double).toStringAsFixed(1)}°",
                              "${(item['min'] as double).toStringAsFixed(1)}°",
                              weatherService
                                  .getWeatherIcon(item['weatherCode']),
                              isDarkMode,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildSmartAdvisory(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildSearchBar(bool isDarkMode) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: TextField(
              controller: searchController,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
              ),
              decoration: InputDecoration(
                hintText: "Search city",
                hintStyle: TextStyle(
                  color: isDarkMode ? Colors.white54 : Colors.grey,
                ),
                prefixIcon: const Icon(Icons.search),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onSubmitted: (_) => searchWeather(),
            ),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: searchWeather,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Icon(Icons.search, color: Colors.white),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: loadCurrentLocationWeather,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Icon(Icons.my_location, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildMainWeatherHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[700]!, Colors.blue[400]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          Icon(
            weatherService.getWeatherIcon(weather!.weatherCode),
            color: Colors.white,
            size: 60,
          ),
          const SizedBox(height: 10),
          Text(
            "${weather!.temperature.toStringAsFixed(1)}°C",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            weatherService.getWeatherLabel(weather!.weatherCode),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            weather!.locationName,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFarmingMetrics(bool isDarkMode) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _metricBox(
          "Humidity",
          "${weather!.humidity.toStringAsFixed(0)}%",
          Icons.water_drop,
          Colors.blue,
          isDarkMode,
        ),
        _metricBox(
          "Wind",
          "${weather!.windSpeed.toStringAsFixed(1)} km/h",
          Icons.air,
          Colors.teal,
          isDarkMode,
        ),
        _metricBox(
          "Status",
          weatherService.getWeatherLabel(weather!.weatherCode),
          Icons.wb_sunny,
          Colors.orange,
          isDarkMode,
        ),
      ],
    );
  }

  Widget _metricBox(
    String title,
    String value,
    IconData icon,
    Color color,
    bool isDarkMode,
  ) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
            ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDarkMode ? Colors.white : Colors.black,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: isDarkMode ? Colors.white70 : Colors.grey,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _forecastItem(
    String day,
    String condition,
    String high,
    String low,
    IconData icon,
    bool isDarkMode,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 40,
            child: Text(
              day,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
          ),
          Row(
            children: [
              Icon(icon, color: Colors.blueGrey, size: 20),
              const SizedBox(width: 10),
              Text(
                condition,
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.grey,
                ),
              ),
            ],
          ),
          Text(
            "$high / $low",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartAdvisory() {
    final tip = weatherService.getSmartTip(weather!.weatherCode);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2732),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: Colors.greenAccent,
            size: 30,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              "Smart Tip: $tip",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(bool isDarkMode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 60,
              color: isDarkMode ? Colors.white70 : Colors.black54,
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage ?? "Something went wrong",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: loadCurrentLocationWeather,
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }
}