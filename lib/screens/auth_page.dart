import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({Key? key, required this.title, required this.onAccountCreated}) : super(key: key);

  final String title;
  final Function(String) onAccountCreated;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                maxLength: 20,
              ),
              const SizedBox(height: 16.0),
              TextField(
                controller: _codeController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Code',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                maxLength: 4,
              ),
              const SizedBox(height: 16.0),
              SizedBox(
                width: double.infinity,
                height: 50.0,
                child: ElevatedButton(
                  onPressed: () async {
                    String name = _nameController.text;
                    String code = _codeController.text;

                    if (name.length < 4) {
                      showWarning(context, "Invalid Name", "Name has to be at least 4 characters.");
                      return;
                    }

                    if (code.length != 4) {
                      showWarning(context, "Invalid Code", "Code has to have 4 digits.");
                      return;
                    }

                    String hashedCode = sha256.convert(utf8.encode(code)).toString();
                    SharedPreferences prefs = await SharedPreferences.getInstance();
                    await prefs.setString("code", hashedCode);
                    await prefs.setString("name", name);
                    var isOpen = Hive.isBoxOpen("accountCash");
                    print("BOX OPEN $isOpen");
                    var box = Hive.box<double>("accountCash");
                    await box.put("value", 100000.0);
                    if (context.mounted) showWarning(context, "Success!", 'Account Created');
                    widget.onAccountCreated(name);
                  },
                  child: const Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 18.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showWarning(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }
}
