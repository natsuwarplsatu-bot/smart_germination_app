import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import '../services/api_services.dart';

class ReportC extends GetxController {
  RxString monthName = "".obs;
  RxList<Map<String, String>> dayList = <Map<String, String>>[].obs;
  Rx<DateTime> selectedDate = DateTime.now().obs;

  RxBool isLoading = false.obs;
  RxBool hasData = true.obs;

  // DATA CHART
  RxMap<String, List<double>> chartData =
      <String, List<double>>{}.obs;

  ScrollController scrollC = ScrollController();

  List<String> hari = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  List<String> bulan = [
    "January","February","March","April","May","June",
    "July","August","September","October","November","December"
  ];

  @override
  void onInit() {
    super.onInit();
    setToday();
    fetchReportData();
  }

  void setToday() {
    DateTime now = DateTime.now();
    monthName.value = "${bulan[now.month - 1]} ${now.year}";
    generateDayList(now);
  }

  // =============================
  // GENERATE 6 HARI
  // =============================
  void generateDayList(DateTime centerDay) {
    List<Map<String, String>> temp = [];

    for (int i = -2; i <= 3; i++) {
      DateTime d = centerDay.add(Duration(days: i));
      temp.add({
        "day": hari[d.weekday - 1],
        "date": d.day.toString(),
        "isSelected": i == 0 ? "1" : "0",
        "fullDate": DateFormat("yyyy-MM-dd").format(d),
      });
    }

    selectedDate.value = centerDay;
    dayList.value = temp;
    monthName.value = "${bulan[centerDay.month - 1]} ${centerDay.year}";

    Future.delayed(const Duration(milliseconds: 150), scrollToSelected);
  }

  // =============================
  // SCROLL OTOMATIS
  // =============================
  void scrollToSelected() {
    int index = dayList.indexWhere((e) => e["isSelected"] == "1");
    if (index < 0) return;

    scrollC.animateTo(
      index * 90,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  // =============================
  // PILIH TANGGAL
  // =============================
  void selectDate(int index) {
    for (int i = 0; i < dayList.length; i++) {
      dayList[i]["isSelected"] = i == index ? "1" : "0";
    }

    selectedDate.value =
        DateFormat("yyyy-MM-dd").parse(dayList[index]["fullDate"]!);

    dayList.refresh();
    fetchReportData();
    scrollToSelected();
  }

  // =============================
  // PINDAH BULAN (FIX ERROR KAMU)
  // =============================
  void nextMonth() {
    DateTime now = selectedDate.value;
    DateTime next = DateTime(now.year, now.month + 1, now.day);
    generateDayList(next);
    fetchReportData();
  }

  void prevMonth() {
    DateTime now = selectedDate.value;
    DateTime prev = DateTime(now.year, now.month - 1, now.day);
    generateDayList(prev);
    fetchReportData();
  }

  // =============================
  // AMBIL DATA DARI API
  // =============================
  Future<void> fetchReportData() async {
    isLoading.value = true;
    hasData.value = true;

    try {
      final allData = await ApiService.getSensorLog();
      final selected =
          DateFormat('yyyy-MM-dd').format(selectedDate.value);

      final filtered = allData.where((e) {
        return e['time'].toString().substring(0, 10) == selected;
      }).toList();

      if (filtered.isEmpty) {
        hasData.value = false;
        chartData.clear();
        return;
      }

      chartData.value = {
        "suhu1": filtered.map<double>((e) => (e['suhu1'] as num).toDouble()).toList(),
        "hum1": filtered.map<double>((e) => (e['kelembapan1'] as num).toDouble()).toList(),
        "suhu2": filtered.map<double>((e) => (e['suhu2'] as num).toDouble()).toList(),
        "hum2": filtered.map<double>((e) => (e['kelembapan2'] as num).toDouble()).toList(),
        "avg_suhu": filtered.map<double>((e) => (e['avg_suhu'] as num).toDouble()).toList(),
        "avg_hum": filtered.map<double>((e) => (e['avg_kelembapan'] as num).toDouble()).toList(),
      };
    } catch (e) {
      hasData.value = false;
      chartData.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
