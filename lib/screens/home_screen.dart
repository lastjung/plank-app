import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/voice_service.dart';
import '../services/db_service.dart';
import '../models/workout.dart';
import 'settings_screen.dart';
import 'history_screen.dart';
import '../services/korean_number_converter.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final VoiceService _voiceService = VoiceService();
  final DBService _dbService = DBService();
  
  Timer? _timer;
  Timer? _idleTimer;
  int _seconds = 0;
  bool _isActive = false;
  bool _isListeningEnabled = true;

  int _threshold = 0; // 0 means no limit
  double _sensitivity = 1.0;
  String _languageCode = 'ko-KR';

  @override
  void initState() {
    super.initState();
    _initVoice();
    _resetIdleTimer();
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    if (!_isActive) {
      _idleTimer = Timer(Duration(seconds: 30), () {
        _stopVoiceListeningManually();
      });
    }
  }

  void _stopVoiceListeningManually() {
    _voiceService.stopListening();
    setState(() {
      _isListeningEnabled = false;
    });
  }

  void _startVoiceListeningManually() {
    _initVoice();
    setState(() {
      _isListeningEnabled = true;
    });
    _resetIdleTimer();
  }

  void _initVoice() async {
    await _voiceService.initSpeech();
    await _voiceService.speak(''); // Pre-warm engine
    _startVoiceListening();
  }

  void _startVoiceListening() {
    _voiceService.startListening((text) {
      _resetIdleTimer();
      if (text.contains('START') || text.contains('시작')) {
        _startTimer();
      } else if (text.contains('STOP') || text.contains('정지') || text.contains('그만')) {
        _stopTimer();
      }
    });
  }

  void _startTimer() {
    if (_isActive) return;
    _idleTimer?.cancel();
    setState(() {
      _isActive = true;
      _isListeningEnabled = true;
    });
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _seconds++;
        String textToSpeak = _languageCode == 'ko-KR' 
            ? KoreanNumberConverter.convert(_seconds) 
            : '$_seconds';
        _voiceService.speak(textToSpeak);
      });
      
      if (_threshold > 0 && _seconds >= _threshold) {
        _stopTimer();
        _voiceService.speak(_languageCode == 'ko-KR' ? '목표 달성!' : 'Goal achieved!');
      }
    });
  }

  void _stopTimer() {
    if (!_isActive) return;
    _timer?.cancel();
    setState(() {
      _isActive = false;
    });
    _resetIdleTimer();
  }

  void _resetTimer() {
    _stopTimer();
    setState(() {
      _seconds = 0;
    });
    _resetIdleTimer();
  }

  void _saveWorkout() async {
    if (_seconds == 0) return;
    String now = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    await _dbService.insertWorkout(Workout(dateTime: now, durationSeconds: _seconds));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('기록되었습니다: $now')));
  }

  @override
  Widget build(BuildContext context) {
    double progress = _threshold > 0 ? (_seconds / _threshold).clamp(0.0, 1.0) : 0.0;
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('PLANK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w300, letterSpacing: 8)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.history, color: Colors.white70),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white70),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsScreen(
                  initialThreshold: _threshold,
                  initialSensitivity: _sensitivity,
                  initialLanguage: _languageCode,
                )),
              );
              if (result != null) {
                setState(() {
                  _threshold = result['threshold'];
                  _sensitivity = result['sensitivity'];
                  _languageCode = result['languageCode'];
                });
                _voiceService.setLanguage(_languageCode);
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFB54B00), Color(0xFF6B2D00)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 60),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 280,
                    height: 280,
                    child: CircularProgressIndicator(
                      value: (_isActive && _threshold > 0) ? progress : (_isActive ? null : 0.0), 
                      strokeWidth: 8,
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.orangeAccent),
                    ),
                  ),
                  Text(
                    '$_seconds',
                    style: TextStyle(fontSize: 120, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
              SizedBox(height: 60),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildIconButton(
                    icon: _isActive ? Icons.pause : Icons.play_arrow,
                    color: Colors.white.withOpacity(0.2),
                    onPressed: _isActive ? _stopTimer : _startTimer,
                  ),
                  SizedBox(width: 20),
                  _buildIconButton(
                    icon: Icons.refresh,
                    color: Colors.white.withOpacity(0.2),
                    onPressed: _resetTimer,
                  ),
                  SizedBox(width: 20),
                  _buildIconButton(
                    icon: Icons.save,
                    color: Colors.white.withOpacity(0.2),
                    onPressed: _saveWorkout,
                  ),
                ],
              ),
              if (!_isListeningEnabled) ...[
                SizedBox(height: 20),
                TextButton.icon(
                  onPressed: _startVoiceListeningManually,
                  icon: Icon(Icons.mic_off, color: Colors.white54),
                  label: Text('음성 명령 다시 켜기 (30초 미사용으로 절전)', style: TextStyle(color: Colors.white54)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({required IconData icon, required Color color, required VoidCallback onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        iconSize: 32,
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _idleTimer?.cancel();
    _voiceService.stopListening();
    super.dispose();
  }
}
