// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<Map<String, String>> _ageGroups = [
    {'label': 'Toddler (1–3 years)', 'value': 'toddler_1_3'},
    {'label': 'Child (4–8 years)', 'value': 'child_4_8'},
    {'label': 'Child (9–13 years)', 'value': 'child_9_13'},
    {'label': 'Teen (14–18 years)', 'value': 'teen_14_18'},
    {'label': 'Adult (18+ years)', 'value': 'adult'},
  ];

  Future<void> _logout(BuildContext context) async {
    final userProvider = context.read<UserProvider>();
    userProvider.clearUser();
    if (context.mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          // Profile hero card
          _buildProfileCard(userProvider),
          const SizedBox(height: 20),
          // Stats row
          _buildStatsRow(userProvider),
          const SizedBox(height: 24),
          // Age group setting
          _buildSectionTitle('HEALTH SETTINGS'),
          const SizedBox(height: 10),
          _buildAgeGroupPicker(userProvider),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              'This affects the sugar limit used in AI scans and chatbot responses.',
              style: GoogleFonts.beVietnamPro(
                fontSize: 11,
                color: AppTheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
          if (userProvider.hasRiskScore) ...[
            const SizedBox(height: 24),
            _buildSectionTitle('RISK ASSESSMENT'),
            const SizedBox(height: 10),
            _buildRiskCard(userProvider.riskScore),
          ],
          const SizedBox(height: 32),
          // Logout button
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout, size: 18),
              label: Text(
                'Sign Out',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.08),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bubble_chart, color: AppTheme.primaryColor, size: 26),
          const SizedBox(width: 8),
          Text(
            'Glycobuddy',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryColor,
              fontStyle: FontStyle.italic,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      centerTitle: true,
    );
  }

  Widget _buildProfileCard(UserProvider user) {
    final name = user.username.isNotEmpty ? user.username : 'Glycobuddy User';
    final email = user.email.isNotEmpty ? user.email : 'Not logged in';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'G';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppTheme.outlineVariant.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.primaryFixed.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.verified,
                      color: Colors.white, size: 12),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.onSurface,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 12,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryContainer.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    '${user.streak} Day Streak 🔥',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(UserProvider user) {
    return Row(
      children: [
        Expanded(
          child: _statTile(
            icon: Icons.toll_outlined,
            iconColor: AppTheme.tertiaryColor,
            bgColor: AppTheme.tertiaryFixed.withOpacity(0.3),
            value: '${user.coins}',
            label: 'XP Coins',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statTile(
            icon: Icons.local_fire_department_outlined,
            iconColor: const Color(0xFFE85D04),
            bgColor: const Color(0xFFFFF3CD),
            value: '${user.streak}',
            label: 'Day Streak',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statTile(
            icon: Icons.water_drop_outlined,
            iconColor: AppTheme.primaryColor,
            bgColor: AppTheme.primaryFixed.withOpacity(0.4),
            value: _getDailyLimit(user.ageGroup),
            label: 'Sugar Limit',
          ),
        ),
      ],
    );
  }

  Widget _statTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.onSurface,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.beVietnamPro(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.beVietnamPro(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 2.0,
        color: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildAgeGroupPicker(UserProvider userProvider) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: userProvider.ageGroup,
          isExpanded: true,
          icon: const Icon(Icons.expand_more,
              color: AppTheme.onSurfaceVariant),
          style: GoogleFonts.beVietnamPro(
            fontSize: 15,
            color: AppTheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
          items: _ageGroups.map((group) {
            return DropdownMenuItem<String>(
              value: group['value'],
              child: Text(group['label']!),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              userProvider.setAgeGroup(value);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Age group updated!'),
                    backgroundColor: AppTheme.secondaryColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                );
              }
            }
          },
        ),
      ),
    );
  }

  Widget _buildRiskCard(int score) {
    final maxScore = 8 * 3;
    final percentage = score / maxScore;
    final String riskLevel;
    final Color riskColor;

    if (percentage < 0.33) {
      riskLevel = 'LOW RISK';
      riskColor = AppTheme.secondaryColor;
    } else if (percentage < 0.66) {
      riskLevel = 'MEDIUM RISK';
      riskColor = AppTheme.tertiaryColor;
    } else {
      riskLevel = 'HIGH RISK';
      riskColor = AppTheme.primaryColor;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: riskColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: riskColor.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.monitor_heart_outlined, color: riskColor, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  riskLevel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: riskColor,
                  ),
                ),
                Text(
                  'Score: $score / $maxScore',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 12,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                value: percentage,
                strokeWidth: 5,
                backgroundColor: riskColor.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation<Color>(riskColor),
                strokeCap: StrokeCap.round,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getDailyLimit(String ageGroup) {
    switch (ageGroup) {
      case 'toddler_1_3':
        return '13g';
      case 'child_4_8':
        return '19g';
      default:
        return '25g';
    }
  }
}