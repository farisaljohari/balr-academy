import 'package:balr_mobile_app/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:balr_mobile_app/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:balr_mobile_app/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/home_appbar.dart';
import '../widgets/home_bottom_navbar.dart';
import '../drills/presentation/pages/home_grid.dart';
import '../sessions/presentation/pages/sessions_screen.dart';
import '../plans/presentation/pages/plans_screen.dart';
import '../widgets/home_tabs.dart';
import 'package:balr_mobile_app/features/profile/presentation/pages/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 2; // Train tab
  int _selectedTab = 0; // 0 = Drills, 1 = Sessions, 2 = Plans

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    final notificationService = NotificationService();
    await notificationService.initialize();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onTabSelected(int tab) {
    setState(() {
      _selectedTab = tab;
    });
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
        return const HomeGrid();
      case 1:
        return const SessionsScreen();
      case 2:
        return const PlansScreen();
      default:
        return const HomeGrid();
    }
  }

  Widget _buildBody() {
    // Profile tab (index 4)
    if (_selectedIndex == 4) {
      return const ProfileScreen();
    }

    // Home/Train content with tabs
    return Column(
      children: [
        HomeTabs(
          selectedTab: _selectedTab,
          onTabSelected: _onTabSelected,
        ),
        Expanded(child: _buildTabContent()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsBloc()..add(const LoadUnreadCount()),
      child: Scaffold(
        backgroundColor: _selectedIndex == 4 ? Colors.black : Colors.white,
        appBar: _selectedIndex != 4
            ? PreferredSize(
                preferredSize: const Size.fromHeight(60),
                child: const HomeAppBar(),
              )
            : null,
        body: _buildBody(),
        bottomNavigationBar: HomeBottomNavBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
