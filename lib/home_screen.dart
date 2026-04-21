import 'package:flutter/material.dart';
import 'crop_screen.dart';
import 'market_screen.dart';
import 'pest_screen.dart';
import 'weather_screen.dart';
import 'login_screen.dart';
import 'main.dart';
import 'weather_service.dart';
import 'control_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String userEmail;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final WeatherService weatherService = WeatherService();
  WeatherData? homeWeather;
  bool isWeatherLoading = true;

  bool get isDark => themeNotifier.value == ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    loadHomeWeather();
  }

  Future<void> loadHomeWeather() async {
    try {
      final result = await weatherService.getWeatherByCurrentLocation();
      if (!mounted) return;

      setState(() {
        homeWeather = result;
        isWeatherLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isWeatherLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, isDarkMode),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WeatherScreen()),
                ),
                child: _buildWeatherCard(isDarkMode),
              ),
              const SizedBox(height: 20),
              _buildProfileCard(isDarkMode),
              const SizedBox(height: 25),
              _buildSectionHeader("Quick Actions", "TOOLS"),
              const SizedBox(height: 15),
              _buildQuickActions(context, isDarkMode),
              const SizedBox(height: 25),
              _buildSectionHeader("Recent Alerts", "See all", showGreen: true),
              const SizedBox(height: 15),
              _buildAlertCard(
                context,
                "Fall Armyworm Detected",
                "A cluster of Fall Armyworm was reported 5.2km South.",
                const Color(0xFFFF9500),
                Icons.warning_amber_rounded,
                const PestScreen(),
                isDarkMode,
              ),
              const SizedBox(height: 12),
              _buildAlertCard(
                context,
                "Optimal Planting Window",
                "Soil temperature reached 18°C. Ideal time to plant.",
                const Color(0xFF34C759),
                Icons.info_outline,
                CropScreen(
                  userName: widget.userName,
                  userEmail: widget.userEmail,
                ),
                isDarkMode,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(isDarkMode),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showQuickCreateSheet(isDarkMode),
        backgroundColor: const Color(0xFF00FF66),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 35, color: Colors.black),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildHeader(BuildContext context, bool isDarkMode) {
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final subTextColor = isDarkMode ? Colors.white70 : Colors.grey.shade700;
    final cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(6),
          child: Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Smart Farming",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Welcome back, ${widget.userName}",
                style: TextStyle(
                  fontSize: 13,
                  color: subTextColor,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: IconButton(
            tooltip: "Toggle Theme",
            onPressed: () {
              themeNotifier.value =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: isDarkMode ? Colors.yellowAccent : Colors.black87,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: PopupMenuButton<String>(
            icon: Icon(
              Icons.settings,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
            onSelected: (value) {
              if (value == 'profile') {
                _showProfileDialog(context, isDarkMode);
              } else if (value == 'logout') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'profile',
                child: Text('Profile Details'),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Text('Logout'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherCard(bool isDarkMode) {
    final tempText = homeWeather != null
        ? "${homeWeather!.temperature.toStringAsFixed(1)}°C"
        : "--°C";

    final statusText = homeWeather != null
        ? weatherService.getWeatherLabel(homeWeather!.weatherCode)
        : "Loading...";

    final adviceText = homeWeather != null
        ? weatherService.getSmartTip(homeWeather!.weatherCode)
        : "Fetching weather for your location...";

    final weatherIcon = homeWeather != null
        ? weatherService.getWeatherIcon(homeWeather!.weatherCode)
        : Icons.cloud_queue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2C3E50),
        borderRadius: BorderRadius.circular(24),
        image: DecorationImage(
          image: const NetworkImage(
            'https://images.unsplash.com/photo-1500382017468-9049fed747ef',
          ),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(isDarkMode ? 0.55 : 0.40),
            BlendMode.darken,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isWeatherLoading)
            const Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tempText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(weatherIcon, color: Colors.yellow, size: 40),
              ],
            ),
          const SizedBox(height: 8),
          Text(
            statusText,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 15),
          Text(
            "Advice: $adviceText",
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF00FF66),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                "View 7-Day Forecast →",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(bool isDarkMode) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Colors.green,
            child: Icon(Icons.person, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.userName,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.userEmail,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDarkMode ? Colors.white70 : Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Region: Anuradhapura",
                  style: TextStyle(
                    fontSize: 13,
                    color: isDarkMode ? Colors.white70 : Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.verified,
            color: Colors.green.shade500,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDarkMode) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _actionItem(
              context,
              "Crop Advisor",
              Icons.psychology,
              CropScreen(
                userName: widget.userName,
                userEmail: widget.userEmail,
              ),
              isDarkMode,
            ),
            _actionItem(
              context,
              "Pest Scan",
              Icons.qr_code_scanner,
              const PestScreen(),
              isDarkMode,
            ),
            _actionItem(
              context,
              "Market Prices",
              Icons.trending_up,
              const MarketScreen(),
              isDarkMode,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _actionItem(
              context,
              "Machine Control",
              Icons.settings_remote,
              const ControlScreen(),
              isDarkMode,
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionItem(
    BuildContext context,
    String label,
    IconData icon,
    Widget page,
    bool isDarkMode,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      ),
      child: Column(
        children: [
          Container(
            height: 82,
            width: 100,
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                if (!isDarkMode)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: Icon(icon, color: Colors.green, size: 30),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 90,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    String title,
    String desc,
    Color color,
    IconData icon,
    Widget page,
    bool isDarkMode,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border(left: BorderSide(color: color, width: 4)),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: TextStyle(
                      color: isDarkMode ? Colors.white70 : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String action, {
    bool showGreen = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
        ),
        Text(
          action,
          style: TextStyle(
            fontSize: 12,
            color: showGreen ? Colors.green : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav(bool isDarkMode) {
    return BottomAppBar(
      color: isDarkMode ? const Color(0xFF1A1A1A) : Colors.white,
      notchMargin: 10,
      shape: const CircularNotchedRectangle(),
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _bottomNavItem(
              icon: Icons.home,
              index: 0,
              onTap: () {
                setState(() {
                  _selectedIndex = 0;
                });
              },
            ),
            _bottomNavItem(
              icon: Icons.analytics_outlined,
              index: 1,
              onTap: () {
                setState(() {
                  _selectedIndex = 1;
                });
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MarketScreen(),
                  ),
                );
              },
            ),
            const SizedBox(width: 40),
            _bottomNavItem(
              icon: Icons.group_outlined,
              index: 2,
              onTap: () {
                setState(() {
                  _selectedIndex = 2;
                });
                _showProfileDialog(context, isDarkMode);
              },
            ),
            _bottomNavItem(
              icon: Icons.settings_outlined,
              index: 3,
              onTap: () {
                setState(() {
                  _selectedIndex = 3;
                });
                _showSettingsBottomSheet(isDarkMode);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomNavItem({
    required IconData icon,
    required int index,
    required VoidCallback onTap,
  }) {
    final bool isActive = _selectedIndex == index;

    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: SizedBox(
        width: 50,
        height: 50,
        child: Icon(
          icon,
          color: isActive ? Colors.green : Colors.grey,
          size: 26,
        ),
      ),
    );
  }

  void _showQuickCreateSheet(bool isDarkMode) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 45,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Quick Create",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.psychology, color: Colors.green),
              title: Text(
                "Open Crop Advisor",
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CropScreen(
                      userName: widget.userName,
                      userEmail: widget.userEmail,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner, color: Colors.green),
              title: Text(
                "Open Pest Scan",
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PestScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.trending_up, color: Colors.green),
              title: Text(
                "Open Market Prices",
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MarketScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_remote, color: Colors.green),
              title: Text(
                "Open Machine Control",
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ControlScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsBottomSheet(bool isDarkMode) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Icon(
                  isDarkMode ? Icons.light_mode : Icons.dark_mode,
                  color: Colors.green,
                ),
                title: Text(
                  isDarkMode ? "Switch to Light Mode" : "Switch to Dark Mode",
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  themeNotifier.value =
                      isDark ? ThemeMode.light : ThemeMode.dark;
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_outline, color: Colors.green),
                title: Text(
                  "Profile Details",
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showProfileDialog(context, isDarkMode);
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(
                  "Logout",
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showProfileDialog(BuildContext context, bool isDarkMode) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          "Profile Details",
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 34,
              backgroundColor: Colors.green,
              child: Icon(Icons.person, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 14),
            Text(
              widget.userName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Email: ${widget.userEmail}",
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
            Text(
              "Region: Anuradhapura",
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
            Text(
              "Account Type: Farmer",
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }
}