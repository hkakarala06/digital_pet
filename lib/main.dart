// TEAM: Replace_with_YourName1, Replace_with_YourName2
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: DigitalPetApp(),
    );
  }
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  final TextEditingController _nameController = TextEditingController();
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 50;

  String selectedActivity = 'Play';
  final List<String> activities = ['Play', 'Run', 'Nap', 'Teach Trick'];

  Timer? hungerTimer;
  Timer? tickTimer; // 1-second ticks used for win timer & energy drain
  int happySeconds = 0;
  bool gameOver = false;
  bool gameWon = false;
  bool _resultDialogShown = false;

  @override
  void initState() {
    super.initState();
    _startTimers();
  }

  void _startTimers() {
    hungerTimer?.cancel();
    tickTimer?.cancel();
    hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) => _onHungryTick());
    tickTimer = Timer.periodic(const Duration(seconds: 1), (_) => _onSecondTick());
  }

  void _stopTimers() {
    hungerTimer?.cancel();
    tickTimer?.cancel();
  }

  void _onHungryTick() {
    if (gameOver || gameWon) return;
    setState(() {
      hungerLevel = min(100, hungerLevel + 5);
      _updateHappinessFromHunger();
      _checkGameOver();
    });
  }

  void _onSecondTick() {
    if (gameOver || gameWon) return;
    setState(() {
      energyLevel = max(0, energyLevel - 1);
      if (happinessLevel > 80) {
        happySeconds++;
        if (happySeconds >= 180) { // 3 minutes = 180 seconds
          gameWon = true;
          _stopTimers();
          _showGameResultDialog(true);
        }
      } else {
        happySeconds = 0;
      }
      _checkGameOver();
    });
  }

  void _updateHappinessFromHunger() {
    if (hungerLevel < 30) {
      happinessLevel = max(0, happinessLevel - 8);
    } else if (hungerLevel > 90) {
      happinessLevel = max(0, happinessLevel - 4);
    }
    happinessLevel = happinessLevel.clamp(0, 100);
  }

  void _checkGameOver() {
    if (hungerLevel >= 100 && happinessLevel <= 10 && !gameOver) {
      gameOver = true;
      _stopTimers();
      _showGameResultDialog(false);
    }
  }

  void _playWithPet() {
    if (gameOver || gameWon) return;
    setState(() {
      happinessLevel = min(100, happinessLevel + 10);
      hungerLevel = min(100, hungerLevel + 5);
      energyLevel = max(0, energyLevel - 10);
      _checkGameOver();
    });
  }

  void _feedPet() {
    if (gameOver || gameWon) return;
    setState(() {
      hungerLevel = max(0, hungerLevel - 15);
      energyLevel = min(100, energyLevel + 10);
      if (hungerLevel < 30) {
        happinessLevel = max(0, happinessLevel - 5);
      } else {
        happinessLevel = min(100, happinessLevel + 5);
      }
      _checkGameOver();
    });
  }

  void _performActivity() {
    if (gameOver || gameWon) return;
    setState(() {
      switch (selectedActivity) {
        case 'Play':
          happinessLevel = min(100, happinessLevel + 15);
          energyLevel = max(0, energyLevel - 10);
          hungerLevel = min(100, hungerLevel + 5);
          break;
        case 'Run':
          happinessLevel = min(100, happinessLevel + 10);
          energyLevel = max(0, energyLevel - 20);
          hungerLevel = min(100, hungerLevel + 10);
          break;
        case 'Nap':
          energyLevel = min(100, energyLevel + 30);
          hungerLevel = min(100, hungerLevel + 2);
          happinessLevel = min(100, happinessLevel + 5);
          break;
        case 'Teach Trick':
          happinessLevel = min(100, happinessLevel + 20);
          energyLevel = max(0, energyLevel - 15);
          hungerLevel = min(100, hungerLevel + 10);
          break;
      }
      _checkGameOver();
    });
  }

  Color _getPetColor() {
    if (happinessLevel > 70) return Colors.green;
    if (happinessLevel < 30) return Colors.red;
    return Colors.yellow;
  }

  String _getMoodText() {
    if (happinessLevel > 70) return 'Happy';
    if (happinessLevel < 30) return 'Unhappy';
    return 'Neutral';
  }

  String _getMoodEmoji() {
    if (happinessLevel > 70) return '😄';
    if (happinessLevel < 30) return '😢';
    return '😐';
  }

  void _setName() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      setState(() {
        petName = name;
        _nameController.clear();
      });
    }
  }

  Future<void> _showGameResultDialog(bool won) async {
    if (_resultDialogShown) return;
    _resultDialogShown = true;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(won ? 'You Win!' : 'Game Over'),
        content: Text(won
            ? 'You kept $petName happy for 3 minutes! 🎉'
            : '$petName became too hungry and unhappy.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resultDialogShown = false;
            },
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resultDialogShown = false;
              _resetGame();
            },
            child: const Text('Reset'),
          )
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      petName = "Your Pet";
      happinessLevel = 50;
      hungerLevel = 50;
      energyLevel = 50;
      happySeconds = 0;
      gameOver = false;
      gameWon = false;
      _resultDialogShown = false;
      _startTimers();
    });
  }

  @override
  void dispose() {
    hungerTimer?.cancel();
    tickTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final petColor = _getPetColor();
    return Scaffold(
      appBar: AppBar(title: const Text('Digital Pet')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Name input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Enter pet name'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _setName, child: const Text('Set')),
              ],
            ),
            const SizedBox(height: 18),

            // Pet display (colored background + transparent PNG)
            CircleAvatar(
              radius: 80,
              backgroundColor: petColor,
              child: ClipOval(
                child: Image.asset(
                  'assets/images/pet.png',
                  width: 140,
                  height: 140,
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) => const Icon(Icons.pets, size: 80),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Mood text + emoji
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${_getMoodEmoji()} ${_getMoodText()}', style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 12),
                Text('Name: $petName', style: const TextStyle(fontSize: 18)),
              ],
            ),

            const SizedBox(height: 18),

            // Stats
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: [
                Chip(label: Text('Happiness: $happinessLevel')),
                Chip(label: Text('Hunger: $hungerLevel')),
                Chip(label: Text('Energy: $energyLevel')),
              ],
            ),

            const SizedBox(height: 12),

            // Energy bar widget (optional feature)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Energy'),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: energyLevel / 100,
                  minHeight: 10,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Buttons - Play / Feed
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(onPressed: _playWithPet, child: const Text('Play with Your Pet')),
                const SizedBox(width: 12),
                ElevatedButton(onPressed: _feedPet, child: const Text('Feed Your Pet')),
              ],
            ),

            const SizedBox(height: 16),

            // Activity selection + perform
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DropdownButton<String>(
                  value: selectedActivity,
                  items: activities.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedActivity = v);
                  },
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _performActivity, child: const Text('Perform')),
              ],
            ),

            const SizedBox(height: 20),

            // Status & controls
            if (gameOver)
              const Text('Game Over. Reset to try again.', style: TextStyle(color: Colors.red)),
            if (gameWon)
              const Text('You won! Great care!', style: TextStyle(color: Colors.green)),

            const SizedBox(height: 12),
            ElevatedButton(onPressed: _resetGame, child: const Text('Reset Game')),
          ],
        ),
      ),
    );
  }
}
