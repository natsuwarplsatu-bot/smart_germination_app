import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../dashboard/dashboard_page.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      // APPBAR
      appBar: AppBar(
        backgroundColor: const Color(0xFF56A9FF),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Get.off(() => DashboardPage());  
          },
        ),
        title: const Text(
          "Notification",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),

      // BODY
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _notifCard(
              icon: Icons.thermostat,
              iconColor: Colors.orange.shade300,
              title: "Optimal Temperature",
              subtitle: "Incubation chamber temperature is stable",
            ),
            const SizedBox(height: 12),
            _notifCard(
              icon: Icons.water_drop,
              iconColor: Colors.blue.shade300,
              title: "Normal Humidity",
              subtitle: "Humidity level is within the ideal range",
            ),
            const SizedBox(height: 12),
            _notifCard(
              icon: Icons.notifications,
              iconColor: Colors.lightBlue.shade300,
              title: "System Status",
              subtitle: "All systems are running normally",
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET KARTU NOTIFIKASI
  Widget _notifCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: iconColor.withOpacity(0.2),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
