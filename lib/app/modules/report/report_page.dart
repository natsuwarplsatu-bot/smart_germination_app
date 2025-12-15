import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/bottom_nav.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:smart_germination_app/controller/controller_report.dart';

class ReportPage extends StatelessWidget {
  ReportPage({super.key});

  final ReportC c = Get.put(ReportC());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffe7e7ee),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              header(),
              const SizedBox(height: 25),
              Obx(() {
                if (c.isLoading.value) {
                  return const Padding(
                    padding: EdgeInsets.all(60),
                    child: CircularProgressIndicator(),
                  );
                }

                if (!c.hasData.value || c.chartData.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Text(
                      "Belum ada data",
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  );
                }

                final data = c.chartData;

                return Column(
                  children: [
                    buildChartCard("Suhu Sensor 1 (°C)", data["suhu1"]!),
                    buildChartCard("Kelembapan Sensor 1 (%)", data["hum1"]!),
                    buildChartCard("Suhu Sensor 2 (°C)", data["suhu2"]!),
                    buildChartCard("Kelembapan Sensor 2 (%)", data["hum2"]!),
                    buildChartCard("Avg Suhu (°C)", data["avg_suhu"]!),
                    buildChartCard("Avg Kelembapan (%)", data["avg_hum"]!),
                    const SizedBox(height: 80),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }

  // =============================
  // HEADER
  // =============================
  Widget header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 30),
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
          const Text(
            "Report",
            style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          monthSelector(),
          const SizedBox(height: 20),
          dateList(),
        ],
      ),
    );
  }

  Widget monthSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month, color: Color(0xff4fa9f7)),
          const SizedBox(width: 10),
          Expanded(
            child: Obx(() => Text(
                  c.monthName.value,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                )),
          ),
          InkWell(
              onTap: c.prevMonth,
              child: const Icon(Icons.arrow_back_ios, size: 20)),
          const SizedBox(width: 10),
          InkWell(
              onTap: c.nextMonth,
              child: const Icon(Icons.arrow_forward_ios, size: 20)),
        ],
      ),
    );
  }

  Widget dateList() {
    return SizedBox(
      height: 60,
      child: Obx(() => ListView.builder(
            controller: c.scrollC,
            scrollDirection: Axis.horizontal,
            itemCount: c.dayList.length,
            itemBuilder: (context, index) {
              final d = c.dayList[index];
              final isSelected = d['isSelected'] == "1";

              return InkWell(
                onTap: () => c.selectDate(index),
                child: Container(
                  width: 80,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(d['day']!,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(d['date']!,
                          style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                ),
              );
            },
          )),
    );
  }

  // =============================
  // CHART CARD (0–100 AMAN)
  // =============================
  Widget buildChartCard(String title, List<double> values) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36), // 🔥 ruang atas
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.12),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          SizedBox(
            height: 260, // 🔥 tinggi ditambah
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: values.length * 40,
                child: BarChart(
                  BarChartData(
                    minY: 0,
                    maxY: 100, // ✅ TETAP 100

                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 20,
                          reservedSize: 46,
                          getTitlesWidget: (value, meta) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                value.toInt().toString(),
                                style: const TextStyle(fontSize: 11),
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                value.toInt().toString().padLeft(2, '0'),
                                style: const TextStyle(fontSize: 10),
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      show: true,
                      horizontalInterval: 20,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Colors.grey.withOpacity(0.3),
                        strokeWidth: 1,
                        dashArray: [6, 6],
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(values.length, (i) {
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: values[i],
                            width: 14,
                            borderRadius: BorderRadius.circular(8),
                            color: const Color(0xff4fa9f7),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
