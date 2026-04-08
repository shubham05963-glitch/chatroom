import 'package:flutter/material.dart';
import 'package:chartroom/components/my_textfield.dart';

import '../components/my_button.dart';
import '../services/auth/auth_service.dart';
// Make sure to import your AuthService
// import '../services/auth_service.dart';

class LoginPage extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final VoidCallback onTap;

  LoginPage({super.key, required this.onTap});

  // Added BuildContext as a parameter so showDialog works
  void login(BuildContext context) async {
    // Ensure AuthService is imported and initialized correctly
    final authServices = AuthService();

    try {
      await authServices.signInWithEmailAndPassword(
        emailController.text,
        passwordController.text,
      );
    } catch (e) {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(e.toString()),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.inversePrimary, // Changed to surface for better contrast
      body: Center(
        child: SingleChildScrollView( // Added to prevent overflow on small screens
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              const Icon(
                Icons.message,
                size: 60,
                color: Colors.grey,
              ),

              const SizedBox(height: 50),

              // Welcome message
              Text(
                "Welcome back, you've been missed!",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 25),

              // Email textfield
              MyTextfield(
                hintText: 'Email',
                obsecureText: false,
                controller: emailController,
              ),

              const SizedBox(height: 10),

              // Password textfield
              MyTextfield(
                hintText: 'Password',
                obsecureText: true,
                controller: passwordController,
              ),

              const SizedBox(height: 25),

              // Login button
              MyButton(
                text: "Log In",
                onTap: () => login(context),
              ),

              const SizedBox(height: 25),

              // Register now link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Not a member? ",
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                  GestureDetector(
                    onTap: onTap,
                    child: const Text(
                      "Register Now",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}