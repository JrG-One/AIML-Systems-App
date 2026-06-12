import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/neon_glow.dart';
import '../../qna/screens/qna_screen.dart';

class KeynotesScreen extends StatelessWidget {
  const KeynotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background circuits / overlay logic
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: Image.network(
                'https://www.aimlsystems.org/2026/wp-content/uploads/2026/01/circuit-board-bg.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(),
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                _buildSliverAppBar(context),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: AppSpacing.xl),
                      _buildHeroSection(),
                      const SizedBox(height: 50),
                      
                      // Dr. Rajeev Rastogi
                      _FeaturedSpeakerCard(
                        name: 'Dr. Rajeev Rastogi',
                        title: 'VP and Head of Research',
                        company: '@ Amazon India',
                        image: 'https://firebasestorage.googleapis.com/v0/b/aimlsystems-app/o/speakers%2Frajeev.jpg?alt=media',
                        bio: 'Dr. Rajeev Rastogi is the Vice President of Machine Learning at Amazon India. He leads the development of advanced ML models and scalable AI systems that power Amazon\'s e-commerce, supply chain, and digital ecosystems.',
                        subBio: 'With decades of experience spanning Bell Labs, Yahoo!, and Amazon, his keynote will bridge the critical gap between theoretical machine learning and massive-scale industrial system deployment.',
                        keynoteTitle: 'To Be Announced',
                        abstract: 'The exact title and abstract of Dr. Rastogi\'s keynote address will be updated here shortly. Expect a deep dive into real-world AI constraints, scalable architectures, and next-generation AIOps.',
                        linkedin: 'https://in.linkedin.com/in/rajeev-rastogi-5019701',
                        scholar: 'https://scholar.google.com/citations?user=3ggE9SkAAAAJ&hl=en',
                        accentColor: AppColors.neonCyan,
                        bioUrl: 'https://en.wikipedia.org/wiki/Rajeev_Rastogi',
                      ),
                      
                      const SizedBox(height: 50),

                      // Prof. Michele Magno
                      _FeaturedSpeakerCard(
                        name: 'Prof. Michele Magno',
                        title: 'Professor & Head of Edge AI and Sensing Lab',
                        company: '@ ETH Zurich',
                        image: 'https://firebasestorage.googleapis.com/v0/b/aimlsystems-app/o/speakers%2Fmichele.jpg?alt=media',
                        bio: 'Michele Magno (Fellow Member, IEEE) is Professor and Head of the Project-Based Learning Center at ETH Zurich, where he also leads the Edge AI and Sensing Lab. In 2026, he will be Head of the Edge AI and Sensing Lab at the Italian Institute of Artificial Intelligence.',
                        subBio: 'His research focuses on wireless sensor networks, wearable systems, edge machine learning, smart sensing, and autonomous robots. With over 400 publications, he has established strong partnerships with industry leaders including IBM Research, Sony, STMicroelectronics, and Ferrari.',
                        keynoteTitle: 'From Wearables to Robotics: Energy-Efficient Sensing and Edge AI for Real-World Intelligent Systems',
                        abstract: 'Recent advances in sensing technologies and edge artificial intelligence are enabling a new generation of intelligent systems capable of operating directly in the physical world with low latency, reduced energy consumption, and increased autonomy.',
                        linkedin: 'https://www.linkedin.com/in/michele-magno-20b981a/',
                        scholar: 'https://scholar.google.com/citations?user=ytj7UUcAAAAJ&hl=en',
                        accentColor: const Color(0xFFBC13FE),
                        bioUrl: 'https://www.linkedin.com/in/michele-magno-20b981a/',
                      ),

