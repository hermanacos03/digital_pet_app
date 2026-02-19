import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;

  int _energyLevel = 50;

  int _happyCounter = 0;
  bool _ended = false;

  String _activity = "Run";
  final List<String> _activities = ["Run", "Sleep", "Walk", "Train"];

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    Timer(const Duration(seconds: 30), handleTimeout);
  }

  void handleTimeout() {
    setState(() {
      if (_ended) return;

      _updateHunger();
      _updateHunger();

      if (_energyLevel > 0) _energyLevel -= 2;
      if (_energyLevel < 0) _energyLevel = 0;

      _winorloss(true);
    });

    startTimer();
  }

  void _winorloss(bool fromTick) {
    if (_ended) return;

    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _ended = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          title: Text("Game Over"),
        ),
      );
      return;
    }

    if (happinessLevel > 80) {
      if (fromTick) _happyCounter++;
      if (_happyCounter >= 6) {
        _ended = true;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const AlertDialog(
            title: Text("You Win!"),
          ),
        );
      }
    } else {
      _happyCounter = 0;
    }
  }

  void _updateHunger() {
    hungerLevel += 5;
    if (hungerLevel > 100) {
      hungerLevel = 100;
      happinessLevel -= 20;
      if (happinessLevel < 0) happinessLevel = 0;
    }
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
    if (happinessLevel > 100) happinessLevel = 100;
    if (happinessLevel < 0) happinessLevel = 0;
  }

  String _moodText(int h) {
    if (h > 70) return "Happy";
    if (h >= 30) return "Neutral";
    return "Sad";
  }

  IconData _moodIcon(int h) {
    if (h > 70) return Icons.sentiment_very_satisfied;
    if (h >= 30) return Icons.sentiment_neutral;
    return Icons.sentiment_very_dissatisfied;
  }

  void _playWithPet() {
    setState(() {
      if (_ended) return;

      if (_activity == "Run") {
        happinessLevel += 15;
        _updateHunger();
        _updateHunger();
        _energyLevel -= 15;
      } else if (_activity == "Walk") {
        happinessLevel += 10;
        _updateHunger();
        _energyLevel -= 8;
      } else if (_activity == "Train") {
        happinessLevel += 20;
        _updateHunger();
        _updateHunger();
        _updateHunger();
        _energyLevel -= 20;
      } else if (_activity == "Sleep") {
        _energyLevel += 25;
        _updateHunger();
        happinessLevel += 5;
      }

      if (happinessLevel > 100) happinessLevel = 100;
      if (happinessLevel < 0) happinessLevel = 0;

      if (_energyLevel > 100) _energyLevel = 100;
      if (_energyLevel < 0) _energyLevel = 0;

      _winorloss(false);
    });
  }

  void _feedPet() {
    setState(() {
      if (_ended) return;

      hungerLevel -= 10;
      if (hungerLevel < 0) hungerLevel = 0;

      _energyLevel += 10;
      if (_energyLevel > 100) _energyLevel = 100;

      _updateHappiness();
      _winorloss(false);
    });
  }

  Color _moodColor(int happinessLevel) {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            TextField(
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter a name',
              ),
              onSubmitted: (value) {
                setState(() {
                  petName = value.trim().isEmpty ? "Your Pet" : value.trim();
                });
              },
            ),
            const SizedBox(height: 20),
            DropdownButton<String>(
              value: _activity,
              items: _activities
                  .map((a) => DropdownMenuItem<String>(
                        value: a,
                        child: Text(a),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _activity = value;
                });
              },
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _moodText(happinessLevel),
                  style: const TextStyle(fontSize: 20.0),
                ),
                const SizedBox(width: 8),
                Icon(
                  _moodIcon(happinessLevel),
                  size: 28,
                  color: _moodColor(happinessLevel),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                _moodColor(happinessLevel),
                BlendMode.modulate,
              ),
              child: Image.asset(
                'assets/gatey.jpeg',
                width: 200,
              ),
            ),
            const SizedBox(height: 16),
            Text('Name: $petName', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16.0),
            Text('Happiness Level: $happinessLevel',
                style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16.0),
            Text('Hunger Level: $hungerLevel', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 16.0),
            Text('Energy Level: $_energyLevel', style: TextStyle(fontSize: 20.0)),
            SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: _playWithPet,
              child: Text('Do Activity'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _feedPet,
              child: Text('Feed Your Pet'),
            ),
          ],
        ),
      ),
    );
  }
}
