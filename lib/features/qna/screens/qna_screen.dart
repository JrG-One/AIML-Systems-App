import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/data/conference_data.dart';
import '../models/question_model.dart';
import '../providers/qna_provider.dart';
import '../widgets/question_tile.dart';

class QnaScreen extends StatefulWidget {
  const QnaScreen({super.key});

  @override
  State<QnaScreen> createState() => _QnaScreenState();
}

class _QnaScreenState extends State<QnaScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _questionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _questionController.dispose();
    super.dispose();
  }

  void _showAskQuestionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AskQuestionSheet(
        onSubmit: (type, targetName, text) async {
          final auth = context.read<AuthProvider>();
          final user = auth.user;
          if (user != null) {
            try {
              await context.read<QnaProvider>().submitQuestion(
                type: type,
                targetName: targetName,
                userId: user.uid,
                userName: user.name ?? 'Anonymous',
                text: text,
              );
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Question submitted and pending approval!'),
                  backgroundColor: Colors.green,
                ),
              );
            } catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.read<AuthProvider>().user?.role == 'admin';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Q&A INTERFACE', 
          style: TextStyle(fontFamily: 'Orbitron', letterSpacing: 2, fontSize: 18)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.neonCyan,
          labelColor: AppColors.neonCyan,
          unselectedLabelColor: AppColors.textTertiary,
          tabs: const [
            Tab(text: 'GENERAL'),
            Tab(text: 'SESSIONS'),
          ],
        ),
      ),
      body: Column(
        children: [
          // "Start a question" bar (LinkedIn Style)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            color: AppColors.surface,
            child: InkWell(
              onTap: _showAskQuestionSheet,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.glassBorder),
                  borderRadius: BorderRadius.circular(24),
                  color: Colors.white.withValues(alpha: 0.05),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.neonCyan.withValues(alpha: 0.1),
                      child: const Icon(Icons.person_outline, size: 16, color: AppColors.neonCyan),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Ask a question...',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.glassBorder),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _QuestionList(type: 'general', isAdmin: isAdmin),
                _QuestionList(type: 'session', isAdmin: isAdmin),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionList extends StatelessWidget {
  final String type;
  final bool isAdmin;

  const _QuestionList({required this.type, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.watch<AuthProvider>().user?.uid;
    
    return StreamBuilder<List<Question>>(
      stream: context.read<QnaProvider>().streamQuestions(
        type: type, 
        isAdmin: isAdmin,
        currentUserId: currentUserId,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.neonCyan));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
        }
        
        final questions = snapshot.data ?? [];
        if (questions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.question_answer_outlined, size: 64, color: AppColors.textTertiary.withValues(alpha: 0.5)),
                const SizedBox(height: 16),
                Text(
                  'No questions yet.\nBe the first to ask!',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: questions.length,
          itemBuilder: (context, index) => QuestionTile(
            question: questions[index],
            isAdmin: isAdmin,
          ),
        );
      },
    );
  }
}

class _AskQuestionSheet extends StatefulWidget {
  final Function(String type, String targetName, String text) onSubmit;

  const _AskQuestionSheet({required this.onSubmit});

  @override
  State<_AskQuestionSheet> createState() => _AskQuestionSheetState();
}

class _AskQuestionSheetState extends State<_AskQuestionSheet> {
  final TextEditingController _controller = TextEditingController();
  String _type = 'general';
  String _selectedTarget = '';

  final List<String> _speakers = ConferenceData.keynotes.map((s) => s['name']!).toList();

  @override
  void initState() {
    super.initState();
    if (_speakers.isNotEmpty) {
      _selectedTarget = _speakers.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppColors.glassBorder),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ASK A QUESTION', 
            style: TextStyle(fontFamily: 'Orbitron', fontSize: 16, color: Colors.white, letterSpacing: 1)),
          const SizedBox(height: 20),
          
          // Type Selection
          Row(
            children: [
              _buildTypeChip('SESSIONS', 'session'),
              const SizedBox(width: 12),
              _buildTypeChip('GENERAL', 'general'),
            ],
          ),
          const SizedBox(height: 20),

          // Target Selection (only for session)
          if (_type == 'session') ...[
            const Text('TARGET SPEAKER/SESSION', 
              style: TextStyle(color: AppColors.textTertiary, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedTarget.isEmpty ? null : _selectedTarget,
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(color: Colors.white),
                  isExpanded: true,
                  hint: const Text('Select Speaker', style: TextStyle(color: AppColors.textTertiary)),
                  items: _speakers.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (val) => setState(() => _selectedTarget = val ?? ''),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          TextField(
            controller: _controller,
            maxLines: 4,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Type your question here...',
              hintStyle: const TextStyle(color: AppColors.textTertiary),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12), 
                borderSide: const BorderSide(color: AppColors.neonCyan),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                if (_controller.text.isNotEmpty) {
                  widget.onSubmit(
                    _type, 
                    _type == 'general' ? 'General Chat' : _selectedTarget, 
                    _controller.text
                  );
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonCyan,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('SUBMIT QUESTION', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label, String value) {
    final isSelected = _type == value;
    return GestureDetector(
      onTap: () => setState(() => _type = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.neonCyan.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.neonCyan : Colors.white24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.neonCyan : Colors.white60,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
