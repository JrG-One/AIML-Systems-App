import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../qna/models/question_model.dart';
import '../../qna/providers/qna_provider.dart';
import '../../qna/widgets/question_tile.dart';

class AdminWebDashboard extends StatefulWidget {
  const AdminWebDashboard({super.key});

  @override
  State<AdminWebDashboard> createState() => _AdminWebDashboardState();
}

class _AdminWebDashboardState extends State<AdminWebDashboard> {
  String _selectedSection = 'qna'; // 'qna', 'sessions', 'users'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0B),
      body: Row(
        children: [
          // Sidebar
          _buildSidebar(),
          
          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppSpacing.xl),
                  _buildStatsRow(),
                  const SizedBox(height: AppSpacing.xl),
                  if (_selectedSection == 'qna') _buildModerationQueue(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(right: BorderSide(color: AppColors.glassBorder)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 40),
          // Logo
          Image.asset('assets/images/AIML_logo-300x106-preview.png', height: 40),
          const SizedBox(height: 4),
          const Text('ADMIN CONSOLE', 
            style: TextStyle(fontFamily: 'Orbitron', fontSize: 10, letterSpacing: 2, color: AppColors.neonCyan)),
          const SizedBox(height: 40),
          
          _SidebarItem(
            icon: Icons.question_answer_rounded,
            label: 'Q&A Moderation',
            isSelected: _selectedSection == 'qna',
            onTap: () => setState(() => _selectedSection = 'qna'),
          ),
          _SidebarItem(
            icon: Icons.calendar_today_rounded,
            label: 'Sessions',
            isSelected: _selectedSection == 'sessions',
            onTap: () => setState(() => _selectedSection = 'sessions'),
          ),
          _SidebarItem(
            icon: Icons.people_rounded,
            label: 'Delegates',
            isSelected: _selectedSection == 'users',
            onTap: () => setState(() => _selectedSection = 'users'),
          ),
          
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
            onTap: () => context.read<AuthProvider>().signOut(),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final user = context.read<AuthProvider>().user;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard / ${_selectedSection.toUpperCase()}', 
              style: AppTextStyles.labelMedium.copyWith(color: AppColors.textTertiary)),
            const SizedBox(height: 4),
            Text(_selectedSection == 'qna' ? 'Question Moderation' : 'Manage Conference', 
              style: AppTextStyles.headlineMedium.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        Row(
          children: [
            const Icon(Icons.notifications_outlined, color: AppColors.textSecondary),
            const SizedBox(width: 20),
            CircleAvatar(
              backgroundColor: AppColors.neonCyan.withValues(alpha: 0.1),
              child: const Icon(Icons.person_outline, color: AppColors.neonCyan),
            ),
            const SizedBox(width: 12),
            Text(user?.name ?? 'Admin', style: AppTextStyles.titleMedium),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return StreamBuilder<List<Question>>(
      stream: context.read<QnaProvider>().streamQuestions(isAdmin: true),
      builder: (context, snapshot) {
        final totalQuestions = snapshot.data?.length ?? 0;
        final pending = snapshot.data?.where((q) => !q.isApproved).length ?? 0;
        final answered = snapshot.data?.where((q) => q.isAnswered).length ?? 0;

        return Row(
          children: [
            Expanded(child: _buildStatCard('Total Questions', '$totalQuestions', Icons.question_mark_rounded, AppColors.neonCyan)),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: _buildStatCard('Pending Approval', '$pending', Icons.pending_actions_rounded, Colors.orangeAccent)),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: _buildStatCard('Answered', '$answered', Icons.fact_check_rounded, Colors.greenAccent)),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textTertiary)),
              Text(value, style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModerationQueue() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('QUESTION FEED', 
              style: TextStyle(fontFamily: 'Orbitron', fontSize: 18, color: Colors.white, letterSpacing: 1)),
            TextButton.icon(
              onPressed: () {}, 
              icon: const Icon(Icons.filter_list_rounded),
              label: const Text('Filter Feed'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        StreamBuilder<List<Question>>(
          stream: context.read<QnaProvider>().streamQuestions(isAdmin: true),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                      const SizedBox(height: 16),
                      Text('Database Error', style: AppTextStyles.headlineSmall),
                      const SizedBox(height: 8),
                      SelectableText(
                        snapshot.error.toString(),
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final questions = snapshot.data!;
            if (questions.isEmpty) {
              return Center(
// ...
                child: Padding(
                  padding: const EdgeInsets.all(80),
                  child: Text('No questions found', 
                    style: TextStyle(color: AppColors.textTertiary, fontSize: 18)),
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: questions.length,
              itemBuilder: (context, index) => QuestionTile(question: questions[index], isAdmin: true),
            );
          },
        ),
      ],
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: isSelected ? AppColors.neonCyan : AppColors.textSecondary),
      title: Text(label, 
        style: TextStyle(
          color: isSelected ? Colors.white : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        )),
      selected: isSelected,
      selectedTileColor: AppColors.neonCyan.withValues(alpha: 0.05),
    );
  }
}
