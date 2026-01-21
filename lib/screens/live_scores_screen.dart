import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/match_provider.dart';

class LiveScoresScreen extends StatefulWidget {
  const LiveScoresScreen({super.key});

  @override
  State<LiveScoresScreen> createState() => _LiveScoresScreenState();
}

class _LiveScoresScreenState extends State<LiveScoresScreen> {
  @override
  void initState() {
    super.initState();
    _loadLiveMatches();
  }

  Future<void> _loadLiveMatches() async {
    final matchProvider = context.read<MatchProvider>();
    await matchProvider.fetchLiveMatches();
    matchProvider.startLiveMatchesRefresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Scores'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLiveMatches,
          ),
        ],
      ),
      body: Consumer<MatchProvider>(
        builder: (context, matchProvider, child) {
          if (matchProvider.isLoadingLive) {
            return const Center(child: CircularProgressIndicator());
          }

          if (matchProvider.errorMessage.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 100,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    matchProvider.errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadLiveMatches,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (matchProvider.liveMatches.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.sports_soccer,
                    size: 100,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No live matches at the moment',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Check back later for live scores',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadLiveMatches,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadLiveMatches,
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: matchProvider.liveMatches.length,
              itemBuilder: (context, index) {
                final match = matchProvider.liveMatches[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Match Status
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.circle,
                                size: 8,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                match.elapsed != null
                                    ? '${match.elapsed}\''
                                    : match.status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Teams and Score
                        Row(
                          children: [
                            // Home Team
                            Expanded(
                              child: Column(
                                children: [
                                  if (match.homeTeamLogo.isNotEmpty)
                                    Image.network(
                                      match.homeTeamLogo,
                                      height: 50,
                                      width: 50,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.shield, size: 50),
                                    )
                                  else
                                    const Icon(Icons.shield, size: 50),
                                  const SizedBox(height: 8),
                                  Text(
                                    match.homeTeam,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Score
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        '${match.homeScore}',
                                        style: const TextStyle(
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      const Text(
                                        '-',
                                        style: TextStyle(
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Text(
                                        '${match.awayScore}',
                                        style: const TextStyle(
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Away Team
                            Expanded(
                              child: Column(
                                children: [
                                  if (match.awayTeamLogo.isNotEmpty)
                                    Image.network(
                                      match.awayTeamLogo,
                                      height: 50,
                                      width: 50,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.shield, size: 50),
                                    )
                                  else
                                    const Icon(Icons.shield, size: 50),
                                  const SizedBox(height: 8),
                                  Text(
                                    match.awayTeam,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Venue
                        if (match.venue.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            match.venue,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
