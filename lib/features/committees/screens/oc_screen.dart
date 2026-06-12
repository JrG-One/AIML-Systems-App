import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/neon_glow.dart';

class OCScreen extends StatelessWidget {
  const OCScreen({super.key});

  static const String _storageBase = 'https://firebasestorage.googleapis.com/v0/b/aimlsystems-app/o/committee%2F';
  static const String _storageSuffix = '?alt=media';

  static const List<Map<String, dynamic>> _committeeData = [
    {
      'category': 'General Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Giacomo Boracchi', 'role': 'Politecnico di Milano, IT', 'image': '${_storageBase}giacomo.jpg$_storageSuffix', 'url': 'https://boracchi.faculty.polimi.it/'},
        {'name': 'Rekha Singhal', 'role': 'TCS Paceport, USA', 'image': '${_storageBase}rekha.jpg$_storageSuffix', 'url': 'https://www.tcs.com/insights/authors/rekha-singhal'},
        {'name': 'Debdoot Mukherjee', 'role': 'Meesho, India', 'image': '${_storageBase}debdoot.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/debdootmukherjee/?originalSubdomain=in'},
      ],
    },
    {
      'category': 'Technical Program Committee Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Filippo Maria Bianchi', 'role': 'UiT, Norway', 'image': '${_storageBase}bianchi.jpg$_storageSuffix', 'url': 'https://en.uit.no/ansatte/filippo.m.bianchi'},
        {'name': 'Fazel Keshtkar', 'role': 'St John’s University, USA', 'image': '${_storageBase}fazel.jpg$_storageSuffix', 'url': 'https://www.stjohns.edu/academics/faculty/fazel-keshtkar'},
        {'name': 'Kalika Bali', 'role': 'Microsoft, India', 'image': '${_storageBase}kalika.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/kalika-bali-b72bab9/?originalSubdomain=in'},
      ],
    },
    {
      'category': 'Panel Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Kishore Narang', 'role': 'Narnix Technolabs, India', 'image': '${_storageBase}kishore.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/kishornarnix/'},
        {'name': 'Ashwin Rao', 'role': 'University of Helsinki, Finland', 'image': '${_storageBase}ashwin.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/ashwinsrao/'},
      ],
    },
    {
      'category': 'Industry Track Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Marco Tarabini', 'role': 'Politecnico di Milano', 'image': '${_storageBase}marco.jpg$_storageSuffix', 'url': 'https://www.mecc.polimi.it/en/staff/marco.tarabini'},
      ],
    },
    {
      'category': 'Workshop Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Luca Magri', 'role': 'Politecnico di Milano, IT', 'image': '${_storageBase}luca.jpg$_storageSuffix', 'url': 'https://www.deib.polimi.it/eng/people/details/1569314'},
        {'name': 'Subba Reddy Oota', 'role': 'TU Berlin, DE', 'image': '${_storageBase}subbareddy.jpg$_storageSuffix', 'url': 'https://sites.google.com/view/subbareddyoota300/home'},
        {'name': 'Andrea Ceni', 'role': 'Università Pisa, IT', 'image': '${_storageBase}andrea.jpg$_storageSuffix', 'url': '#'},
      ],
    },
    {
      'category': 'Finance and Registration Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Francesco Trovò', 'role': 'Politecnico di Milano, IT', 'image': '${_storageBase}francesco.jpg$_storageSuffix', 'url': 'https://trovo.faculty.polimi.it/'},
        {'name': 'Chandrika Sridhar', 'role': 'IISc Bangalore, India', 'image': '${_storageBase}chandrika.jpg$_storageSuffix', 'url': '#'},
        {'name': 'Raj Sharma', 'role': 'Walmart Global Tech, India', 'image': '${_storageBase}raj.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/raj-sharma-b38a886/dan'},
      ],
    },
    {
      'category': 'Web Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Ojaswa Varshney', 'role': 'IIIT Surat, India', 'image': '${_storageBase}ojaswa.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/ojaswavarshney/'},
        {'name': 'Joan Paul Breux', 'role': 'Louisiana State Univ., USA', 'image': '${_storageBase}joanpaul.jpg$_storageSuffix', 'url': '#'},
        {'name': 'Shivani Singh', 'role': 'IT Bangalore, India', 'image': '${_storageBase}shivani.jpg$_storageSuffix', 'url': '#'},
      ],
    },
    {
      'category': 'Publicity Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Massimo Pavan', 'role': 'DTU, Denmark', 'image': '${_storageBase}massimo.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/pavmassimo/'},
        {'name': 'Pradeep Singh', 'role': 'IIIT Surat, India', 'image': '${_storageBase}pradeep.jpg$_storageSuffix', 'url': '#'},
        {'name': 'Magesh Rajasekaran', 'role': 'Louisiana State Univ., USA', 'image': '${_storageBase}magesh.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/rmagesh148/'},
        {'name': 'Dulanga Weerakoon', 'role': 'SMART Research Centre, MIT', 'image': '${_storageBase}dulanga.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/dulangaweerakoon/'},
        {'name': 'Carlos Becker Westphall', 'role': 'Univ. Santa Catarina, BR', 'image': '${_storageBase}carlos.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/carlos-becker-westphall-8a62a1/'},
      ],
    },
    {
      'category': 'Social Media Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Alessandro Falcetta', 'role': 'Politecnico di Milano, IT', 'image': '${_storageBase}alessandro.jpg$_storageSuffix', 'url': 'https://www.deib.polimi.it/eng/people/details/1065336'},
        {'name': 'Shantanu Pal', 'role': 'Deakin Univ, Australia', 'image': '${_storageBase}shantanu.jpg$_storageSuffix', 'url': 'https://www.deakin.edu.au/about-deakin/people/shantanu-pal'},
      ],
    },
    {
      'category': 'IT Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Kaushik Chowhan', 'role': 'IIT Gandhinagar, India', 'image': '${_storageBase}kaushik.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/kaushik-chowhan-b59aa0264'},
      ],
    },
    {
      'category': 'Sponsorship Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Rajeev Shorey', 'role': 'IIIT Surat, India', 'image': '${_storageBase}rajeevshorey.jpg$_storageSuffix', 'url': 'https://rajeevshorey.com/'},
        {'name': 'Giridhar Mandyam', 'role': 'AMD, USA', 'image': '${_storageBase}giridhar.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/giridharmandyam/'},
      ],
    },
    {
      'category': 'Local Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Michele Craighero', 'role': 'Polimi, IT', 'image': '${_storageBase}michelecraighero.jpg$_storageSuffix', 'url': '#'},
        {'name': 'Carlotta Massotti', 'role': 'Polimi, IT', 'image': '${_storageBase}carlotta.jpg$_storageSuffix', 'url': '#'},
      ],
    },
    {
      'category': 'Demos & Exhibits Co-Chairs',
      'color': AppColors.neonCyan,
      'members': [
        {'name': 'Flavia Marrone', 'role': 'Polimi, IT', 'image': '${_storageBase}flavia.jpg$_storageSuffix', 'url': '#'},
        {'name': 'Subba Reddy Oota', 'role': 'Abu Dhabi Investment Auth.', 'image': '${_storageBase}subbareddy.jpg$_storageSuffix', 'url': '#'},
      ],
    },
    {
      'category': 'Steering Committee Co-Chairs',
      'color': AppColors.neonPink,
      'members': [
        {'name': 'Uday Desai', 'role': 'IIT Hyderabad, India', 'image': '${_storageBase}uday.jpg$_storageSuffix', 'url': 'http://www.iith.ac.in/~ubdesai/'},
        {'name': 'G Venkatesh', 'role': 'IIT Madras, India', 'image': '${_storageBase}gvenkatesh.jpg$_storageSuffix', 'url': 'https://in.linkedin.com/pub/venkatesh-g/0/a58/a02'},
        {'name': 'Anurag Kumar', 'role': 'IISc Bangalore, India', 'image': '${_storageBase}anurag.jpg$_storageSuffix', 'url': 'https://ece.iisc.ac.in/anurag/'},
        {'name': 'Giridhar Mandyam', 'role': 'AMD, USA', 'image': '${_storageBase}giridhar.jpg$_storageSuffix', 'url': 'https://www.linkedin.com/in/giridharmandyam/'},
        {'name': 'Huzur Saran', 'role': 'IIT Delhi, India', 'image': '${_storageBase}huzursaran.jpg$_storageSuffix', 'url': 'https://www.cse.iitd.ac.in/~saran/'},
        {'name': 'Rajeev Shorey', 'role': 'IIIT Surat, India', 'image': '${_storageBase}rajeevshorey.jpg$_storageSuffix', 'url': 'https://rajeevshorey.com/'},
        {'name': 'Supratik Mukhopadhyay', 'role': 'Louisiana Univ., USA', 'image': '${_storageBase}supratik.jpg$_storageSuffix', 'url': 'https://www.lsu.edu/cce/about/cce-directories/faculty-profiles/mukhopadhyay_supratik.php'},
      ],
    },
  ];

  String _getProxiedUrl(String url) {
    const bool isWeb = bool.fromEnvironment('dart.library.js_util');
    if (isWeb && url.startsWith('http')) {
      return 'https://api.allorigins.win/raw?url=${Uri.encodeComponent(url)}';
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.neonCyan),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.neonCyan, AppColors.neonPink],
          ).createShader(bounds),
          child: const Text('Organizing Committee', style: AppTextStyles.headlineSmall),
        ),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
          itemCount: _committeeData.length,
          itemBuilder: (context, index) {
            final category = _committeeData[index];
            final members = category['members'] as List<Map<String, String>>;
            final sectionColor = category['color'] as Color;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm, top: AppSpacing.md),
                  child: Text(
                    category['category'] as String,
                    style: AppTextStyles.titleLarge.copyWith(color: sectionColor),
                  ),
                ),
                SizedBox(
                  height: 240, // Height for horizontal cards
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: members.length,
                    itemBuilder: (context, mIndex) {
                      final member = members[mIndex];
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.md),
                        child: _buildMemberCard(member, sectionColor),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMemberCard(Map<String, String> member, Color sectionColor) {
    return SizedBox(
      width: 160,
      child: NeonGlow(
        color: sectionColor.withValues(alpha: 0.1),
        blurRadius: 10,
        spreadRadius: 0,
        borderRadius: 20,
        animate: false,
        child: GlassCard(
          borderRadius: 20,
          borderColor: AppColors.glassBorder,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: member['image']!.isNotEmpty
                        ? Image.network(
                            member['image']!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const ColoredBox(
                                color: AppColors.surfaceLight,
                                child: Icon(Icons.person_outline_rounded,
                                    size: 48, color: AppColors.textTertiary),
                              );
                            },
                          )
                        : const ColoredBox(
                            color: AppColors.surfaceLight,
                            child: Icon(Icons.person_outline_rounded,
                                size: 48, color: AppColors.textTertiary),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  member['name'] as String,
                  style: AppTextStyles.titleMedium,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  member['role'] as String,
                  style: AppTextStyles.labelMedium.copyWith(color: sectionColor),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
