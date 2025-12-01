import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:untitled/Core/viewmodels/Auth_vm.dart';
import 'package:untitled/Views/Screens/HomeScreen.dart';
import 'RegisterScreen.dart';
import 'app_textformfield.dart';
import 'forget_password_screen.dart';

class LoginScreen extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthVM auth = AuthVM();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.brown),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text("login".tr(), style: TextStyle(color: Colors.brown)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Welcome text
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: 40, bottom: 20),
              child: Text(
                "welcome_back".tr(),
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),

            SizedBox(height: 20),

            // Form
            Container(
              margin: EdgeInsets.all(20),
              child: Form(
                child: Column(
                  children: [
                    AppTextformfield(
                      label: "Email".tr(),
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: 20),
                    AppTextformfield(
                      label: "Password".tr(),
                      hint: 'your password',
                      ispassword: true,
                      controller: passwordController,


                    ),

                    SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          // TODO: Navigate to forget password screen
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ForgotPasswordScreen()));

                        },
                        child: Text(
                          "forgot_password".tr(),
                          style: TextStyle(
                            color: Colors.brown,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      width: 100,
                      child: ElevatedButton(
                        onPressed: () async {
                          // Validate inputs
                          if (emailController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Please enter your email"))
                            );
                            return;
                          }

                          if (passwordController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Please enter your password"))
                            );
                            return;
                          }

                          // Show loading
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => Center(child: CircularProgressIndicator()),
                          );

                          try {
                            dynamic response = await auth.login(
                              email: emailController.text.trim(),
                              password: passwordController.text,
                            );

                            Navigator.of(context).pop(); // Hide loading

                            if (response is String) {
                              // Show error message
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(response),
                                    backgroundColor: Colors.red,
                                    duration: Duration(seconds: 3),
                                  )
                              );
                            } else {
                              // Login successful
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Login successful!"),
                                    backgroundColor: Colors.green,
                                  )
                              );
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (context) => HomeScreen()),
                                    (route) => false,
                              );
                            }
                          } catch (e) {
                            Navigator.of(context).pop(); // Hide loading
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Network error. Please try again."),
                                  backgroundColor: Colors.red,
                                )
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 15),
                          backgroundColor: Colors.brown,
                          foregroundColor: Colors.white,
                        ),
                        child: Text("login".tr()),
                      ),
                    ),
                  ],
                ),
              ),
            ),


            Container(
              margin: EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("DontHaveAccount").tr(),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => RegisterScreen()),
                      );
                    },
                    child: Text(
                      'Register'.tr(),
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
