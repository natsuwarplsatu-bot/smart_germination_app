import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/bottom_nav.dart';
import '/controller/controller_akuator.dart';
import '/services/api_services.dart';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class AkuatorPage extends StatefulWidget {
  const AkuatorPage({super.key});

  @override
  State<AkuatorPage> createState() => _AkuatorPageState();
}

class _AkuatorPageState extends State<AkuatorPage> {
  final controller = Get.put(AkuatorController());

  late MqttServerClient client;

  double avgTemp = 0;
  double avgHum = 0;

  @override
  void initState() {
    super.initState();
    setupMqtt();
    loadAvgSensor();
  }

  // ================= MQTT =================
  Future<void> setupMqtt() async {
    client = MqttServerClient('broker.hivemq.com', 'flutter_akuator');
    client.port = 1883;
    client.keepAlivePeriod = 20;

    final connMess =
        MqttConnectMessage().withClientIdentifier('flutter_akuator').startClean();
    client.connectionMessage = connMess;

    await client.connect();
    sendJsonToMqtt();
  }

  // ================= API AVG =================
  Future<void> loadAvgSensor() async {
    try {
      final data = await ApiService.getSensorLog();
      if (data.isEmpty) return;

      final last = data.last;

      setState(() {
        avgTemp = (last['avg_suhu'] ?? 0).toDouble();
        avgHum = (last['avg_kelembapan'] ?? 0).toDouble();
      });
    } catch (e) {
      debugPrint("API ERROR: $e");
    }
  }

  // ================= MQTT SEND =================
  void sendJsonToMqtt() {
    if (client.connectionStatus?.state != MqttConnectionState.connected) return;

    final payload = {
      "lampu1": controller.grow1.value ? 1 : 0,
      "lampu2": controller.grow2.value ? 1 : 0,
      "lampu3": controller.grow3.value ? 1 : 0,
      "lampu4": controller.grow4.value ? 1 : 0,
      "exhaustfan": controller.exhaustFan.value ? 1 : 0,
      "mistmaker": controller.mistMaker.value ? 1 : 0,
      "mistfan": controller.mistFan.value ? 1 : 0,
    };

    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonEncode(payload));

    client.publishMessage("kontrolgh", MqttQos.atLeastOnce, builder.payload!);
  }

  void notifyAndSend(Function fn) {
    fn();
    sendJsonToMqtt();
    setState(() {});
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const BottomNav(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              headerSection(),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    buildGrowLightCard(),
                    const SizedBox(height: 18),
                    buildMistControlSwitch(),
                    const SizedBox(height: 18),
                    buildSwitchTile(
                      label: "Exhaust Fan",
                      icon: Icons.air,
                      value: controller.exhaustFan,
                      onChanged: (v) =>
                          notifyAndSend(() => controller.exhaustFan.value = v),
                    ),
                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HEADER (DESAIN TIDAK DIUBAH) =================
  Widget headerSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: const BoxDecoration(
        color: Color(0xFF5FAEFF),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(60),
          bottomRight: Radius.circular(60),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Akuator",
            style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          const SizedBox(height: 6),
          const Text(
            "Wednesday, 10 Desember 2025",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF69B1FF),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Flexible(
                      child: HeaderInfoBox(
                        icon: Icons.thermostat,
                        value: "${avgTemp.toStringAsFixed(1)}°C",
                        label: "Temperature",
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: HeaderInfoBox(
                        icon: Icons.water_drop,
                        value: "${avgHum.toStringAsFixed(1)}%",
                        label: "Humidity",
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Flexible(
                      child: Obx(
                        () => HeaderStatusBox(
                          icon: Icons.lightbulb_outline,
                          label:
                              "${controller.activeGrowCount.value} Aktif",
                          color: Colors.orange,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Flexible(
                      child: HeaderStatusBox(
                        icon: Icons.circle,
                        label: "Normal",
                        color: Colors.greenAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // ================= GROW LIGHT =================
  Widget buildGrowLightCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleRow(Icons.tips_and_updates, "Grow Light Control"),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: toggleSmall("Grow light 1", controller.grow1)),
              const SizedBox(width: 14),
              Expanded(child: toggleSmall("Grow light 2", controller.grow2)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: toggleSmall("Grow light 3", controller.grow3)),
              const SizedBox(width: 14),
              Expanded(child: toggleSmall("Grow light 4", controller.grow4)),
            ],
          ),
        ],
      ),
    );
  }

  // ================= MIST SWITCH =================
  Widget buildMistControlSwitch() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleRow(Icons.cloud_outlined, "Mist Maker Control"),
          const SizedBox(height: 16),
          buildSwitchTile(
            label: "Mist Maker",
            icon: Icons.cloud_outlined,
            value: controller.mistMaker,
            onChanged: (v) =>
                notifyAndSend(() => controller.mistMaker.value = v),
          ),
          const SizedBox(height: 14),
          buildSwitchTile(
            label: "Mist Fan",
            icon: Icons.air,
            value: controller.mistFan,
            onChanged: (v) =>
                notifyAndSend(() => controller.mistFan.value = v),
          ),
        ],
      ),
    );
  }

  Widget toggleSmall(String label, RxBool value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Obx(
            () => Switch(
              value: value.value,
              onChanged: (v) =>
                  notifyAndSend(() => value.value = v),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSwitchTile({
    required String label,
    required IconData icon,
    required RxBool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 14),
          Expanded(child: Text(label)),
          Obx(() => Switch(value: value.value, onChanged: onChanged)),
        ],
      ),
    );
  }

  BoxDecoration cardDecoration() => BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(26),
      );

  Widget titleRow(IconData icon, String title) => Row(
        children: [
          Icon(icon),
          const SizedBox(width: 8),
          Text(
            title,
            style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      );
}

// ================= HEADER WIDGETS =================
class HeaderInfoBox extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const HeaderInfoBox({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
              Text(
                label,
                style:
                    const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          )
        ],
      ),
    );
  }
}

class HeaderStatusBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const HeaderStatusBox({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
