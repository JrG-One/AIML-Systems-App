import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/question_model.dart';
import '../providers/qna_provider.dart';

class QuestionTile extends StatelessWidget {
  final Question question;
  final bool isAdmin;

  const QuestionTile({
    super.key,
    required this.question,
    this.isAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    final userId = Provider.of<AuthProvider>(context).user?.uid;
    final isUpvoted = userId != null && question.upvotes.contains(userId);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Avatar + User Info
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                  child: const Icon(Icons.person, color: AppColors.textTertiary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.userName,
                        style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Row(
                        children: [
                          Text(
                            question.type == 'general' ? 'General' : 'Session',
                            style: AppTextStyles.labelMedium.copyWith(color: AppColors.textTertiary, fontSize: 10),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.circle, size: 3, color: AppColors.textTertiary),
                          const SizedBox(width: 4),
                          Text(
                            _getTimeAgo(question.timestamp),
                            style: AppTextStyles.labelMedium.copyWith(color: AppColors.textTertiary, fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isAdmin)
                  IconButton(
                    onPressed: () => context.read<QnaProvider>().deleteQuestion(question.id),
                    icon: const Icon(Icons.more_horiz, color: AppColors.textTertiary),
                  ),
              ],
            ),
          ),

          // Question Text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              question.text,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, height: 1.4),
            ),
          ),
          
          if (question.targetName != 'General Chat')
             Padding(
               padding: const EdgeInsets.only(left: AppSpacing.md, top: 4),
               child: Text(
                 'to ${question.targetName}',
                 style: AppTextStyles.labelMedium.copyWith(color: AppColors.neonCyan, fontWeight: FontWeight.bold, fontSize: 10),
               ),
             ),

          const SizedBox(height: AppSpacing.md),

          // Stats Bar
          if (question.upvoteCount > 0 || question.isAnswered)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
              child: Row(
                children: [
                  if (question.upvoteCount > 0) ...[
                    const Icon(Icons.thumb_up_alt, size: 12, color: AppColors.neonCyan),
                    const SizedBox(width: 4),
                    Text(
                      '${question.upvoteCount}',
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.textTertiary, fontSize: 10),
                    ),
                  ],
                  const Spacer(),
                  if (question.isAnswered)
                    Text(
                      '1 reply',
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.textTertiary, fontSize: 10),
                    ),
                ],
              ),
            ),

          const Divider(height: 1, color: AppColors.glassBorder),

          // Action Bar
          Row(
            children: [
              _buildInteractionButton(
                icon: isUpvoted ? Icons.thumb_up_alt_rounded : Icons.thumb_up_off_alt_rounded,
                label: 'Upvote',
                color: isUpvoted ? AppColors.neonCyan : AppColors.textSecondary,
                onTap: userId == null ? null : () => context.read<QnaProvider>().toggleUpvote(question.id, userId),
              ),
              if (userId == question.userId && !question.isApproved)
                _buildInteractionButton(
                  icon: Icons.edit_note_rounded,
                  label: 'Edit',
                  color: AppColors.neonCyan,
                  onTap: () => _showEditDialog(context),
                )
              else
                _buildInteractionButton(
                  icon: Icons.comment_outlined,
                  label: 'Reply',
                  color: AppColors.textSecondary,
                  onTap: () => _showReplyDialog(context, userId),
                ),
              if (isAdmin && !question.isApproved)
                _buildInteractionButton(
                  icon: Icons.check_circle_outline,
                  label: 'Approve',
                  color: Colors.greenAccent,
                  onTap: () => context.read<QnaProvider>().approveQuestion(question.id),
                ),
            ],
          ),

          // Approval Status Badge for Author
          if (userId == question.userId && !question.isApproved)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
              width: double.infinity,
              color: Colors.orange.withValues(alpha: 0.1),
              child: Row(
                children: [
                   const Icon(Icons.hourglass_empty_rounded, size: 14, color: Colors.orangeAccent),
                   const SizedBox(width: 8),
                   Text(
                     'VISIBLE TO YOU ONLY - PENDING ADMIN APPROVAL',
                     style: AppTextStyles.caption.copyWith(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 9),
                   ),
                ],
              ),
            ),

          // Comments Section
          if (question.comments.isNotEmpty)
            Container(
              width: double.infinity,
              color: Colors.white.withValues(alpha: 0.02),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: question.comments.length,
                itemBuilder: (context, index) {
                  final comment = question.comments[index];
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.white.withValues(alpha: 0.05),
                          child: const Icon(Icons.person, size: 14, color: AppColors.textTertiary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    comment.userName,
                                    style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _getTimeAgo(comment.timestamp),
                                    style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary, fontSize: 10),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                comment.text,
                                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInteractionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(label, style: AppTextStyles.labelMedium.copyWith(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return 'just now';
  }

  void _showEditDialog(BuildContext context) {
    final controller = TextEditingController(text: question.text);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Edit Question', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Modify your question...',
            hintStyle: TextStyle(color: AppColors.textTertiary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<QnaProvider>().updateQuestion(question.id, controller.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Question updated!'), backgroundColor: AppColors.neonCyan),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showReplyDialog(BuildContext context, String? userId) {
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to reply')),
      );
      return;
    }
    
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Reply', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Type your reply...',
            hintStyle: TextStyle(color: AppColors.textTertiary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final auth = context.read<AuthProvider>();
                final userName = auth.user?.name ?? 'Anonymous';
                
                final comment = Comment(
                  userId: userId,
                  userName: userName,
                  text: controller.text,
                  timestamp: DateTime.now(),
                );
                
                context.read<QnaProvider>().addComment(question.id, comment);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reply posted!'), backgroundColor: AppColors.neonCyan),
                );
              }
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }
}
