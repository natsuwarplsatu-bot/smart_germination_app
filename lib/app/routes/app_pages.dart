import 'package:get/get.dart';
import '../modules/dashboard/dashboard_page.dart';
import '../modules/report/report_page.dart';
import '../modules/akuator/akuator_page.dart';

class AppRoutes {
  static const dashboard = '/dashboard';
  static const report = '/report';
  static const akuator = '/akuator';
}

final routes = [
  GetPage(name: AppRoutes.dashboard, page: () => DashboardPage()),
  GetPage(name: AppRoutes.report, page: () => ReportPage()),
  GetPage(name: AppRoutes.akuator, page: () => AkuatorPage()),
];
