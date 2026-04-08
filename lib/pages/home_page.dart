import 'package:flutter/material.dart';
import 'package:chartroom/components/my_drawer.dart';
import 'package:chartroom/services/chat/chat_services.dart';
import 'package:chartroom/services/auth/auth_service.dart';
import '../components/user_tile.dart';
import 'chat_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ChatServices _chatServices = ChatServices();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
        title: const Text(
          "H O M E",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      drawer: const MyDrawer(),
      body: _buildUserList(),
    );
  }

  // Update your StreamBuilder in HomePage.dart
  Widget _buildUserList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _chatServices.getUserStream(),
      builder: (context, snapshot) {
        // 1. Check for Errors
        if (snapshot.hasError) {
          return Center(child: Text("Error loading users: ${snapshot.error}"));
        }

        // 2. While Waiting for Data
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 3. If Data exists but List is Empty
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text("No users found. Make sure users are in Firestore 'users' collection."),
          );
        }

        // 4. Data is ready
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            return _buildUserTile(snapshot.data![index]);
          },
        );
      },
    );
  }

  Widget _buildUserTile(Map<String, dynamic> userData) {
    final currentUser = _authService.getCurrentUser();

    if (userData["uid"] == currentUser?.uid) {
      return const SizedBox.shrink();
    }

    return UserTile(
      text: userData["name"] ?? userData["email"] ?? "User",
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatPage(
              receiverName: userData["name"] ?? userData["email"],
              reciverID: userData["uid"],
            ),
          ),
        );
      },
    );
  }
}

