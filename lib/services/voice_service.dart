import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();
  bool _isListening = false;

  VoiceService() {
    _initTts();
  }

  Future<void> _initTts() async {
    await setLanguage("ko-KR");
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
  }

  Future<void> setLanguage(String languageCode) async {
    await _tts.setLanguage(languageCode);
    
    // On web, voices might not be immediately available
    int retries = 0;
    List<dynamic>? voices;
    while (retries < 10) {
      voices = await _tts.getVoices;
      if (voices != null && voices.isNotEmpty) break;
      await Future.delayed(Duration(milliseconds: 500));
      retries++;
    }

    if (languageCode == 'ko-KR') {
      if (voices != null) {
        bool foundSpecificFemale = false;
        for (var voice in voices) {
          String name = voice['name'].toString().toLowerCase();
          String locale = voice['locale'].toString();
          
          if (locale.contains('ko-KR')) {
            // Priority matches for known female voices
            if (name.contains('female') || 
                name.contains('woman') || 
                name.contains('yuna') || 
                name.contains('narae') ||
                name.contains('google ko-kr-x-ism-local')) {
              await _tts.setVoice({"name": voice["name"], "locale": voice["locale"]});
              foundSpecificFemale = true;
              break;
            }
          }
        }
        
        // If no specific female keyword found, at least set pitch high
        if (!foundSpecificFemale) {
          await _tts.setPitch(1.3);
        } else {
          await _tts.setPitch(1.1);
        }
      } else {
        await _tts.setPitch(1.3);
      }
    } else {
      await _tts.setPitch(1.0);
    }
  }

  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  Future<bool> initSpeech() async {
    return await _stt.initialize();
  }

  void startListening(Function(String) onResult) async {
    if (!_isListening) {
      _isListening = true;
      await _stt.listen(
        onResult: (result) {
          onResult(result.recognizedWords.toUpperCase());
        },
      );
    }
  }

  void stopListening() async {
    if (_isListening) {
      _isListening = false;
      await _stt.stop();
    }
  }

  bool get isListening => _isListening;
}
