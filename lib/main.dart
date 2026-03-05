// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:restaurant/core/constants/route_constants.dart';
import 'package:restaurant/providers/auth_provider.dart';
import 'package:restaurant/providers/menu_provider.dart';
import 'package:restaurant/providers/cart_provider.dart';
import 'package:restaurant/providers/order_provider.dart';
import 'package:restaurant/providers/payment_provider.dart';
import 'package:restaurant/providers/delivery_provider.dart';
import 'package:restaurant/providers/table_provider.dart';
import 'package:restaurant/providers/booking_provider.dart';
import 'package:restaurant/providers/staff_provider.dart';
import 'package:restaurant/providers/attendance_provider.dart';
import 'package:restaurant/providers/notification_provider.dart';
import 'package:restaurant/providers/report_provider.dart';
import 'package:restaurant/providers/theme_provider.dart';
import 'package:restaurant/providers/leave_provider.dart';
import 'package:restaurant/providers/salary_provider.dart';
import 'package:restaurant/providers/invoice_provider.dart';

import 'package:restaurant/screens/splash_screen.dart';
import 'package:restaurant/screens/auth_screen.dart';

// Admin screens
import 'package:restaurant/screens/admin/admin_dashboard.dart';
import 'package:restaurant/screens/admin/manage_menu.dart';
import 'package:restaurant/screens/admin/inventory_screen.dart';
import 'package:restaurant/screens/admin/kitchen_display.dart';
import 'package:restaurant/screens/admin/reports_screen.dart';
import 'package:restaurant/screens/admin/analytics_screen.dart';
import 'package:restaurant/screens/admin/table_management.dart';
import 'package:restaurant/screens/admin/admin_orders.dart';
import 'package:restaurant/screens/admin/order_details_screen.dart';
import 'package:restaurant/screens/admin/delivery_details_screen.dart';
import 'package:restaurant/screens/admin/payment_details_screen.dart';
import 'package:restaurant/screens/admin/staff_management.dart';
import 'package:restaurant/screens/admin/attendance_screen.dart';
import 'package:restaurant/screens/admin/leave_requests_screen.dart';
import 'package:restaurant/screens/admin/salary_generation_screen.dart';

// User screens
import 'package:restaurant/screens/user/user_dashboard.dart';
import 'package:restaurant/screens/user/menu_screen.dart';
import 'package:restaurant/screens/user/cart_screen.dart';
import 'package:restaurant/screens/user/payment_screen.dart';
import 'package:restaurant/screens/user/invoice_screen.dart';
import 'package:restaurant/screens/user/delivery_screen.dart';
import 'package:restaurant/screens/user/table_booking.dart';
import 'package:restaurant/screens/user/order_history.dart';
import 'package:restaurant/screens/user/order_detail.dart';
import 'package:restaurant/screens/user/profile_screen.dart';

// Staff screens
import 'package:restaurant/screens/staff/staff_dashboard.dart';
import 'package:restaurant/screens/staff/staff_profile.dart';
import 'package:restaurant/screens/staff/staff_notifications.dart';
import 'package:restaurant/screens/staff/staff_attendance.dart';
import 'package:restaurant/screens/staff/staff_shift_calendar.dart';
import 'package:restaurant/screens/staff/staff_leave_request.dart';
import 'package:restaurant/screens/staff/staff_salary_history.dart';

import 'package:restaurant/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local notifications
  await NotificationService().init();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;
  const MyApp({Key? key, required this.prefs}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => DeliveryProvider()),
        ChangeNotifierProvider(create: (_) => TableProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => StaffProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => LeaveProvider()),
        ChangeNotifierProvider(create: (_) => SalaryProvider()),
        ChangeNotifierProvider(create: (_) => InvoiceProvider()),
        
      
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Restaurant Management',
            debugShowCheckedModeBanner: false,
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            themeMode: themeProvider.themeMode,
            initialRoute: RouteConstants.splash,
            routes: {
              // Common
              RouteConstants.splash: (context) => const SplashScreen(),
              RouteConstants.auth: (context) => const AuthScreen(),

              // Admin
              RouteConstants.adminDashboard: (context) =>
                  const AdminDashboard(),
              RouteConstants.adminManageMenu: (context) => const ManageMenu(),
              RouteConstants.adminInventory: (context) =>
                  const InventoryScreen(),
              RouteConstants.adminKitchenDisplay: (context) =>
                  const KitchenDisplay(),
              RouteConstants.adminReports: (context) => const ReportsScreen(),
              RouteConstants.adminAnalytics: (context) =>
                  const AnalyticsScreen(),
              RouteConstants.adminTableManagement: (context) =>
                  const TableManagement(),
              RouteConstants.adminOrders: (context) => const AdminOrders(),
              RouteConstants.adminOrderDetails: (context) =>
                  const OrderDetailsScreen(),
              RouteConstants.adminDeliveryDetails: (context) =>
                  const DeliveryDetailsScreen(),
              RouteConstants.adminPaymentDetails: (context) =>
                  const PaymentDetailsScreen(),
              RouteConstants.adminStaffManagement: (context) =>
                  const StaffManagement(),
              RouteConstants.adminAttendance: (context) =>
                  const AttendanceScreen(),
              RouteConstants.adminLeaveRequests: (context) =>
                  const LeaveRequestsScreen(),
              RouteConstants.adminSalaryGeneration: (context) =>
                  const SalaryGenerationScreen(),
              
              // User
              RouteConstants.userDashboard: (context) => const UserDashboard(),
              RouteConstants.userMenu: (context) => const MenuScreen(),
              RouteConstants.userCart: (context) => const CartScreen(),
              RouteConstants.userPayment: (context) => const PaymentScreen(),
              RouteConstants.userInvoice: (context) => const InvoiceScreen(),
              RouteConstants.userDelivery: (context) => const DeliveryScreen(),
              RouteConstants.userTableBooking: (context) =>
                  const TableBookingScreen(),
              RouteConstants.userOrderHistory: (context) =>
                  const OrderHistoryScreen(),
              RouteConstants.userOrderDetail: (context) =>
                  const OrderDetailScreen(),
              RouteConstants.userProfile: (context) => const ProfileScreen(),

              // Staff
              RouteConstants.staffDashboard: (context) =>
                  const StaffDashboard(),
              RouteConstants.staffProfile: (context) => const StaffProfile(),
              RouteConstants.staffNotifications: (context) =>
                  const StaffNotifications(),
              RouteConstants.staffAttendance: (context) =>
                  const StaffAttendance(),
              RouteConstants.staffShiftCalendar: (context) =>
                  const StaffShiftCalendar(),
              RouteConstants.staffLeaveRequest: (context) =>
                  const StaffLeaveRequestScreen(),
              RouteConstants.staffSalaryHistory: (context) =>
                  const StaffSalaryHistoryScreen(),
            },
            onGenerateRoute: (settings) {
              // Handle any missing routes
              return MaterialPageRoute(
                builder: (_) => Scaffold(
                  body: Center(
                    child: Text('No route defined for ${settings.name}'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
