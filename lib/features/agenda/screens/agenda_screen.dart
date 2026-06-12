import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/agenda_provider.dart';
import '../widgets/session_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AgendaProvider>().fetchSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Agenda', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer2<AgendaProvider, AuthProvider>(
        builder: (context, agenda, auth, child) {
          if (agenda.isLoading && agenda.sessions.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.neonCyan),
            );
          }

          if (agenda.errorMessage != null && agenda.sessions.isEmpty) {
            return Center(
              child: Text(
                agenda.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (agenda.sessions.isEmpty) {
            return const Center(
              child: Text(
                'No sessions available yet.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Very simple view for V1 - could group by day later
          final user = auth.user;

          return Column(
            children: [
              // Offline indicator banner (simple implementation)
              if (agenda.errorMessage != null)
                Container(
                  width: double.infinity,
                  color: Colors.orange,
                  padding: const EdgeInsets.all(8),
                  child: const Text(
                    'Offline Mode: Data may be stale',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: agenda.fetchSessions,
                  color: AppColors.neonCyan,
                  child: ListView.builder(
                    itemCount: agenda.sessions.length,
                    itemBuilder: (context, index) {
                      final session = agenda.sessions[index];
                      final isFavorite = user?.favoriteSessions.contains(session.id) ?? false;

                      return SessionCard(
                        session: session,
                        isFavorite: isFavorite,
                        onFavoriteToggle: () {
                          agenda.toggleFavorite(auth, session.id);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
