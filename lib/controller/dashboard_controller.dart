import 'dart:convert';
import 'dart:math';
import 'package:get/get.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class DashboardC extends GetxController {
  // ============================
  // SENSOR DATA
  // ============================
  RxDouble humidity = 0.0.obs;
  RxDouble humidity2 = 0.0.obs;
  RxDouble humidityAvg = 0.0.obs;

  RxDouble temperature = 0.0.obs;
  RxDouble temperature2 = 0.0.obs;
  RxDouble temperatureAvg = 0.0.obs;

  RxString email = "user@gmail.com".obs;

  // ============================
  // MQTT CLIENT
  // ============================
  late MqttServerClient client;

  @override
  void onInit() {
    super.onInit();
    connectMQTT();
  }

  // RANDOM CLIENT ID
  String generateClientID() {
    final rand = Random();
    return "flutter_client_${rand.nextInt(999999)}";
  }

  // CONNECT MQTT
  Future<void> connectMQTT() async {
    client = MqttServerClient("broker.hivemq.com", generateClientID());

    client.port = 1883;
    client.logging(on: false);
    client.keepAlivePeriod = 20;
    client.autoReconnect = true;

    client.onDisconnected = () {
      print("⚠️ MQTT DISCONNECTED");
    };

    client.onConnected = () {
      print("✔️ MQTT CONNECTED");
      client.subscribe("sensorgh", MqttQos.atLeastOnce);
    };

    try {
      print("🔌 Connecting to MQTT...");
      await client.connect();
    } catch (e) {
      print("❌ MQTT ERROR: $e");
      client.disconnect();
      return;
    }

    // ============================
    // MQTT LISTENER (FILTER TOTAL)
    // ============================
    client.updates?.listen((messages) {
      try {
        final MqttPublishMessage recMsg =
            messages[0].payload as MqttPublishMessage;

        final payloadString =
            MqttPublishPayload.bytesToStringAsString(
                recMsg.payload.message);

        if (payloadString.isEmpty) return;

        // 🔥 FILTER 1: HARUS JSON OBJECT
        if (!payloadString.trim().startsWith('{')) return;

        final decoded = jsonDecode(payloadString);

        // 🔥 FILTER 2: HARUS MAP
        if (decoded is! Map<String, dynamic>) return;

        // ✅ HANYA JSON VALID YANG MASUK SINI
        print("📩 MQTT JSON DITERIMA");

        final Map<String, dynamic> data = decoded;

        if (data["sensor1"] != null) {
          humidity.value =
              (data["sensor1"]["kelembapan1"] ?? 0).toDouble();
          temperature.value =
              (data["sensor1"]["suhu1"] ?? 0).toDouble();
        }

        if (data["sensor2"] != null) {
          humidity2.value =
              (data["sensor2"]["kelembapan2"] ?? 0).toDouble();
          temperature2.value =
              (data["sensor2"]["suhu2"] ?? 0).toDouble();
        }

        if (data["avg"] != null) {
          humidityAvg.value =
              (data["avg"]["kelembapan_avg"] ?? 0).toDouble();
          temperatureAvg.value =
              (data["avg"]["suhu_avg"] ?? 0).toDouble();
        }
      } catch (_) {
        // payload rusak → abaikan total
        return;
      }
    });
  }
}
