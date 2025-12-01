import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:untitled/Views/Screens/reset_password_screen.dart';

import '../../Core/viewmodels/Auth_vm.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  final AuthVM auth = AuthVM();
  bool _isLoading = false;
  bool _showManualOption = false; // New flag for manual option

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.brown),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text("forgot_password".tr(), style: TextStyle(color: Colors.brown)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 40),

              // Instruction text
              Text(
                "reset_password_instruction".tr(),
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),

              SizedBox(height: 30),

              // Email input
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "email_address".tr(),
                  hintText: "enter_your_email".tr(),
                  prefixIcon: Icon(Icons.email, color: Colors.brown),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.brown),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),

              SizedBox(height: 20),

              // Automatic reset button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _sendResetEmail,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                      : Text("send_reset_link".tr()),
                ),
              ),

              SizedBox(height: 15),

              // Divider with "or"
              Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Text("or".tr()),
                  ),
                  Expanded(child: Divider()),
                ],
              ),

              SizedBox(height: 15),

              // Manual reset option
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    final email = emailController.text.trim();
                    if (email.isEmpty || !email.contains('@')) {
                      _showError("Please enter a valid email first");
                      return;
                    }
                    _showManualResetDialog(email);
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.brown),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    "manual_reset_option".tr(),
                    style: TextStyle(color: Colors.brown),
                  ),
                ),
              ),

              SizedBox(height: 30),

              // Information card about the issue
              Card(
                color: Colors.orange[50],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info, color: Colors.orange),
                          SizedBox(width: 8),
                          Text(
                            "notice".tr(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[800],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        "email_service_notice".tr(),
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Support section
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "need_help".tr(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.brown,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "contact_support_instruction".tr(),
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        _copyToClipboard("support@yemensooq.com");
                      },
                      child: Row(
                        children: [
                          Icon(Icons.content_copy, size: 16, color: Colors.blue),
                          SizedBox(width: 5),
                          Text(
                            "support@yemensooq.com",
                            style: TextStyle(
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendResetEmail() async {
    final email = emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      _showError("Please enter a valid email address");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await auth.resetPassword(email);

      if (response.toLowerCase().contains('success') || response == 'success') {
        // Success - navigate to reset screen
        _navigateToResetScreen(email);
      } else if (response.toLowerCase().contains('unable to send')) {
        // Email service error - show manual option
        _showEmailErrorDialog(email);
      } else {
        _showError(response);
      }
    } catch (e) {
      _showError("An unexpected error occurred");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showManualResetDialog(String email) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("manual_reset".tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.vpn_key, size: 50, color: Colors.brown),
            SizedBox(height: 15),
            Text("manual_reset_instruction".tr()),
            SizedBox(height: 10),
            Text(
              email,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 15),
            Text(
              "contact_admin_token".tr(),
              style: TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("cancel".tr()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToResetScreen(email);
            },
            child: Text("enter_token".tr()),
          ),
        ],
      ),
    );
  }

  void _showEmailErrorDialog(String email) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text("email_service_error".tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 50, color: Colors.orange),
            SizedBox(height: 15),
            Text("email_service_temporarily_down".tr()),
            SizedBox(height: 10),
            Text(
              "use_manual_option".tr(),
              style: TextStyle(color: Colors.grey[700]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("cancel".tr()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showManualResetDialog(email);
            },
            child: Text("manual_reset".tr()),
          ),
        ],
      ),
    );
  }

  void _navigateToResetScreen(String email) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResetPasswordScreen(email: email),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _copyToClipboard(String text) {
    // Clipboard.setData(ClipboardData(text: text));
    _showError("Copied to clipboard: $text");
  }
}