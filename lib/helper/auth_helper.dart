import 'package:app/provider/auth_provider.dart';
import 'package:app/ui/screens/auth/login_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthHelper {
  /// Checks if user is logged in
  static bool isLoggedIn(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.getCustomerId() != null && authProvider.getToken() != null;
  }

  /// Shows login required dialog and navigates to login page if user is not logged in
  /// Returns true if user is logged in, false otherwise
  static bool requireLogin(BuildContext context, {String? message}) {
    if (isLoggedIn(context)) {
      return true;
    }

    _showLoginRequiredDialog(context, message: message);
    return false;
  }

  /// Shows a dialog indicating login is required
  static void _showLoginRequiredDialog(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Login Required'),
          content: Text(message ?? 'Please login to continue with this action.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE97216),
                foregroundColor: Colors.white,
              ),
              child: const Text('Login'),
            ),
          ],
        );
      },
    );
  }
}