                      const SizedBox(height: 80),
                      _buildUpcomingSection(),
                      const SizedBox(height: 100),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.neonCyan),
        onPressed: () => Navigator.pop(context),
      ),
      floating: true,
      title: const Text('AIMLSystems 2026', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      centerTitle: true,
    );
  }

  Widget _buildHeroSection() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.neonCyan),
            borderRadius: BorderRadius.circular(20),
            color: AppColors.neonCyan.withValues(alpha: 0.05),
          ),
          child: const Text(
            'AIMLSYSTEMS 2026',
            style: TextStyle(
              color: AppColors.neonCyan,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 15),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.neonCyan, Colors.white, Color(0xFFBC13FE)],
          ).createShader(bounds),
          child: const Text(
            'Keynote Speakers',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.1,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Insights from global visionaries at the forefront of AI and Systems Engineering',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 18,
            fontWeight: FontWeight.w300,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        NeonGlow(
          color: AppColors.neonCyan,
          child: Container(
            width: 120,
            height: 4,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.neonCyan, Color(0xFFBC13FE)]),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingSection() {
    return Column(
      children: [
        Text(
          'More Visionaries Announcing Soon',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white.withValues(alpha: 0.5),
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: 250,
          child: GlassCard(
            borderColor: Colors.white.withValues(alpha: 0.1),
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.neonCyan, width: 2),
                  ),
                  child: const Icon(Icons.person_outline, size: 40, color: AppColors.neonCyan),
                ),
                const SizedBox(height: 20),
                const Text('Keynote Speaker 3', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                const Text('To Be Confirmed', style: TextStyle(color: AppColors.neonCyan, fontSize: 13, letterSpacing: 1)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FeaturedSpeakerCard extends StatelessWidget {
  final String name;
  final String title;
  final String company;
  final String image;
  final String bio;
  final String subBio;
  final String keynoteTitle;
  final String abstract;
  final String linkedin;
  final String scholar;
  final Color accentColor;
  final String bioUrl;

  const _FeaturedSpeakerCard({
    required this.name,
    required this.title,
    required this.company,
    required this.image,
    required this.bio,
    required this.subBio,
    required this.keynoteTitle,
    required this.abstract,
    required this.linkedin,
    required this.scholar,
    required this.accentColor,
    required this.bioUrl,
  });

  @override
  Widget build(BuildContext context) {
    return NeonGlow(
      color: accentColor.withValues(alpha: 0.1),
      blurRadius: 20,
      child: GlassCard(
        borderColor: accentColor.withValues(alpha: 0.3),
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Stack(
              children: [
                // Image
                Container(
                  height: 350,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    image: DecorationImage(
                      image: NetworkImage(image),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // Gradient Overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.background.withValues(alpha: 0.95),
                        ],
                      ),
                    ),
                  ),
                ),
                // "KEYNOTE" tag
                Positioned(
                  bottom: 20,
                  left: 20,
                  child: Text(
                    'KEYNOTE',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                      shadows: [Shadow(color: accentColor, blurRadius: 10)],
                    ),
                  ),
                ),
                // Social Links
                Positioned(
                  bottom: 15,
                  right: 20,
                  child: Row(
                    children: [
                      _SocialButton(icon: Icons.link, url: linkedin, color: accentColor),
                      const SizedBox(width: 10),
                      _SocialButton(icon: Icons.public, url: scholar, color: accentColor),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1)),
                  const SizedBox(height: 5),
                  RichText(
                    text: TextSpan(
                      text: '$title ',
                      style: const TextStyle(fontSize: 18, color: AppColors.textSecondary),
                      children: [
                        TextSpan(
                          text: company,
                          style: TextStyle(color: accentColor == AppColors.neonCyan ? const Color(0xFFFF9900) : accentColor, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
                  const SizedBox(height: 25),
                  Text(bio, style: const TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.6)),
                  const SizedBox(height: 15),
                  Text(subBio, style: const TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.6)),
                  const SizedBox(height: 30),
                  
                  // Abstract Box
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.05),
                      border: Border(left: BorderSide(color: accentColor, width: 3)),
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.comment, size: 16, color: accentColor),
                            const SizedBox(width: 10),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  text: 'Keynote Title: ',
                                  style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 14),
                                  children: [
                                    TextSpan(text: keynoteTitle, style: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(abstract, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13, height: 1.6)),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 35),
                  // CTA Button
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QnaScreen())),
                      icon: const Icon(Icons.question_answer_rounded, size: 20),
                      label: Text('Ask $name a Question'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: accentColor,
                        side: BorderSide(color: accentColor),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                      ),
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
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String url;
  final Color color;

  const _SocialButton({required this.icon, required this.url, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Center(child: Icon(icon, color: Colors.white, size: 18)),
    );
  }
}
