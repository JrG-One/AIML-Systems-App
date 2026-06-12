import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:math' as math;
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/neon_glow.dart';
import 'package:share_plus/share_plus.dart';
import '../../profile/screens/boarding_pass_screen.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/networking_provider.dart';
import '../widgets/connections_inbox.dart';
import '../../../../models/user_model.dart';

class NetworkingScreen extends StatefulWidget {
  const NetworkingScreen({super.key});

  @override
  State<NetworkingScreen> createState() => _NetworkingScreenState();
}

class _NetworkingScreenState extends State<NetworkingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _radarController;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScan();
    });
  }

  Future<void> _startScan() async {
    if (!kIsWeb) {
      final statuses = await [
        Permission.location,
        Permission.bluetooth,
        Permission.bluetoothAdvertise,
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
        Permission.nearbyWifiDevices,
      ].request();

      bool allGranted = true;
      for (var status in statuses.values) {
        if (status.isDenied || status.isPermanentlyDenied) {
          if (status == PermissionStatus.permanentlyDenied) {
            allGranted = false;
          }
        }
      }

      if (!allGranted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hardware proximity permissions required in settings.')),
        );
      }
    }

    // The code that was here was moved inside the if(!kIsWeb) block

    if (mounted) {
      final currentUserId = context.read<AuthProvider>().user?.uid;
      if (currentUserId != null) {
        context.read<NetworkingProvider>().scanForUsers(currentUserId);
      }
    }
  }

  void _showInbox() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: MediaQuery.of(context).padding.top + 40,
        ),
        child: const ConnectionsInbox(),
      ),
    );
  }

  @override
  void dispose() {
    _radarController.dispose();
    // Use Future.microtask to avoid provider dispose errors during unmount
    Future.microtask(() {
      if (mounted) {
        context.read<NetworkingProvider>().stopScanning();
      }
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NetworkingProvider>();
    final isScanning = provider.isScanning;
    final foundUsers = provider.discoveredUsers;

    return Scaffold(
      backgroundColor: Colors.transparent, // Handled by HomeScreen stack
      floatingActionButton: FloatingActionButton(
        onPressed: _showInbox,
        backgroundColor: AppColors.neonCyan,
        tooltip: 'My Connections',
        child: const Icon(Icons.inbox, color: Colors.black),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Networking', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                      Text('Discover researchers around you', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                  IconButton(
                    icon: Icon(isScanning ? Icons.stop_circle : Icons.refresh, color: AppColors.neonCyan),
                    onPressed: isScanning ? () {} : _startScan,
                  ),
                ],
              ),
            ),
            
            if (provider.error != null)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(provider.error!, style: const TextStyle(color: AppColors.neonPink)),
              ),
              
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (isScanning) _buildRadarAnimation(),
                  
                  if (!isScanning)
                    foundUsers.isEmpty 
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        itemCount: foundUsers.length + 1,
                        itemBuilder: (context, index) {
                          if (index == foundUsers.length) return _buildShareCTA();
                          final user = foundUsers[index];
                          return _buildUserCard(user, context);
                        },
                      ),
                  
                  if (isScanning)
                    const Positioned(
                      bottom: 100,
                      child: Text(
                        'Scanning for active researchers...',
                        style: TextStyle(color: AppColors.neonCyan, letterSpacing: 1.5),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadarAnimation() {
    return AnimatedBuilder(
      animation: _radarController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Revolving sweep
            Transform.rotate(
              angle: _radarController.value * 2 * math.pi,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    center: Alignment.center,
                    colors: [
                      AppColors.neonCyan.withValues(alpha: 0.0),
                      AppColors.neonCyan.withValues(alpha: 0.5),
                    ],
                    stops: const [0.75, 1.0],
                  ),
                ),
              ),
            ),
            // Static Rings
            for (int i = 1; i <= 3; i++)
              Container(
                width: i * 100.0,
                height: i * 100.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.1 * (4 - i))),
                ),
              ),
            // Central Point
            const NeonGlow(
              color: AppColors.neonCyan,
              child: Icon(Icons.my_location, color: AppColors.neonCyan, size: 30),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.radar, size: 80, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 20),
          const Text('No researchers found right now', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text(
            'Connect with your co-researchers by sharing the app!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 30),
          _buildShareCTA(),
        ],
      ),
    );
  }

  Widget _buildShareCTA() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: NeonGlow(
        color: AppColors.neonPink.withValues(alpha: 0.2),
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          borderColor: AppColors.neonPink.withValues(alpha: 0.3),
          child: Column(
            children: [
              const Text('Share AIMLSystems 2026', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: () {
                  Share.share(
                    'Hey! I\'m at the AIMLSystems 2026 conference. Join me and connect with other researchers by downloading the app: https://www.aimlsystems.org/2026',
                    subject: 'Join me at AIMLSystems 2026!',
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('Invite Colleagues'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonPink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(UserModel user, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: NeonGlow(
        color: AppColors.neonCyan.withValues(alpha: 0.05),
        child: GlassCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.neonCyan, width: 2),
                  color: AppColors.surfaceLight,
                ),
                child: user.photoUrl != null
                  ? ClipOval(child: Image.network(user.photoUrl!, fit: BoxFit.cover))
                  : const Icon(Icons.person, color: AppColors.textTertiary, size: 30),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    if (user.title != null)
                      Text(user.title!, style: const TextStyle(color: AppColors.neonCyan, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                children: [
                  const Text('Online', style: TextStyle(color: AppColors.textTertiary, fontSize: 10)),
                  const SizedBox(height: 5),
                  IconButton(
                    icon: const Icon(Icons.qr_code_2_rounded, color: AppColors.neonCyan),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BoardingPassScreen(
                            name: user.name,
                            title: user.title ?? user.role,
                            affiliation: user.affiliation ?? 'Researcher',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 5),
                  IconButton(
                    icon: const Icon(Icons.send_rounded, color: AppColors.neonPink),
                    onPressed: () async {
                      final currentUserId = context.read<AuthProvider>().user?.uid;
                      if (currentUserId != null) {
                        try {
                          await context.read<NetworkingProvider>().sendConnectionRequest(currentUserId, user.uid);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Connection request sent to ${user.name}!')),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Could not send request. Already pending?')),
                            );
                          }
                        }
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
