import 'package:flutter/material.dart';

enum RegisterStep { name, email, password }

// what was typed outlives the pages, so going back loses nothing
class AuthDraft {
  final loginEmail = TextEditingController();
  final loginPassword = TextEditingController();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  void dispose() {
    loginEmail.dispose();
    loginPassword.dispose();
    name.dispose();
    email.dispose();
    password.dispose();
  }
}
