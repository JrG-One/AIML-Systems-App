import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/networking_provider.dart';
import '../services/networking_service.dart';
import '../../../../models/user_model.dart';

class ConnectionsInbox extends StatelessWidget {
  const ConnectionsInbox({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final networkingProvider = context.read<NetworkingProvider>();
    final currentUserId = authProvider.user?.uid;

    if (currentUserId == null) {
      return const Center(child: Text('Please log in to view connections.'));
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textTertiary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Incoming Connection Requests', 
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ConnectionRequest>>(
              stream: networkingProvider.watchIncomingRequests(currentUserId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.neonCyan));
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                }

                final requests = snapshot.data ?? [];
                if (requests.isEmpty) {
                  return const Center(
                    child: Text('No pending requests', style: TextStyle(color: AppColors.textSecondary)),
                  );
                }

                return ListView.builder(
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final req = requests[index];
                    return FutureBuilder<UserModel?>(
                      future: networkingProvider.getUserDetails(req.requesterId),
                      builder: (context, userSnap) {
                        final requester = userSnap.data;
                        if (requester == null) return const SizedBox.shrink();

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: GlassCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  backgroundColor: AppColors.surfaceLight,
                                  child: Icon(Icons.person, color: AppColors.textTertiary),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(requester.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                      if (requester.title != null)
                                        Text(requester.title!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.check_circle, color: AppColors.neonCyan),
                                  onPressed: () {
                                    networkingProvider.acceptRequest(req.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Accepted connection from ${requester.name}')),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.cancel, color: AppColors.neonPink),
                                  onPressed: () {
                                    networkingProvider.declineRequest(req.id);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
