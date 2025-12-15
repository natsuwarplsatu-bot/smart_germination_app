import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import '../../widgets/bottom_nav.dart';
import '../notification/notification_page.dart';
import 'package:smart_germination_app/controller/dashboard_controller.dart';

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});

  final DashboardC c = Get.put(DashboardC());
  final RxString searchQuery = "".obs;
  final TextEditingController searchC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f6f6),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ==================================================================
              // HEADER (UPDATED)
              // ==================================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 35),
                decoration: const BoxDecoration(
                  color: Color(0xff4fa9f7),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(35),
                    bottomRight: Radius.circular(35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          child: Icon(Icons.person, color: Colors.white),
                          backgroundColor: Colors.grey,
                          radius: 22,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Selamat datang",
                              style: TextStyle(color: Colors.white, fontSize: 13),
                            ),
                            Obx(
                              () => Text(
                                c.email.value,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => Get.to(() => const NotificationPage()),
                          child: const Icon(Icons.notifications, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Text(
                      "Smart Germination\nChamber",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ==================================================================
                    // SEARCH BOX (UPDATED FIX LAYOUT)
                    // ==================================================================
                    Container(
                      margin: const EdgeInsets.only(top: 10, bottom: 5),
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 15),

                          GestureDetector(
                            onTap: () {
                              searchQuery.value = searchC.text;
                            },
                            child: Icon(Icons.search,
                                color: Colors.grey.shade600, size: 23),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: TextField(
                              controller: searchC,
                              onSubmitted: (val) => searchQuery.value = val,
                              style: const TextStyle(fontSize: 15),
                              decoration: InputDecoration(
                                hintText: "Search...",
                                border: InputBorder.none,
                                hintStyle: TextStyle(color: Colors.grey.shade500),
                              ),
                            ),
                          ),

                          const SizedBox(width: 15),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ==================================================================
              // HASIL SEARCH
              // ==================================================================
              Obx(() {
                if (searchQuery.value.isEmpty) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Hasil pencarian: \"${searchQuery.value}\"",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }),

              const SizedBox(height: 10),

              // ==================================================================
              // HUMIDITY CARD
              // ==================================================================
              Obx(() {
                if (searchQuery.value.isNotEmpty &&
                    !searchQuery.value.toLowerCase().contains("humidity")) {
                  return const SizedBox();
                }

                return buildSensorCard(
                  title: "Humidity",
                  icon: Icons.water_drop,
                  value: c.humidityAvg.value,
                  value2_1: c.humidity.value,
                  value2_2: c.humidity2.value,
                );
              }),

              const SizedBox(height: 20),

              // ==================================================================
              // TEMPERATURE CARD
              // ==================================================================
              Obx(() {
                if (searchQuery.value.isNotEmpty &&
                    !searchQuery.value.toLowerCase().contains("temperature")) {
                  return const SizedBox();
                }

                return buildSensorCard(
                  title: "Temperature",
                  icon: Icons.thermostat,
                  value: c.temperatureAvg.value,
                  value2_1: c.temperature.value,
                  value2_2: c.temperature2.value,
                );
              }),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }

  // ==================================================================
  // SENSOR CARD
  // ==================================================================
  Widget buildSensorCard({
    required String title,
    required IconData icon,
    required double value,
    required double value2_1,
    required double value2_2,
  }) {
    return Container(
      width: 350,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.grey, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 15, color: Colors.black87),
                  ),
                ],
              ),
              const Icon(Icons.more_vert, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 10),

          Center(
            child: SizedBox(
              height: 180,
              child: SfRadialGauge(
                axes: [
                  RadialAxis(
                    minimum: 0,
                    maximum: 100,
                    startAngle: 180,
                    endAngle: 0,
                    showTicks: true,
                    showLabels: true,
                    labelOffset: 18,
                    axisLineStyle: AxisLineStyle(
                      thickness: 15,
                      cornerStyle: CornerStyle.bothCurve,
                      gradient: SweepGradient(
                        colors: [
                          const Color(0xff7B2FF7),
                          const Color(0xffFF5EFF),
                        ],
                      ),
                    ),
                    pointers: [
                      NeedlePointer(
                        value: value,
                        needleColor: Colors.pinkAccent,
                        enableAnimation: true,
                        needleLength: 0.7,
                        knobStyle: const KnobStyle(
                          knobRadius: 0.05,
                          color: Colors.white,
                        ),
                      ),
                    ],
                    ranges: [
                      GaugeRange(
                        startValue: 0,
                        endValue: value,
                        gradient: SweepGradient(
                          colors: [
                            const Color(0xffC87DFF),
                            const Color(0xffFF83FF).withOpacity(0.2),
                          ],
                        ),
                        startWidth: 15,
                        endWidth: 15,
                      ),
                    ],
                    annotations: [
                      GaugeAnnotation(
                        widget: Text(
                          "${value.toStringAsFixed(1)}",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        positionFactor: 0.1,
                        angle: 90,
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child:
                    buildSmallBox("$title 1", value2_1.toStringAsFixed(1)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child:
                    buildSmallBox("$title 2", value2_2.toStringAsFixed(1)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildSmallBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
