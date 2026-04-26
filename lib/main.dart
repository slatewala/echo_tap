import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() => runApp(const EchoTapApp());

class EchoTapApp extends StatelessWidget {
  const EchoTapApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Echo Tap',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true),
        home: const GamePage(),
      );
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final _rng = Random();
  final _sfx = AudioPlayer();
  final List<int> _seq = [];
  int _userIdx = 0;
  bool _playing = false;
  bool _gameOver = false;
  int _flash = -1;
  int _best = 0;

  static const _colors = [
    Color(0xFFFF4081),
    Color(0xFF00E676),
    Color(0xFF2979FF),
    Color(0xFFFFEA00),
  ];

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() {
      _seq.clear();
      _userIdx = 0;
      _gameOver = false;
    });
    await _addAndReplay();
  }

  Future<void> _addAndReplay() async {
    _seq.add(_rng.nextInt(4));
    _userIdx = 0;
    setState(() => _playing = true);
    await Future.delayed(const Duration(milliseconds: 450));
    final delay = max(160, 600 - _seq.length * 22);
    for (final c in _seq) {
      setState(() => _flash = c);
      _sfx.play(AssetSource('sfx.wav'));
      await Future.delayed(Duration(milliseconds: delay));
      setState(() => _flash = -1);
      await Future.delayed(const Duration(milliseconds: 90));
    }
    setState(() => _playing = false);
  }

  void _tap(int c) {
    if (_playing || _gameOver) {
      if (_gameOver) _start();
      return;
    }
    setState(() => _flash = c);
    _sfx.play(AssetSource('sfx.wav'));
    Future.delayed(const Duration(milliseconds: 140),
        () => setState(() => _flash = -1));
    if (c == _seq[_userIdx]) {
      _userIdx++;
      if (_userIdx >= _seq.length) {
        if (_seq.length > _best) _best = _seq.length;
        Future.delayed(const Duration(milliseconds: 350), _addAndReplay);
      }
    } else {
      setState(() => _gameOver = true);
    }
  }

  @override
  void dispose() {
    _sfx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      body: SafeArea(
        child: Column(children: [
          const SizedBox(height: 20),
          Text('${_seq.length}',
              style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold)),
          Text(_playing ? 'WATCH' : (_gameOver ? 'GAME OVER · TAP ANY' : 'YOUR TURN'),
              style: TextStyle(
                  color: _gameOver ? const Color(0xFFFF4081) : Colors.white54)),
          Text('best $_best', style: const TextStyle(color: Colors.white38)),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: List.generate(4, (i) {
                  final lit = _flash == i;
                  return GestureDetector(
                    onTap: () => _tap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 80),
                      decoration: BoxDecoration(
                        color: lit ? _colors[i] : _colors[i].withOpacity(0.25),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: lit
                            ? [
                                BoxShadow(
                                    color: _colors[i].withOpacity(0.7),
                                    blurRadius: 40)
                              ]
                            : [],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
