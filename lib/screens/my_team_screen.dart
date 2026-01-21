import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/team_provider.dart';
import '../models/player_model.dart';
import 'player_stats_screen.dart';

class MyTeamScreen extends StatelessWidget {
  const MyTeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Team'),
        actions: [
          Consumer<TeamProvider>(
            builder: (context, teamProvider, child) {
              if (teamProvider.players.isEmpty) return const SizedBox();
              return IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Clear Team'),
                      content: const Text('Are you sure you want to clear your entire team?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await teamProvider.clearTeam();
                  }
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<TeamProvider>(
        builder: (context, teamProvider, child) {
          if (teamProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (teamProvider.players.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.groups_outlined,
                    size: 100,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No players in your team',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Go to Select tab to add players',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Team Stats
              Container(
                padding: const EdgeInsets.all(16),
                color: const Color(0xFF37003C),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(
                      label: 'Players',
                      value: '${teamProvider.players.length}/11',
                      color: Colors.white,
                    ),
                    _StatItem(
                      label: 'Budget Left',
                      value: '\$${(100 - teamProvider.totalValue).toStringAsFixed(1)}',
                      color: Colors.white,
                    ),
                    _StatItem(
                      label: 'Total Points',
                      value: '${teamProvider.totalPoints}',
                      color: Colors.white,
                    ),
                  ],
                ),
              ),

              // Formation Display
              if (teamProvider.fantasyTeam != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[100],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Formation: ${teamProvider.fantasyTeam!.formation}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'GK: ${teamProvider.fantasyTeam!.goalkeepers} '
                        'DEF: ${teamProvider.fantasyTeam!.defenders} '
                        'MID: ${teamProvider.fantasyTeam!.midfielders} '
                        'FWD: ${teamProvider.fantasyTeam!.forwards}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),

              // Players List
              Expanded(
                child: ListView.builder(
                  itemCount: teamProvider.players.length,
                  itemBuilder: (context, index) {
                    final player = teamProvider.players[index];
                    return _PlayerCard(
                      player: player,
                      onRemove: () async {
                        await teamProvider.removePlayer(player.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${player.name} removed from team'),
                            ),
                          );
                        }
                      },
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlayerStatsScreen(player: player),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color.withOpacity(0.8),
          ),
        ),
      ],
    );
  }
}

class _PlayerCard extends StatelessWidget {
  final Player player;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  const _PlayerCard({
    required this.player,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF37003C),
          child: Text(
            _getPositionAbbr(player.position),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          player.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${player.team} • ${player.position}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${player.price.toStringAsFixed(1)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '${player.points} pts',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }

  String _getPositionAbbr(String position) {
    switch (position.toLowerCase()) {
      case 'goalkeeper':
        return 'GK';
      case 'defender':
        return 'DF';
      case 'midfielder':
        return 'MF';
      case 'attacker':
      case 'forward':
        return 'FW';
      default:
        return 'PL';
    }
  }
}
