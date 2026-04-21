import 'package:flutter/material.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  String currentCommand = "Stopped";
  bool machinePower = false;

  void _sendCommand(String command) {
    if (!machinePower && command != "Power ON") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please turn on the machine first"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      currentCommand = command;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Command sent: $command"),
        backgroundColor: Colors.green,
        duration: const Duration(milliseconds: 900),
      ),
    );
  }

  void _togglePower() {
    setState(() {
      machinePower = !machinePower;
      currentCommand = machinePower ? "Power ON" : "Power OFF";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(machinePower
            ? "Machine powered ON"
            : "Machine powered OFF"),
        backgroundColor: machinePower ? Colors.green : Colors.red,
      ),
    );
  }

  Widget _directionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.green,
    double size = 74,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Ink(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, size: 34, color: color),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _statusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor:
                machinePower ? Colors.green.shade100 : Colors.red.shade100,
            child: Icon(
              machinePower ? Icons.power : Icons.power_off,
              color: machinePower ? Colors.green : Colors.red,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Machine Status",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  machinePower ? "Machine is ON" : "Machine is OFF",
                  style: TextStyle(
                    fontSize: 13,
                    color: machinePower ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Last Command: $currentCommand",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: machinePower,
            activeColor: Colors.green,
            onChanged: (_) => _togglePower(),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controlPad() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6EC),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Text(
            "Directional Control",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          _directionButton(
            icon: Icons.keyboard_arrow_up_rounded,
            label: "UP",
            onTap: () => _sendCommand("Move Up"),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _directionButton(
                icon: Icons.keyboard_arrow_left_rounded,
                label: "LEFT",
                onTap: () => _sendCommand("Move Left"),
              ),
              const SizedBox(width: 20),
              _directionButton(
                icon: Icons.stop_rounded,
                label: "STOP",
                onTap: () => _sendCommand("Stop"),
                color: Colors.red,
              ),
              const SizedBox(width: 20),
              _directionButton(
                icon: Icons.keyboard_arrow_right_rounded,
                label: "RIGHT",
                onTap: () => _sendCommand("Move Right"),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _directionButton(
            icon: Icons.keyboard_arrow_down_rounded,
            label: "DOWN",
            onTap: () => _sendCommand("Move Down"),
          ),
        ],
      ),
    );
  }

  Widget _manualButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Quick Commands",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.grey,
            fontSize: 13,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _togglePower,
                style: ElevatedButton.styleFrom(
                  backgroundColor: machinePower ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: Icon(machinePower ? Icons.power_off : Icons.power),
                label: Text(machinePower ? "Turn OFF" : "Turn ON"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _sendCommand("Emergency Stop"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.warning_amber_rounded),
                label: const Text("Emergency"),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        title: const Text(
          "Machine Control",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _statusCard(),
            const SizedBox(height: 18),
            Row(
              children: [
                _infoCard(
                  "Power",
                  machinePower ? "ON" : "OFF",
                  Icons.bolt,
                  machinePower ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 12),
                _infoCard(
                  "Command",
                  currentCommand,
                  Icons.settings_remote,
                  Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 22),
            _controlPad(),
            const SizedBox(height: 22),
            _manualButtons(),
          ],
        ),
      ),
    );
  }
}