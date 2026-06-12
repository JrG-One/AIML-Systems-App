import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../profile/screens/profile_screen.dart';
import '../../networking/screens/networking_screen.dart';
import 'dashboard_view.dart';
import '../../qna/screens/qna_screen.dart';
import '../../../core/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

/// Main app shell with bottom navigation.
///
/// Placeholder tabs will be replaced with actual feature modules in
/// later phases. Currently shows Agenda, Networking, Q&A, Gallery, and
/// Profile tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  DateTime? _appStartTime;
  StreamSubscription? _notificationSub;

  @override
  void initState() {
    super.initState();
    _appStartTime = DateTime.now();
    _startNotificationListener();
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    super.dispose();
  }

  void _startNotificationListener() {
    final ns = NotificationService();
    _notificationSub = ns.notificationsStream.listen((snapshot) {
      if (snapshot.docs.isEmpty) return;

      final latestDoc = snapshot.docs.first;
      final data = latestDoc.data() as Map<String, dynamic>;
      final timestamp = (data['timestamp'] as Timestamp?)?.toDate();

      // Only show if it's a new notification sent after the app started
      if (timestamp != null && _appStartTime != null && timestamp.isAfter(_appStartTime!)) {
        _showNotificationAlert(data['title'] ?? 'New Announcement', data['body'] ?? '');
      }
    });
  }

  void _showNotificationAlert(String title, String body) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: const Duration(seconds: 6),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.cyanAccent, width: 2),
            boxShadow: [
              BoxShadow(color: Colors.cyanAccent.withOpacity(0.2), blurRadius: 10, spreadRadius: 2),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                   const Icon(Icons.emergency_share_rounded, color: Colors.cyanAccent, size: 20),
                   const SizedBox(width: 8),
                   Expanded(
                     child: Text(title, 
                       style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Orbitron', fontSize: 13)),
                   ),
                ],
              ),
              const SizedBox(height: 8),
              Text(body, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  final List<_TabItem> _tabs = const [
    _TabItem(Icons.home_rounded, 'Home'),
    _TabItem(Icons.calendar_today_rounded, 'Agenda'),
    _TabItem(Icons.qr_code_scanner_rounded, 'Network'),
    _TabItem(Icons.question_answer_rounded, 'Q&A'),
    _TabItem(Icons.photo_library_rounded, 'Gallery'),
    _TabItem(Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              image: DecorationImage(
                image: const AssetImage('assets/images/aiml_bg.jpg'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.7),
                  BlendMode.darken,
                ),
              ),
            ),
          ),

          // Tab content
          IndexedStack(
            index: _currentIndex,
            children: _tabs.asMap().entries.map((entry) {
              if (entry.key == 0) return const DashboardView();
              if (entry.key == 2) return const NetworkingScreen();
              if (entry.key == 3) return const QnaScreen();
              if (entry.key == 5) return const ProfileScreen();
              return _PlaceholderTab(title: entry.value.label);
            }).toList(),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ── Glass Bottom Navigation ───────────────────────────────────────

  Widget _buildBottomNav() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          height: AppSpacing.bottomNavHeight +
              MediaQuery.of(context).padding.bottom,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.85),
            border: const Border(
              top: BorderSide(
                color: AppColors.glassBorder,
                width: 0.5,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_tabs.length, (i) {
                final isSelected = i == _currentIndex;
                final tab = _tabs[i];

                return GestureDetector(
                  onTap: () => setState(() => _currentIndex = i),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 64,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                            color: isSelected
                                ? AppColors.neonCyan.withValues(alpha: 0.12)
                                : Colors.transparent,
                          ),
                          child: Icon(
                            tab.icon,
                            size: 22,
                            color: isSelected
                                ? AppColors.neonCyan
                                : AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? AppColors.neonCyan
                                : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Models & Placeholders ──────────────────────────────────────────

class _TabItem {
  final IconData icon;
  final String label;
  const _TabItem(this.icon, this.label);
}

/// Temporary placeholder widget for tabs not yet implemented.
class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: AppColors.primaryGradient,
            ).createShader(bounds),
            child: Text(
              title,
              style: AppTextStyles.headlineLarge.copyWith(
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Coming Soon',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
