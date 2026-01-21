import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../providers/team_provider.dart';
import '../utils/constants.dart';
import 'player_stats_screen.dart';

class TeamSelectionScreen extends StatefulWidget {
  const TeamSelectionScreen({super.key});

  @override
  State<TeamSelectionScreen> createState() => _TeamSelectionScreenState();
}

class _TeamSelectionScreenState extends State<TeamSelectionScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<PlayerProvider>().fetchPlayers(leagueId: Constants.premierLeagueId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Players'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Consumer<PlayerProvider>(
            builder: (context, playerProvider, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search players...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                        onChanged: (value) {
                          if (value.length > 2) {
                            playerProvider.searchPlayers(value);
                          } else if (value.isEmpty) {
                            playerProvider.clearSearch();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.filter_list),
                      onSelected: (position) {
                        playerProvider.filterByPosition(position);
                      },
                      itemBuilder: (context) {
                        return Constants.positions.map((position) {
                          return PopupMenuItem(
                            value: position,
                            child: Text(position),
                          );
                        }).toList();
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      body: Consumer2<PlayerProvider, TeamProvider>(
        builder: (context, playerProvider, teamProvider, child) {
          if (playerProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (playerProvider.players.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.search_off,
                    size: 100,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No players found',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      playerProvider.fetchPlayers(
                        leagueId: Constants.premierLeagueId,
                      );
                    },
                    child: const Text('Reload'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Budget Bar
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.grey[100],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      'Players: ${teamProvider.players.length}/11',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Budget: \$${(100 - teamProvider.totalValue).toStringAsFixed(1)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // Players List
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => playerProvider.fetchPlayers(
                    leagueId: Constants.premierLeagueId,
                  ),
                  child: ListView.builder(
                    itemCount: playerProvider.players.length,
                    itemBuilder: (context, index) {
                      final player = playerProvider.players[index];
                      final isInTeam = teamProvider.players
                          .any((p) => p.id == player.id);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PlayerStatsScreen(player: player),
                              ),
                            );
                          },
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
                              const SizedBox(width: 8),
                              IconButton(
                                icon: Icon(
                                  isInTeam
                                      ? Icons.check_circle
                                      : Icons.add_circle_outline,
                                  color: isInTeam ? Colors.green : null,
                                ),
                                onPressed: isInTeam
                                    ? null
                                    : () async {
                                        final success = await teamProvider.addPlayer(player);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                success
                                                    ? '${player.name} added to team'
                                                    : teamProvider.errorMessage,
                                              ),
                                              backgroundColor: success
                                                  ? Colors.green
                                                  : Colors.red,
                                            ),
                                          );
                                        }
                                      },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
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
