import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:balr_mobile_app/services/api_endpoint.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> with WidgetsBindingObserver {
  bool _pushEnabled = false;
  bool _trainingReminders = true;
  bool _eventReminders = true;
  bool _motivation = true;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadAll();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPushPermission();
    }
  }

  Future<void> _loadAll() async {
    await Future.wait([_checkPushPermission(), _loadPreferences()]);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _checkPushPermission() async {
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    if (mounted) {
      setState(() {
        _pushEnabled =
            settings.authorizationStatus == AuthorizationStatus.authorized;
      });
    }
  }

  Future<void> _loadPreferences() async {
    try {
      final httpService = HTTPService();
      final result = await httpService.get(
        path: ApiEndpoints.getNotificationPreferences,
        expectedResponseModel: (data) => data['data'] as Map<String, dynamic>,
      );
      if (mounted) {
        setState(() {
          _trainingReminders = result['notifyTrainingReminders'] ?? true;
          _eventReminders = result['notifyEventReminders'] ?? true;
          _motivation = result['notifyMotivation'] ?? true;
        });
      }
    } catch (e) {
      debugPrint('Failed to load notification preferences: $e');
    }
  }

  Future<void> _updatePreference(String key, bool value) async {
    setState(() => _saving = true);
    try {
      final httpService = HTTPService();
      await httpService.patch(
        path: ApiEndpoints.updateNotificationPreferences,
        body: {key: value},
        expectedResponseModel: (data) => data,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update preference'),
            backgroundColor: AppColors.errorColor,
          ),
        );
        // Revert on failure
        await _loadPreferences();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _requestPushPermission() async {
    final settings =
        await FirebaseMessaging.instance.getNotificationSettings();
    if (settings.authorizationStatus == AuthorizationStatus.notDetermined) {
      await FirebaseMessaging.instance.requestPermission();
      await _checkPushPermission();
    } else {
      // Already determined — need to go to system settings
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1A1A1A),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            title: const Text(
              'Open Settings',
              style: TextStyle(color: AppColors.whiteColor),
            ),
            content: Text(
              _pushEnabled
                  ? 'To disable push notifications, go to your device Settings > Notifications > BALR.'
                  : 'To enable push notifications, go to your device Settings > Notifications > BALR and turn on Allow Notifications.',
              style: TextStyle(
                  color: AppColors.whiteColor.withValues(alpha: 0.6)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text(
                  'OK',
                  style: TextStyle(color: AppColors.goldMiddle),
                ),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          'NOTIFICATIONS',
          style: TextStyle(
            color: AppColors.goldMiddle,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.goldMiddle),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Push notification status banner
                    _buildStatusBanner(),
                    const SizedBox(height: 24),

                    // Push permission
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(
                        'DEVICE',
                        style: TextStyle(
                          color: AppColors.goldMiddle,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    _buildCard(
                      children: [
                        _buildToggleItem(
                          icon: Icons.phone_iphone,
                          title: 'Push Notifications',
                          subtitle:
                              'Allow BALR to send notifications to your device',
                          value: _pushEnabled,
                          onChanged: (_) => _requestPushPermission(),
                          isFirst: true,
                          isLast: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Notification type preferences
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(
                        'NOTIFICATION TYPES',
                        style: TextStyle(
                          color: AppColors.goldMiddle,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    _buildCard(
                      children: [
                        _buildToggleItem(
                          icon: Icons.sports_soccer,
                          title: 'Training Reminders',
                          subtitle:
                              'Daily reminders for your scheduled training sessions',
                          value: _trainingReminders,
                          enabled: _pushEnabled,
                          onChanged: (val) {
                            setState(() => _trainingReminders = val);
                            _updatePreference(
                                'notifyTrainingReminders', val);
                          },
                          isFirst: true,
                        ),
                        _buildDivider(),
                        _buildToggleItem(
                          icon: Icons.event,
                          title: 'Event Reminders',
                          subtitle:
                              'Alerts for upcoming events on your calendar',
                          value: _eventReminders,
                          enabled: _pushEnabled,
                          onChanged: (val) {
                            setState(() => _eventReminders = val);
                            _updatePreference(
                                'notifyEventReminders', val);
                          },
                        ),
                        _buildDivider(),
                        _buildToggleItem(
                          icon: Icons.local_fire_department_outlined,
                          title: 'Motivation & Tips',
                          subtitle:
                              'Motivational messages and training tips to keep you going',
                          value: _motivation,
                          enabled: _pushEnabled,
                          onChanged: (val) {
                            setState(() => _motivation = val);
                            _updatePreference('notifyMotivation', val);
                          },
                          isLast: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Help text
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        _pushEnabled
                            ? 'Toggle individual notification types above. Push notifications must be enabled on your device to receive any alerts.'
                            : 'Enable push notifications on your device first, then customize which types of notifications you want to receive.',
                        style: TextStyle(
                          color:
                              AppColors.whiteColor.withValues(alpha: 0.35),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildStatusBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _pushEnabled
            ? AppColors.goldMiddle.withValues(alpha: 0.08)
            : AppColors.errorColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _pushEnabled
              ? AppColors.goldMiddle.withValues(alpha: 0.2)
              : AppColors.errorColor.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _pushEnabled
                  ? AppColors.goldMiddle.withValues(alpha: 0.15)
                  : AppColors.errorColor.withValues(alpha: 0.15),
            ),
            child: Icon(
              _pushEnabled
                  ? Icons.notifications_active
                  : Icons.notifications_off_outlined,
              color: _pushEnabled
                  ? AppColors.goldMiddle
                  : AppColors.errorColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _pushEnabled
                      ? 'Notifications Active'
                      : 'Notifications Off',
                  style: const TextStyle(
                    color: AppColors.whiteColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _pushEnabled
                      ? _getActiveCount()
                      : 'Enable push notifications to receive alerts',
                  style: TextStyle(
                    color: AppColors.whiteColor.withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (_saving)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
              ),
            ),
        ],
      ),
    );
  }

  String _getActiveCount() {
    final count = [_trainingReminders, _eventReminders, _motivation]
        .where((v) => v)
        .length;
    if (count == 3) return 'All notification types enabled';
    if (count == 0) return 'All notification types disabled';
    return '$count of 3 notification types enabled';
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.whiteColor.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 68),
      child: Divider(
        color: AppColors.whiteColor.withValues(alpha: 0.06),
        height: 1,
      ),
    );
  }

  Widget _buildToggleItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
    bool isFirst = false,
    bool isLast = false,
  }) {
    final opacity = enabled ? 1.0 : 0.4;
    return Padding(
      padding:
          EdgeInsets.fromLTRB(16, isFirst ? 16 : 12, 12, isLast ? 16 : 12),
      child: Row(
        children: [
          Opacity(
            opacity: opacity,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.goldMiddle.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.goldMiddle, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Opacity(
              opacity: opacity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.whiteColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors.whiteColor.withValues(alpha: 0.45),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            height: 30,
            child: FittedBox(
              child: Switch.adaptive(
                value: value && enabled,
                onChanged: enabled ? onChanged : null,
                activeTrackColor: AppColors.goldMiddle,
                activeThumbColor: AppColors.whiteColor,
                inactiveTrackColor:
                    AppColors.whiteColor.withValues(alpha: 0.1),
                inactiveThumbColor:
                    AppColors.whiteColor.withValues(alpha: 0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
