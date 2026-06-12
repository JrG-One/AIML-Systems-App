import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/neon_glow.dart';
import '../../committees/screens/oc_screen.dart';
import '../../committees/screens/volunteers_screen.dart';
import '../data/conference_data.dart';
import '../../qna/screens/qna_screen.dart';
import 'keynotes_screen.dart';
import '../../agenda/screens/agenda_screen.dart';
import '../../journey/screens/journey_screen.dart';
import 'announcements_screen.dart';
import '../../feedback/screens/feedback_screen.dart';
import '../../networking/screens/networking_screen.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late Timer _timer;
  Duration _timeLeft = Duration.zero;
  final DateTime _conferenceDate = DateTime(2026, 10, 6);

  @override
  void initState() {
    super.initState();
    _updateTimeLeft();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTimeLeft();
    });
  }

  void _updateTimeLeft() {
    final now = DateTime.now();
    setState(() {
      if (_conferenceDate.isAfter(now)) {
        _timeLeft = _conferenceDate.difference(now);
      } else {
        _timeLeft = Duration.zero;
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  _buildHeader(),
                  const SizedBox(height: AppSpacing.md),
                  _buildConferenceDetails(),
                  const SizedBox(height: AppSpacing.xl),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _buildWelcomeText(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildNextSessionCard(), // Changed to display Countdown instead
                  const SizedBox(height: AppSpacing.xl),
                  _buildGrid(context),
                  const SizedBox(height: AppSpacing.xl),
                  _buildKeynoteSpeakers(),
                  const SizedBox(height: AppSpacing.xl),
                  _buildSponsors(),
                  const SizedBox(height: 100), // padding for bottom nav
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: Image.asset(
        'assets/images/AIML_logo-300x106-preview.png',
        height: 60,
        errorBuilder: (context, error, stackTrace) {
          // Fallback if logo not found
          return ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [AppColors.neonCyan, AppColors.neonPink],
            ).createShader(bounds),
            child: const Text(
              'AIMLSystems 2026',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildConferenceDetails() {
    return Column(
      children: [
        Text(
          ConferenceData.title,
          style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          ConferenceData.dates,
          style: AppTextStyles.titleMedium.copyWith(color: AppColors.neonCyan),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildWelcomeText() {
    final user = Provider.of<AuthProvider>(context).user;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome,',
          style: AppTextStyles.headlineMedium.copyWith(color: AppColors.textPrimary),
        ),
        Text(
          user?.name ?? 'Guest',
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildNextSessionCard() {
    return NeonGlow(
      color: AppColors.neonPink.withValues(alpha: 0.3),
      blurRadius: 15,
      spreadRadius: 1,
      borderRadius: 24,
      child: GlassCard(
        borderColor: AppColors.glassBorder,
        borderRadius: 24,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Countdown to Oct 6',
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.neonPink),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${_timeLeft.inDays}d : ${_timeLeft.inHours.remainder(24)}h : ${_timeLeft.inMinutes.remainder(60)}m : ${_timeLeft.inSeconds.remainder(60)}s',
                    style: AppTextStyles.headlineMedium.copyWith(
                        color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              NeonGlow(
                color: AppColors.neonPink,
                blurRadius: 10,
                spreadRadius: 0,
                borderRadius: 30,
                animate: true,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.neonPink, width: 1.5),
                  ),
                  child: const Icon(Icons.timer_outlined, color: AppColors.neonPink, size: 28),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final List<Map<String, dynamic>> items = [
      {'icon': Icons.calendar_today_rounded, 'label': 'Agenda', 'color': AppColors.neonCyan, 'route': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgendaScreen()))},
      {'icon': Icons.person_rounded, 'label': 'Network', 'color': AppColors.neonCyan, 'route': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NetworkingScreen()))},
      {'icon': Icons.question_answer_rounded, 'label': 'Q&A', 'color': AppColors.neonPink, 'route': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QnaScreen()))},
      {'icon': Icons.groups_rounded, 'label': 'Committees', 'color': AppColors.neonCyan, 'route': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OCScreen()))},
      {'icon': Icons.notifications_active, 'label': 'Alerts', 'color': AppColors.neonPink, 'route': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementsScreen()))},
      {'icon': Icons.map_rounded, 'label': 'Journey', 'color': AppColors.neonCyan, 'route': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JourneyScreen()))},
      {'icon': Icons.feedback_rounded, 'label': 'Feedback', 'color': AppColors.neonPink, 'route': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackScreen()))},
    ];

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.85,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _GridButton(
          icon: item['icon'] as IconData,
          label: item['label'] as String,
          color: item['color'] as Color,
          onTap: item['route'] as VoidCallback?,
        );
      },
    );
  }

  String _getProxiedUrl(String url) {
    // If running on web, use a CORS proxy for development/testing
    // This allows images from aimlsystems.org to load on localhost:xxxx
    const bool isWeb = bool.fromEnvironment('dart.library.js_util');
    if (isWeb && url.startsWith('http')) {
      return 'https://api.allorigins.win/raw?url=${Uri.encodeComponent(url)}';
    }
    return url;
  }

  Widget _buildKeynoteSpeakers() {
    final speakers = [
      {
        'name': 'Dr. Rajeev Rastogi',
        'title': 'Amazon India', 
        'image': 'https://firebasestorage.googleapis.com/v0/b/aimlsystems-app/o/speakers%2Frajeev.jpg?alt=media'
      },
      {
        'name': 'Prof. Michele Magno',
        'title': 'ETH Zurich',
        'image': 'https://firebasestorage.googleapis.com/v0/b/aimlsystems-app/o/speakers%2Fmichele.jpg?alt=media'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Keynote Speakers', style: AppTextStyles.titleLarge),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KeynotesScreen())),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 120, // Reduced height for simple view
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: speakers.length,
            itemBuilder: (context, index) {
              final speaker = speakers[index];
              return Container(
                width: 220,
                margin: const EdgeInsets.only(right: AppSpacing.md),
                child: GlassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 70,
                            width: 70,
                            color: AppColors.surfaceLight,
                            child: Image.network(
                              speaker['image']!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: AppColors.textTertiary),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                speaker['name']!,
                                style: AppTextStyles.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                speaker['title']!,
                                style: AppTextStyles.labelMedium.copyWith(color: AppColors.neonCyan),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  Widget _buildSponsors() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sponsors', style: AppTextStyles.titleLarge),
        const SizedBox(height: AppSpacing.md),
        _buildSponsorCard('Silver Sponsor', 'Amazon', Icons.shopping_cart, AppColors.neonCyan),
        const SizedBox(height: AppSpacing.md),
        _buildSponsorCard('Bronze Sponsor', 'Ceeds Council', Icons.business, AppColors.neonPink),
      ],
    );
  }

  Widget _buildSponsorCard(String tier, String name, IconData icon, Color color) {
    return GlassCard(
      borderColor: color.withOpacity(0.3),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    tier,
                    style: AppTextStyles.labelMedium.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridButton extends StatelessWidget {
  const _GridButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeonGlow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 10,
            spreadRadius: 1,
            borderRadius: 20,
            animate: false,
            child: GlassCard(
              borderRadius: 20,
              borderColor: color.withValues(alpha: 0.3),
              child: Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                child: Icon(icon, color: color, size: 28),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
