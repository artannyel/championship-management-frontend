import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/entities/player_profile.dart';
import '../controllers/auth_state_notifier.dart';
import '../controllers/player_profile_notifier.dart';

class PlayerProfilePage extends ConsumerStatefulWidget {
  final int playerId;

  const PlayerProfilePage({
    super.key,
    required this.playerId,
  });

  @override
  ConsumerState<PlayerProfilePage> createState() => _PlayerProfilePageState();
}

class _PlayerProfilePageState extends ConsumerState<PlayerProfilePage> {
  PlayerProfile? _demoMockProfile;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final currentUserId = authState.maybeWhen(
      authenticated: (user) => user.id,
      orElse: () => null,
    );
    final isOwnProfile = currentUserId == widget.playerId;

    // Show mock profile if loaded via "Dados de Demonstração" button
    if (_demoMockProfile != null) {
      return Scaffold(
        body: _buildProfileScrollView(_demoMockProfile!, isOwnProfile),
      );
    }

    final profileAsync = ref.watch(playerProfileProvider(widget.playerId));

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(playerProfileProvider(widget.playerId));
        },
        color: AppTheme.primaryGreen,
        backgroundColor: AppTheme.cardColor,
        child: profileAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryGreen),
          ),
          error: (err, stack) {
            // Render beautiful error state with interactive mock option
            return _buildErrorState(context, err);
          },
          data: (profile) {
            return _buildProfileScrollView(profile, isOwnProfile);
          },
        ),
      ),
    );
  }

  Widget _buildProfileScrollView(PlayerProfile profile, bool isOwnProfile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final achievements = profile.achievements;
        final trophies = profile.trophies;

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Dynamic Header Sliver
            _buildAppBar(context, profile),
            
            // Header stats & info adaptation
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildIdentityCard(profile),
                    const SizedBox(height: 16),
                    _buildMvpCounter(profile.mvpsCount),
                    const SizedBox(height: 20),
                    
                    // Responsive Stats block (Rows/Grids)
                    _buildStatsSection(profile.stats, isMobile),
                    const SizedBox(height: 24),
                    
                    // Header label if Mobile (rendered here before the achievements sliver list)
                    if (isMobile) ...[
                      const Text(
                        'Conquistas',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
            
            // Responsive Achievements & Trophies split
            if (isMobile) ...[
              // Mobile Viewport: Native lazy-loading SliverList for Achievements
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: achievements.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Text(
                          'Nenhuma conquista desbloqueada ainda.',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: _buildAchievementTile(achievements[index]),
                          ),
                          childCount: achievements.length,
                        ),
                      ),
              ),
              
              // Mobile Viewport: Trophies Title Header adapter
              SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Troféus',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              
              // Mobile Viewport: Native lazy-loading SliverList for Trophies
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: trophies.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Text(
                          'Nenhum troféu conquistado ainda.',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: _buildTrophyTile(trophies[index]),
                          ),
                          childCount: trophies.length,
                        ),
                      ),
              ),
            ] else ...[
              // Tablet / Desktop Viewport: Side-by-side columns inside a single SliverToBoxAdapter
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Achievements Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Conquistas',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (achievements.isEmpty)
                              const Text(
                                'Nenhuma conquista desbloqueada ainda.',
                                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                              )
                            else
                              ...achievements.map((ach) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: _buildAchievementTile(ach),
                                  )),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Trophies Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Troféus',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (trophies.isEmpty)
                              const Text(
                                'Nenhum troféu conquistado ainda.',
                                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                              )
                            else
                              ...trophies.map((tr) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: _buildTrophyTile(tr),
                                  )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            // Bottom spacing & Logout button
            if (isOwnProfile)
              SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      _buildLogoutButton(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, PlayerProfile profile) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 180,
      backgroundColor: AppTheme.backgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Dark Gradient Mesh Header
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0F3A22),
                    AppTheme.backgroundColor,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            // Background grid patterns
            Positioned(
              right: -30,
              top: -30,
              child: Opacity(
                opacity: 0.08,
                child: const Icon(
                  Icons.sports_soccer,
                  size: 200,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentityCard(PlayerProfile profile) {
    final hasEmojiAvatar = profile.profilePhotoUrl != null &&
        profile.profilePhotoUrl!.runes.length == 1;
    final hasNetworkAvatar = profile.profilePhotoUrl != null && !hasEmojiAvatar;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          // Avatar representation
          Container(
            height: 72,
            width: 72,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryGreen, width: 2),
            ),
            child: Center(
              child: hasEmojiAvatar
                  ? Text(
                      profile.profilePhotoUrl!,
                      style: const TextStyle(fontSize: 36),
                    )
                  : hasNetworkAvatar
                      ? Image.network(
                          profile.profilePhotoUrl!,
                          fit: BoxFit.cover,
                          width: 72,
                          height: 72,
                          errorBuilder: (context, error, stackTrace) => const Icon(
                            Icons.person,
                            size: 40,
                            color: AppTheme.primaryGreen,
                          ),
                        )
                      : const Icon(
                          Icons.person,
                          size: 40,
                          color: AppTheme.primaryGreen,
                        ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '@${profile.username}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                // Role tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'JOGADOR',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGreen,
                      letterSpacing: 0.5,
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

  Widget _buildMvpCounter(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryGreen.withOpacity(0.25),
            AppTheme.primaryGreen.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.emoji_events,
            color: AppTheme.primaryGreen,
            size: 28,
          ),
          const SizedBox(width: 12),
          Text(
            '$count vezes MVP',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(PlayerStats stats, bool isMobile) {
    final tiles = [
      _StatTile(title: 'Partidas', value: stats.matches.toString()),
      _StatTile(title: 'Gols', value: stats.goals.toString()),
      _StatTile(title: 'Assistências', value: stats.assists.toString()),
      _StatTile(title: 'Taxa de Vitória', value: '${stats.winRatePercentage.toInt()}%'),
    ];

    if (isMobile) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.6,
        children: tiles,
      );
    } else {
      return Row(
        children: tiles
            .map((tile) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: tile,
                  ),
                ))
            .toList(),
      );
    }
  }

  Widget _buildAchievementTile(PlayerAchievement ach) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.03)),
      ),
      child: Row(
        children: [
          _buildTierBadge(ach.tier),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ach.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  ach.championshipName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrophyTile(PlayerTrophy tr) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.03)),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_outlined,
              color: Colors.amber,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_ordinal(tr.position)} Lugar',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${tr.teamName} - ${tr.championshipName}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierBadge(String tier) {
    Color badgeColor;
    switch (tier.toLowerCase()) {
      case 'gold':
        badgeColor = Colors.amber;
        break;
      case 'silver':
        badgeColor = const Color(0xFFC0C0C0);
        break;
      case 'bronze':
        badgeColor = const Color(0xFFCD7F32);
        break;
      default:
        badgeColor = AppTheme.primaryGreen;
    }

    return Container(
      height: 36,
      width: 36,
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.workspace_premium,
        color: badgeColor,
        size: 20,
      ),
    );
  }

  String _ordinal(int number) {
    return '${number}º';
  }

  Widget _buildLogoutButton() {
    return OutlinedButton(
      onPressed: () {
        ref.read(authStateProvider.notifier).logout();
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.errorRed,
        side: const BorderSide(color: AppTheme.errorRed),
        minimumSize: const Size.fromHeight(50),
      ),
      child: const Text('Sair'),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_outlined,
              size: 64,
              color: AppTheme.errorRed,
            ),
            const SizedBox(height: 16),
            const Text(
              'Falha ao carregar o perfil',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(playerProfileProvider(widget.playerId));
                  },
                  child: const Text('Tentar novamente'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    // Populate local mock data state for preview/demo
                    setState(() {
                      _demoMockProfile = PlayerProfile(
                        id: widget.playerId,
                        name: 'John Doe (Mock)',
                        username: 'johndoe',
                        profilePhotoUrl: '⚽',
                        mvpsCount: 5,
                        stats: const PlayerStats(
                          goals: 14,
                          assists: 8,
                          matches: 20,
                          winRatePercentage: 65.0,
                        ),
                        achievements: const [
                          PlayerAchievement(
                            title: 'Top Scorer',
                            tier: 'gold',
                            championshipName: 'Série A 2026',
                          ),
                          PlayerAchievement(
                            title: 'Golden Boot',
                            tier: 'gold',
                            championshipName: 'Championship Cup',
                          ),
                        ],
                        trophies: const [
                          PlayerTrophy(
                            id: 501,
                            championshipName: 'Copa Local 2025',
                            teamName: 'Real Futsal',
                            position: 1,
                          ),
                          PlayerTrophy(
                            id: 502,
                            championshipName: 'Super Cup 2026',
                            teamName: 'Real Futsal',
                            position: 2,
                          ),
                        ],
                      );
                    });
                  },
                  child: const Text('Dados de Demonstração'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String title;
  final String value;

  const _StatTile({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
