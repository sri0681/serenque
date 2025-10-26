import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class SoundService {
  final String baseUrl = "http://localhost:3000"; // or your PC IP for mobile
  AudioPlayer audioPlayer = AudioPlayer();
  String? currentUrl;

  // --------------------
  // Audio Methods
  // --------------------
  Future<void> playSound(String url) async {
    if (currentUrl != url) {
      await audioPlayer.stop();
      await audioPlayer.play(UrlSource(url));
      currentUrl = url;
    } else {
      final state = audioPlayer.state;
      if (state == PlayerState.playing) {
        await audioPlayer.pause();
      } else {
        await audioPlayer.resume();
      }
    }
  }

  Future<Map<String, dynamic>> fetchSounds() async {
    final response = await http.get(Uri.parse('$baseUrl/sounds'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load sounds');
    }
  }

  // --------------------
  // Auth Methods
  // --------------------
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> signup(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    return jsonDecode(response.body);
  }
}
