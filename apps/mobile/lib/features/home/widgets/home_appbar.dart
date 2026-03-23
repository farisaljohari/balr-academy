import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/features/home/providers/level_provider.dart';
import 'package:balr_mobile_app/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:balr_mobile_app/features/notifications/presentation/bloc/notifications_event.dart';
import 'package:balr_mobile_app/features/notifications/presentation/bloc/notifications_state.dart';
import 'package:balr_mobile_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 40),
          Consumer<LevelProvider>(
            builder: (context, levelProvider, _) => Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.goldMiddle, width: 1),
              ),
              child: Row(
                children: [
                  _buildToggleButton(context, 'Beginner', levelProvider),
                  _buildToggleButton(context, 'Advanced', levelProvider),
                ],
              ),
            ),
          ),
          _buildNotificationButton(context),
        ],
      ),
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        int unreadCount = 0;
        if (state is NotificationsLoaded) {
          unreadCount = state.unreadCount;
        } else if (state is UnreadCountLoaded) {
          unreadCount = state.count;
        }

        return GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const NotificationsScreen()),
            );
            // Refresh unread count when returning from notifications screen
            if (context.mounted) {
              context.read<NotificationsBloc>().add(const LoadUnreadCount());
            }
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.goldMiddle.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none,
                    color: AppColors.goldMiddle),
                if (unreadCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildToggleButton(BuildContext context, String label, LevelProvider levelProvider) {
    final isSelected = levelProvider.selectedLevel == label;
    return GestureDetector(
      onTap: () {
        levelProvider.setLevel(label);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.goldGradientHorizontal : null,
          color: isSelected ? null : Colors.black,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
