// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildHeroSection(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _QuestsTab(),
                _LeaderboardTab(),
              ],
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

  Widget _buildHeroSection() {
    final userProvider = Provider.of<UserProvider>(context);
    final coins = userProvider.coins;
    final streak = userProvider.streak;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryColor, AppTheme.primaryContainer],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative background circle
          Positioned(
            right: -20,
            bottom: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.tertiaryColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR TOTAL PROGRESS',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$coins XP',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: LinearProgressIndicator(
                  value: (coins % 500) / 500,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.secondaryFixedDim),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${500 - (coins % 500)} XP until next level',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Colors.white.withOpacity(0.85),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department,
                          color: Colors.orange, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '$streak Day Streak',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelStyle: GoogleFonts.beVietnamPro(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: GoogleFonts.beVietnamPro(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.onSurfaceVariant,
          tabs: const [
            Tab(text: 'Daily Quests'),
            Tab(text: 'Leaderboard'),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Quests Tab
// ─────────────────────────────────────────────

class _QuestsTab extends StatelessWidget {
  // Hardcoded quests (seed data) — in production, stream from Firestore
  static const List<Map<String, dynamic>> _defaultQuests = [
    {
      'id': 'water',
      'title': 'Drink 5 glasses of water',
      'xp': 50,
      'icon': Icons.water_drop,
      'iconColor': 0xFF566500, // secondary
      'iconBg': 0x33D8ED76,
    },
    {
      'id': 'scan',
      'title': 'Scan 2 foods today',
      'xp': 100,
      'icon': Icons.qr_code_scanner,
      'iconColor': 0xFF9E3E00, // primary
      'iconBg': 0x33FFDBCC,
    },
    {
      'id': 'walk',
      'title': 'Take a 15-min post-meal walk',
      'xp': 150,
      'icon': Icons.directions_walk,
      'iconColor': 0xFF705D00, // tertiary
      'iconBg': 0x33FFE16F,
    },
    {
      'id': 'log',
      'title': 'Log your breakfast mood',
      'xp': 20,
      'icon': Icons.edit_note,
      'iconColor': 0xFF566500, // secondary
      'iconBg': 0x33D8ED76,
    },
  ];

  const _QuestsTab();

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final completedQuests = userProvider.completedQuests.toSet();

    final done = completedQuests.length;
    final total = _defaultQuests.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Daily Quests',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ),
            Text(
              '$done/$total Done',
              style: GoogleFonts.beVietnamPro(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.secondaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._defaultQuests.map((quest) {
          final isCompleted = completedQuests.contains(quest['id']);
          return _QuestCard(
            quest: quest,
            isCompleted: isCompleted,
            onComplete: () {
              userProvider.completeQuest(quest['id'] as String, quest['xp'] as int);
            },
          );
        }).toList(),
      ],
    );
  }
}

class _QuestCard extends StatelessWidget {
  const _QuestCard({
    required this.quest,
    required this.isCompleted,
    this.onComplete,
  });

  final Map<String, dynamic> quest;
  final bool isCompleted;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final iconColor = Color(quest['iconColor'] as int);
    final iconBg = Color(quest['iconBg'] as int);
    final icon = quest['icon'] as IconData;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppTheme.surfaceContainerLow
            : AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isCompleted
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quest['title'],
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isCompleted
                        ? AppTheme.onSurfaceVariant
                        : AppTheme.onSurface,
                    decoration: isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '+${quest['xp']} XP',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isCompleted
                        ? AppTheme.onSurfaceVariant
                        : iconColor,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: isCompleted ? null : onComplete,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isCompleted ? AppTheme.secondaryColor : Colors.transparent,
                shape: BoxShape.circle,
                border: isCompleted
                    ? null
                    : Border.all(
                        color: AppTheme.outlineVariant,
                        width: 2,
                      ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Leaderboard Tab
// ─────────────────────────────────────────────

class _LeaderboardTab extends StatelessWidget {
  const _LeaderboardTab();

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final currentUid = userProvider.uid.isNotEmpty ? userProvider.uid : 'mock_uid_123';

    final List<Map<String, dynamic>> _mockLeaderboard = [
      {'userId': 'user1', 'username': 'Alex', 'score': 1200},
      {'userId': 'user2', 'username': 'Sarah', 'score': 950},
      {'userId': 'user3', 'username': 'John', 'score': 820},
      {'userId': currentUid, 'username': userProvider.username.isNotEmpty ? userProvider.username : 'You', 'score': userProvider.coins},
      {'userId': 'user4', 'username': 'Emma', 'score': 150},
    ];

    _mockLeaderboard.sort((a, b) => b['score'].compareTo(a['score']));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Text(
          'Community Leaderboard',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        _buildPodium(_mockLeaderboard),
        const SizedBox(height: 16),
        ...List.generate(
          _mockLeaderboard.length,
          (i) {
            final data = _mockLeaderboard[i];
            final isMe = data['userId'] == currentUid;
            return _LeaderboardRow(
              rank: i + 1,
              name: data['username'] ?? 'User',
              score: (data['score'] as num?)?.toInt() ?? 0,
              isMe: isMe,
            );
          },
        ),
      ],
    );
  }

  Widget _buildPodium(List<Map<String, dynamic>> docs) {
    final first = docs[0];
    final second = docs[1];
    final third = docs[2];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _PodiumItem(
              rank: 2,
              name: second['username'] ?? 'User',
              score: (second['score'] as num?)?.toInt() ?? 0,
              height: 70),
          _PodiumItem(
              rank: 1,
              name: first['username'] ?? 'User',
              score: (first['score'] as num?)?.toInt() ?? 0,
              height: 90),
          _PodiumItem(
              rank: 3,
              name: third['username'] ?? 'User',
              score: (third['score'] as num?)?.toInt() ?? 0,
              height: 55),
        ],
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  const _PodiumItem({
    required this.rank,
    required this.name,
    required this.score,
    required this.height,
  });

  final int rank;
  final String name;
  final int score;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = {
      1: AppTheme.tertiaryFixed,
      2: AppTheme.surfaceContainerHighest,
      3: const Color(0xFFE8C4A0),
    };
    final textColors = {
      1: AppTheme.primaryColor,
      2: AppTheme.onSurfaceVariant,
      3: const Color(0xFF8B5E3C),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rank == 1)
          const Icon(Icons.emoji_events, color: AppTheme.tertiaryColor, size: 24),
        CircleAvatar(
          radius: rank == 1 ? 28 : 22,
          backgroundColor: colors[rank]!,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: GoogleFonts.plusJakartaSans(
              fontSize: rank == 1 ? 20 : 16,
              fontWeight: FontWeight.w800,
              color: textColors[rank],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name.length > 8 ? '${name.substring(0, 7)}…' : name,
          style: GoogleFonts.beVietnamPro(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppTheme.onSurface,
          ),
        ),
        Text(
          '$score XP',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: textColors[rank],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 56,
          height: height,
          decoration: BoxDecoration(
            color: colors[rank]!.withOpacity(0.4),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '#$rank',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: textColors[rank],
            ),
          ),
        ),
      ],
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({
    required this.rank,
    required this.name,
    required this.score,
    required this.isMe,
  });

  final int rank;
  final String name;
  final int score;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isMe
            ? AppTheme.primaryFixed.withOpacity(0.35)
            : AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: isMe
            ? Border.all(color: AppTheme.primaryColor.withOpacity(0.3))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '#$rank',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isMe ? AppTheme.primaryColor : AppTheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 18,
            backgroundColor: isMe
                ? AppTheme.primaryFixed
                : AppTheme.surfaceContainerHigh,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isMe ? AppTheme.primaryColor : AppTheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMe ? '$name (You)' : name,
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13,
                    fontWeight: isMe ? FontWeight.w800 : FontWeight.w700,
                    color: isMe ? AppTheme.primaryColor : AppTheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$score XP',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: isMe ? AppTheme.primaryColor : AppTheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}