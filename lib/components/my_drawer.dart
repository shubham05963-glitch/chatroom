import 'package:flutter/material.dart';

import '../pages/settings_page.dart';
import '../services/auth/auth_service.dart';

class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  void logout() {
    final _auth = AuthService();
    _auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                DrawerHeader(
                  // Setting border to null is more effective than BorderSide.none
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.transparent, width: 0),
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.message,
                      size: 60,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                ListTile(
                    title: Padding(
                      padding: const EdgeInsets.only(left: 30.0),
                      child: Text("H O M E"),
                    ),
                    leading: Icon(Icons.home),
                    onTap: () => Navigator.pop(context)
                ),
                ListTile(
                    title: Padding(
                      padding: const EdgeInsets.only(left: 30.0),
                      child: Text("S E T T I N G S"),
                    ),
                    leading: Icon(Icons.settings),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context, MaterialPageRoute(
                          builder: (context) => SettingsPage()
                      )
                      );
                    }
                ),
              ],
            ),
            ListTile(
                title: Padding(
                  padding: const EdgeInsets.only(left: 30.0, bottom: 40.0),
                  child: Text("L O G O U T"),
                ),
                leading: Padding(
                  padding: const EdgeInsets.only(bottom: 45.0),
                  child: Icon(Icons.logout),
                ),
                onTap: () {
                  logout();
                  Navigator.pop(context);
                }
            ),
          ],
        ),
      ),
    );
  }
}