import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

const String kDatabaseUrl =
    'https://efootball-tournament-bd-32e61-default-rtdb.firebaseio.com';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyDxtbt9qC_Ca_5DJ90ojtri3_5NlER30cI',
      appId: '1:1058336277822:web:ca604f9555294d104d586f',
      messagingSenderId: '1058336277822',
      projectId: 'efootball-tournament-bd-32e61',
      storageBucket: 'efootball-tournament-bd-32e61.firebasestorage.app',
      databaseURL: kDatabaseUrl,
    ),
  );
  runApp(const EFootballTournamentBdApp());
}

class EFootballTournamentBdApp extends StatelessWidget {
  const EFootballTournamentBdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'eFootball Tournament Bd',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const TournamentHomePage(),
    );
  }
}

class TournamentHomePage extends StatefulWidget {
  const TournamentHomePage({super.key});

  @override
  State<TournamentHomePage> createState() => _TournamentHomePageState();
}

class _TournamentHomePageState extends State<TournamentHomePage> {
  final TextEditingController _playerController = TextEditingController();
  final TextEditingController _roomCodeController = TextEditingController();

  DatabaseReference get _matchesRef =>
      FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: kDatabaseUrl,
      ).ref('matches');

  Future<void> _addMatch() async {
    final player = _playerController.text.trim();
    final roomCode = _roomCodeController.text.trim();
    if (player.isEmpty || roomCode.isEmpty) return;

    await _matchesRef.push().set({
      'player': player,
      'roomCode': roomCode,
      'status': 'Waiting',
      'createdAt': ServerValue.timestamp,
    });

    _playerController.clear();
    _roomCodeController.clear();
  }

  @override
  void dispose() {
    _playerController.dispose();
    _roomCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('eFootball Tournament Bd'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _playerController,
              decoration: const InputDecoration(
                labelText: 'Player Name / Team',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _roomCodeController,
              decoration: const InputDecoration(
                labelText: 'eFootball Room Code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _addMatch,
                icon: const Icon(Icons.sports_esports),
                label: const Text('Create 1v1 Match'),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Live Matches',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<DatabaseEvent>(
                stream: _matchesRef.onValue,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final raw = snapshot.data?.snapshot.value;
                  if (raw == null || raw is! Map) {
                    return const Center(
                      child: Text('No matches yet. Create one above.'),
                    );
                  }

                  final items = raw.entries.toList().reversed.toList();
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final entry = items[index];
                      final data = entry.value is Map
                          ? Map<dynamic, dynamic>.from(entry.value as Map)
                          : <dynamic, dynamic>{};
                      final player = (data['player'] ?? 'Player').toString();
                      final roomCode = (data['roomCode'] ?? '-').toString();
                      final status = (data['status'] ?? 'Waiting').toString();

                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.emoji_events),
                          title: Text(player),
                          subtitle: Text('Room Code: $roomCode • $status'),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
