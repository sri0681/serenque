import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../sound_service.dart';
import 'auth_screen.dart';
import 'package:audioplayers/audioplayers.dart';

class SoundScreen extends StatefulWidget {
  @override
  _SoundScreenState createState() => _SoundScreenState();
}

class _SoundScreenState extends State<SoundScreen> {
  final SoundService soundService = SoundService();
  Map<String, dynamic>? sounds;
  bool loading = true;

  String? currentlyPlaying;

  @override
  void initState() {
    super.initState();
    loadSounds();

    // Listen to player state changes to update UI
    soundService.audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      setState(() {}); // rebuild UI when play state changes
    });
  }

  void loadSounds() async {
    setState(() => loading = true);
    try {
      final data = await soundService.fetchSounds();
      setState(() {
        sounds = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error loading sounds")));
    }
  }

  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('loggedIn', false);
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => AuthScreen()));
  }

  void togglePlay(String url) async {
    await soundService.playSound(url);

    setState(() {
      if (currentlyPlaying == url &&
          soundService.audioPlayer.state != PlayerState.playing) {
        currentlyPlaying = null;
      } else {
        currentlyPlaying = url;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Focus & Meditation Sounds"),
        actions: [
          IconButton(onPressed: loadSounds, icon: Icon(Icons.refresh)),
          IconButton(onPressed: logout, icon: Icon(Icons.logout)),
        ],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                buildCategory("Focus", sounds?["focus"] ?? []),
                buildCategory("Meditation", sounds?["meditation"] ?? []),
              ],
            ),
    );
  }

  Widget buildCategory(String title, List<dynamic> soundList) {
    return ExpansionTile(
      title: Text(title,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      children: soundList.map((sound) {
        bool isPlaying = currentlyPlaying == sound["url"] &&
            soundService.audioPlayer.state == PlayerState.playing;

        return ListTile(
          title: Text(sound["name"]),
          trailing: IconButton(
            icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle),
            color: isPlaying ? Colors.green : Colors.blue,
            iconSize: 36,
            onPressed: () => togglePlay(sound["url"]),
          ),
        );
      }).toList(),
    );
  }
}
