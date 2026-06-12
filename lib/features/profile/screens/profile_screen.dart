import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/glass_text_field.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/neon_glow.dart';
import 'boarding_pass_screen.dart';
import '../../admin/screens/admin_dashboard.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authorQueryController = TextEditingController();
  final _summaryController = TextEditingController();
  final _titleController = TextEditingController();
  final _affiliationController = TextEditingController();
  final _workingController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _scholarController = TextEditingController();

  List<Map<String, dynamic>> _educations = [];
  List<Map<String, dynamic>> _papers = [];
  List<Map<String, dynamic>> _patents = [];
  List<Map<String, dynamic>> _fetchedPapers = [];

  bool _isFetching = false;
  bool _isManualEntry = false;
  bool _isSaving = false;
  bool _isEditing = false; // Start in view mode if data exists

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserDetails();
    });
  }

  Future<void> _saveCurrentStateSilent() async {
    final authProvider = context.read<AuthProvider>();
    final currentUser = authProvider.user;
    if (currentUser == null) return;
    
    final updatedUser = currentUser.copyWith(
      title: _titleController.text,
      affiliation: _affiliationController.text,
      summary: _summaryController.text,
      workingOn: _workingController.text,
      linkedinUrl: _linkedinController.text,
      scholarUrl: _scholarController.text,
      educations: _educations,
      papers: _papers,
      patents: _patents,
    );
    await authProvider.updateUser(updatedUser);
  }

  void _loadUserDetails() {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (user != null) {
      _summaryController.text = user.summary ?? '';
      _titleController.text = user.title ?? '';
      _affiliationController.text = user.affiliation ?? '';
      _workingController.text = user.workingOn ?? '';
      _linkedinController.text = user.linkedinUrl ?? '';
      _scholarController.text = user.scholarUrl ?? '';
      _authorQueryController.text = user.name;
      
      setState(() {
        _educations = List.from(user.educations);
        _papers = List.from(user.papers);
        _patents = List.from(user.patents);

        if (_summaryController.text.isNotEmpty || _papers.isNotEmpty || _educations.isNotEmpty) {
          _isEditing = false;
        } else {
          _isEditing = true; // Stay in edit/manual mode if new
        }
      });
      
      // Auto-fetch if no papers yet
      if (_papers.isEmpty) {
        _fetchFromOpenAlex(silent: true);
      }
    }
  }

  @override
  void dispose() {
    _authorQueryController.dispose();
    _summaryController.dispose();
    _affiliationController.dispose();
    _workingController.dispose();
    super.dispose();
  }

  Future<void> _fetchFromOpenAlex({bool silent = false}) async {
    final query = _authorQueryController.text.trim();
    if (query.isEmpty) {
      if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter an author name to fetch.')),
        );
      }
      return;
    }

    setState(() => _isFetching = true);

    try {
      final authorUrl = Uri.parse('https://api.openalex.org/authors?search=$query');
      final authorRes = await http.get(authorUrl).timeout(const Duration(seconds: 10));
      
      if (authorRes.statusCode != 200) throw Exception('API Error');
      
      final authorData = jsonDecode(authorRes.body);
      if ((authorData['results'] as List).isEmpty) {
        if (mounted) {
          if (!silent) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No results found. Please add details manually.')),
            );
            setState(() {
               _isFetching = false;
               _isManualEntry = true;
            });
          } else {
            setState(() => _isFetching = false);
          }
        }
        return;
      }
      
      final authorId = authorData['results'][0]['id'];
      final worksUrl = Uri.parse('https://api.openalex.org/works?filter=author.id:$authorId&sort=cited_by_count:desc&per-page=10');
      final worksRes = await http.get(worksUrl).timeout(const Duration(seconds: 10));
      
      if (worksRes.statusCode != 200) throw Exception('API Error');

      final worksData = jsonDecode(worksRes.body);
      final results = worksData['results'] as List;

      final newPapers = results.map((work) {
        return {
          'title': work['title'] ?? 'Unknown Title',
          'journal': (work['primary_location']?['source']?['display_name']) ?? 'Conference / Journal',
          'year': (work['publication_year']?.toString()) ?? '',
          'citations': (work['cited_by_count']?.toString()) ?? '0',
        };
      }).toList();

      if (mounted) {
        setState(() {
          _fetchedPapers = newPapers;
          _isFetching = false;
        });
        if (!silent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Found ${newPapers.length} publications. Review and add them below!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isFetching = false);
        if (!silent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: No match found. Try manual entry.')),
          );
          setState(() => _isManualEntry = true);
        }
      }
    }
  }

  Future<void> _handleSave() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.user;
    if (currentUser == null) return;

    setState(() => _isSaving = true);
    
    final updatedUser = currentUser.copyWith(
      title: _titleController.text,
      affiliation: _affiliationController.text,
      summary: _summaryController.text,
      workingOn: _workingController.text,
      linkedinUrl: _linkedinController.text,
      scholarUrl: _scholarController.text,
      educations: _educations,
      papers: _papers,
      patents: _patents,
    );

    final success = await authProvider.updateUser(updatedUser);
    
    if (mounted) {
      setState(() {
        _isSaving = false;
        if (success) _isEditing = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Profile successfully updated!' : 'Failed to update profile. Please try again.'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _showAddDialog(String title, List<Widget> fields, VoidCallback onSave) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: AppColors.neonCyan.withValues(alpha: 0.3))),
          title: Text(title, style: AppTextStyles.titleLarge),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: fields)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.neonCyan),
              onPressed: () {
                onSave();
                Navigator.pop(context);
              },
              child: const Text('Add', style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  void _addEducation() {
    final schoolCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final majorCtrl = TextEditingController();
    final datesCtrl = TextEditingController();

    _showAddDialog(
      'Add Education',
      [
        GlassTextField(controller: schoolCtrl, label: 'Institution / School', hint: 'MIT...'),
        const SizedBox(height: 10),
        GlassTextField(controller: locationCtrl, label: 'Location', hint: 'Cambridge, MA'),
        const SizedBox(height: 10),
        GlassTextField(controller: majorCtrl, label: 'Major / Field', hint: 'Computer Science'),
        const SizedBox(height: 10),
        GlassTextField(controller: datesCtrl, label: 'Dates', hint: '2019 - 2023'),
      ],
      () {
        setState(() {
          _educations.add({
            'school': schoolCtrl.text,
            'location': locationCtrl.text,
            'major': majorCtrl.text,
            'dates': datesCtrl.text,
          });
        });
      },
    );
  }

  void _addPaper() {
    final titleCtrl = TextEditingController();
    final journalCtrl = TextEditingController();
    final yearCtrl = TextEditingController();
    final citeCtrl = TextEditingController();

    _showAddDialog(
      'Add Publication',
      [
        GlassTextField(controller: titleCtrl, label: 'Title'),
        const SizedBox(height: 10),
        GlassTextField(controller: journalCtrl, label: 'Journal / Conf'),
        const SizedBox(height: 10),
        GlassTextField(controller: yearCtrl, label: 'Year', keyboardType: TextInputType.number),
        const SizedBox(height: 10),
        GlassTextField(controller: citeCtrl, label: 'Citations', keyboardType: TextInputType.number),
      ],
      () {
        setState(() {
          _papers.add({
            'title': titleCtrl.text,
            'journal': journalCtrl.text,
            'year': yearCtrl.text,
            'citations': citeCtrl.text,
          });
        });
      },
    );
  }

  void _addPatent() {
    final titleCtrl = TextEditingController();
    final numCtrl = TextEditingController();
    final yearCtrl = TextEditingController();

    _showAddDialog(
      'Add Patent',
      [
        GlassTextField(controller: titleCtrl, label: 'Patent Title'),
        const SizedBox(height: 10),
        GlassTextField(controller: numCtrl, label: 'Patent Number'),
        const SizedBox(height: 10),
        GlassTextField(controller: yearCtrl, label: 'Year', keyboardType: TextInputType.number),
      ],
      () {
        setState(() {
          _patents.add({
            'title': titleCtrl.text,
            'number': numCtrl.text,
            'year': yearCtrl.text,
          });
        });
      },
    );
  }

  Widget _buildListSection(String title, List<Map<String, dynamic>> items, Widget Function(Map<String, dynamic>) builder, VoidCallback onAdd) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTextStyles.titleMedium.copyWith(color: AppColors.neonCyan)),
            if (_isEditing)
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: AppColors.neonCyan),
                onPressed: onAdd,
              )
          ],
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Text('No entries added.', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary))
        else
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Expanded(child: builder(item)),
                  if (_isEditing)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.neonPink),
                      onPressed: () => setState(() => items.remove(item)),
                    )
                ],
              ),
            );
          }),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.lg),
            _buildProfileHeader(),
            const SizedBox(height: AppSpacing.xl),
            
            // Boarding Pass Button
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: NeonGlow(
                color: AppColors.neonCyan.withValues(alpha: 0.2),
                child: GlassCard(
                  padding: EdgeInsets.zero,
                  borderColor: AppColors.neonCyan.withValues(alpha: 0.3),
                  child: ListTile(
                    leading: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.neonCyan, size: 30),
                    title: const Text('Digital Research Pass', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Share your professional profile as a ticket', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.neonCyan),
                    onTap: () {
                      final user = Provider.of<AuthProvider>(context, listen: false).user;
                      if (user != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BoardingPassScreen(
                              name: user.name,
                              title: user.title ?? 'Researcher',
                              affiliation: user.affiliation ?? 'Institute',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
            
            if (_isEditing) ...[
              _buildToggleSection(),
              const SizedBox(height: AppSpacing.lg),
              
              if (!_isManualEntry) ...[
                _buildAutoActionSection(),
              ] else ...[
                _buildBasicInfoSection(),
              ],
              const SizedBox(height: AppSpacing.lg),
            ],
            
            // Render the collected data pieces
            _buildSavedProfileView(),
            
            if (_isEditing && _isManualEntry)
              GradientButton(
                text: 'Save Details to Profile',
                onPressed: _isSaving ? null : _handleSave,
                isLoading: _isSaving, 
                icon: Icons.save_rounded,
              ),

            if (!_isEditing)
              Center(
                child: TextButton.icon(
                  onPressed: () => setState(() => _isEditing = true),
                  icon: const Icon(Icons.edit, color: AppColors.neonCyan),
                  label: Text('Edit Profile', style: TextStyle(color: AppColors.neonCyan)),
                ),
              ),
              
            if (authProvider.user?.role == 'admin')
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: GlassCard(
                  borderColor: Colors.amberAccent.withOpacity(0.5),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      const Text('ADMIN MANAGEMENT', style: TextStyle(color: Colors.amberAccent, fontFamily: 'Orbitron', fontSize: 12, letterSpacing: 1)),
                      const SizedBox(height: 15),
                      GradientButton(
                        text: 'Open Admin Console',
                        icon: Icons.admin_panel_settings_rounded,
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboard())),
                        isLoading: false,
                      ),
                    ],
                  ),
                ),
              ),
            
            // Logout Button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: TextButton.icon(
                  onPressed: () async {
                    await authProvider.signOut();
                  },
                  icon: const Icon(Icons.logout_rounded, color: AppColors.neonPink),
                  label: const Text(
                    'LOGOUT',
                    style: TextStyle(
                      color: AppColors.neonPink,
                      fontFamily: 'Orbitron',
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),
              
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialLink(IconData icon, String label, String url, Color color) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        borderColor: color.withValues(alpha: 0.3),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(color: color),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final user = Provider.of<AuthProvider>(context).user;
    return NeonGlow(
      color: AppColors.neonCyan.withValues(alpha: 0.1),
      blurRadius: 10,
      child: GlassCard(
        borderColor: AppColors.neonCyan,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.surfaceLight),
                child: const Icon(Icons.person, size: 40, color: AppColors.neonCyan),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name ?? 'Guest User', style: AppTextStyles.headlineSmall),
                    if (_titleController.text.isNotEmpty || (user?.title?.isNotEmpty ?? false)) ...[
                      const SizedBox(height: 2),
                      Text(
                        _titleController.text.isNotEmpty ? _titleController.text : (user?.title ?? ''),
                        style: AppTextStyles.labelLarge.copyWith(color: AppColors.neonCyan),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      _affiliationController.text.isNotEmpty ? _affiliationController.text : (user?.affiliation ?? 'Independent Researcher'),
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleSection() {
    return Container(
      decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(30)),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isManualEntry = false),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !_isManualEntry ? AppColors.neonCyan.withValues(alpha: 0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                  border: !_isManualEntry ? Border.all(color: AppColors.neonCyan, width: 1.5) : null,
                ),
                child: Center(
                  child: Text('Auto Connect', style: AppTextStyles.titleMedium.copyWith(color: !_isManualEntry ? AppColors.neonCyan : AppColors.textTertiary)),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isManualEntry = true),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _isManualEntry ? AppColors.neonPink.withValues(alpha: 0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                  border: _isManualEntry ? Border.all(color: AppColors.neonPink, width: 1.5) : null,
                ),
                child: Center(
                  child: Text('Manual Entry', style: AppTextStyles.titleMedium.copyWith(color: _isManualEntry ? AppColors.neonPink : AppColors.textTertiary)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoActionSection() {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Live Fetch via OpenAlex', style: AppTextStyles.titleLarge.copyWith(color: AppColors.neonCyan)),
          const SizedBox(height: 8),
          Text('Easily pull your public papers securely over the web.', style: AppTextStyles.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          GlassTextField(
            controller: _authorQueryController,
            label: 'Author Name',
            hint: 'E.g., Anya Sharma, John Doe...',
            prefixIcon: Icons.search_rounded,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_isFetching)
            const Center(child: CircularProgressIndicator(color: AppColors.neonCyan))
          else
            GradientButton(
              text: 'Search Publications',
              onPressed: _fetchFromOpenAlex,
              isLoading: false, 
              icon: Icons.sync_rounded,
            ),
            
          if (_fetchedPapers.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text('Discovered Publications', style: AppTextStyles.titleMedium.copyWith(color: AppColors.neonPink)),
            const SizedBox(height: 8),
            ..._fetchedPapers.map((paper) {
               return Padding(
                 padding: const EdgeInsets.only(bottom: 8.0),
                 child: GlassCard(
                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                   borderColor: AppColors.neonPink.withValues(alpha: 0.3),
                   child: Row(
                     children: [
                       Expanded(
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(paper['title'], style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                             Text('${paper['journal']} • ${paper['year']}', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                           ],
                         )
                       ),
                       IconButton(
                         icon: const Icon(Icons.download_rounded, color: AppColors.neonCyan),
                         tooltip: 'Add to Profile',
                         onPressed: () {
                           setState(() {
                             _papers.add(paper);
                             _fetchedPapers.remove(paper);
                           });
                           _saveCurrentStateSilent();
                           ScaffoldMessenger.of(context).showSnackBar(
                             SnackBar(content: Text('Added "${paper['title']}" to your profile.')),
                           );
                         },
                       )
                     ]
                   )
                 ),
               );
            }),
          ]
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      children: [
         GlassCard(
          borderColor: AppColors.neonPink.withValues(alpha: 0.3),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              GlassTextField(controller: _titleController, label: 'Professional Title', hint: 'Senior Researcher...'),
              const SizedBox(height: AppSpacing.md),
              GlassTextField(controller: _affiliationController, label: 'Affiliation'),
              const SizedBox(height: AppSpacing.md),
              GlassTextField(controller: _summaryController, label: 'Summary / Bio', maxLines: 3),
              const SizedBox(height: AppSpacing.md),
              GlassTextField(controller: _workingController, label: 'Currently Working On'),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(child: GlassTextField(controller: _linkedinController, label: 'LinkedIn URL', prefixIcon: Icons.link)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: GlassTextField(controller: _scholarController, label: 'Scholar URL', prefixIcon: Icons.school)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSavedProfileView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_summaryController.text.isNotEmpty) ...[
          Text('Bio / Summary', style: AppTextStyles.titleMedium.copyWith(color: AppColors.neonCyan)),
          const SizedBox(height: 8),
          Text(_summaryController.text, style: AppTextStyles.bodyLarge),
          const SizedBox(height: 24),
        ],

        if (_linkedinController.text.isNotEmpty || _scholarController.text.isNotEmpty) ...[
          Row(
            children: [
              if (_linkedinController.text.isNotEmpty)
                _buildSocialLink(Icons.link, 'LinkedIn', _linkedinController.text, AppColors.neonCyan),
              if (_linkedinController.text.isNotEmpty && _scholarController.text.isNotEmpty)
                const SizedBox(width: AppSpacing.md),
              if (_scholarController.text.isNotEmpty)
                _buildSocialLink(Icons.school, 'Scholar', _scholarController.text, AppColors.neonPink),
            ],
          ),
          const SizedBox(height: 24),
        ],

        if (_workingController.text.isNotEmpty) ...[
          Text('Currently Working On', style: AppTextStyles.titleMedium.copyWith(color: AppColors.neonCyan)),
          const SizedBox(height: 8),
          Text(_workingController.text, style: AppTextStyles.bodyLarge),
          const SizedBox(height: 24),
        ],

        _buildListSection('Education', _educations, (edu) {
          return GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(edu['school'], style: AppTextStyles.titleMedium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(edu['major'], style: AppTextStyles.bodyMedium),
                    Text(edu['dates'], style: AppTextStyles.labelMedium.copyWith(color: AppColors.neonPink)),
                  ],
                ),
                Text(edu['location'], style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          );
        }, _addEducation),

        _buildListSection('Papers & Publications', _papers, (paper) {
          return GlassCard(
            borderColor: AppColors.glassBorder,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(paper['title'], style: AppTextStyles.titleMedium),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: Text(paper['journal'], style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.neonOrange.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                      child: Text(paper['year'] ?? '', style: AppTextStyles.labelMedium.copyWith(color: AppColors.neonOrange)),
                    ),
                  ],
                ),
                if (paper['citations'] != null && paper['citations'].toString().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.format_quote_rounded, size: 16, color: AppColors.neonCyan),
                      const SizedBox(width: 4),
                      Text('${paper['citations']} Citations', style: AppTextStyles.bodySmall.copyWith(color: AppColors.neonCyan)),
                    ],
                  ),
                ]
              ],
            ),
          );
        }, _addPaper),

        _buildListSection('Patents', _patents, (patent) {
          return GlassCard(
            borderColor: AppColors.glassBorder,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(patent['title'], style: AppTextStyles.titleMedium),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: Text(patent['number'], style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.neonOrange.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                      child: Text(patent['year'] ?? '', style: AppTextStyles.labelMedium.copyWith(color: AppColors.neonOrange)),
                    ),
                  ],
                ),
              ],
            ),
          );
        }, _addPatent),
      ],
    );
  }
}
