import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/neon_glow.dart';

class BoardingPassScreen extends StatefulWidget {
  final String name;
  final String title;
  final String affiliation;
  final String? profileUrl;

  const BoardingPassScreen({
    super.key,
    required this.name,
    required this.title,
    required this.affiliation,
    this.profileUrl,
  });

  @override
  State<BoardingPassScreen> createState() => _BoardingPassScreenState();
}

class _BoardingPassScreenState extends State<BoardingPassScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();

  Future<void> _sharePass() async {
    final directory = await getApplicationDocumentsDirectory();
    final imagePath = await _screenshotController.captureAndSave(directory.path);
    if (imagePath != null) {
      await Share.shareXFiles([XFile(imagePath)], text: 'Check out my AIMLSystems 2026 Research Pass!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.neonCyan),
        title: const Text('Digital Research Pass', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: _sharePass,
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
          child: Column(
            children: [
              Screenshot(
                controller: _screenshotController,
                child: _buildBoardingPass(),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: _sharePass,
                icon: const Icon(Icons.download_rounded),
                label: const Text('Save & Share Pass'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonCyan,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 10,
                  shadowColor: AppColors.neonCyan.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBoardingPass() {
    return Container(
      width: 320,
      decoration: BoxDecoration(
        color: const Color(0xFF0B0D17),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.3)),
      ),
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.neonCyan.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'AIMLSYSTEMS 2026',
                          style: TextStyle(
                            color: AppColors.neonCyan,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.neonPink),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'VIP',
                            style: TextStyle(color: AppColors.neonPink, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'BOARDING PASS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                    const Text(
                      'RESEARCHER EDITION',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 10, letterSpacing: 2),
                    ),
                  ],
                ),
              ),

              // Info Section
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('PASSENGER NAME', widget.name.toUpperCase()),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: _buildInfoRow('AFFILIATION', widget.affiliation)),
                        Expanded(child: _buildInfoRow('REGION', 'MILAN, IT', alignRight: true)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow('DESIGNATION', widget.title),
                  ],
                ),
              ),

              // Ticket Separator
              _buildTicketSeparator(),

              // QR Section
              Container(
                padding: const EdgeInsets.all(30),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: QrImageView(
                        data: widget.profileUrl ?? 'https://www.aimlsystems.org/2026',
                        version: QrVersions.auto,
                        size: 150.0,
                        gapless: false,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'SCAN TO CONNECT',
                      style: TextStyle(color: AppColors.neonCyan, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '#AIMLSYSTEMS2026',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 12, fontWeight: FontWeight.w300),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 10),
            ],
          ),
          
          // Circuit pattern overlays
          Positioned(
            top: 100,
            right: -20,
            child: Opacity(
              opacity: 0.1,
              child: Icon(Icons.settings_input_component, size: 100, color: AppColors.neonCyan),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool alignRight = false}) {
    return Column(
      crossAxisAlignment: alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 10, letterSpacing: 1),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, height: 1.2),
          textAlign: alignRight ? TextAlign.right : TextAlign.left,
        ),
      ],
    );
  }

  Widget _buildTicketSeparator() {
    return Row(
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.only(topRight: Radius.circular(20), bottomRight: Radius.circular(20)),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Flex(
                  direction: Axis.horizontal,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    (constraints.constrainWidth() / 10).floor(),
                    (index) => const SizedBox(width: 5, height: 1, child: DecoratedBox(decoration: BoxDecoration(color: Colors.white24))),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(
          width: 20,
          height: 20,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20)),
            ),
          ),
        ),
      ],
    );
  }
}
