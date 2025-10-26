import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sound_screen.dart';
import '../sound_service.dart';

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final SoundService soundService = SoundService();
  bool loading = false;

  void toggleMode() {
    setState(() {
      isLogin = !isLogin;
    });
  }

  void submit() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Enter username and password")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      Map<String, dynamic> res;
      if (isLogin) {
        res = await soundService.login(usernameController.text, passwordController.text);
      } else {
        res = await soundService.signup(usernameController.text, passwordController.text);
      }

      setState(() => loading = false);

      if (res.containsKey('error')) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['error'])));
      } else {
        // Save login state
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('loggedIn', true);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => SoundScreen()),
        );
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Server error")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isLogin ? "Login" : "Signup")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: usernameController,
              decoration: InputDecoration(labelText: "Username"),
            ),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),
            loading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: submit,
                    child: Text(isLogin ? "Login" : "Signup"),
                  ),
            TextButton(
              onPressed: toggleMode,
              child: Text(isLogin
                  ? "Don't have an account? Signup"
                  : "Already have an account? Login"),
            )
          ],
        ),
      ),
    );
  }
}
