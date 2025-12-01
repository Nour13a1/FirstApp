import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:untitled/Core/viewmodels/Auth_vm.dart';
import 'HomeScreen.dart';
import 'app_textformfield.dart';

class RegisterScreen extends StatefulWidget {
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Text Editing Controllers
  TextEditingController nameTXTController = TextEditingController();
  TextEditingController surnameTXTController = TextEditingController();
  TextEditingController emailTXTController = TextEditingController();
  TextEditingController passwordTXTController = TextEditingController();
  TextEditingController phoneTXTController = TextEditingController();
  TextEditingController confirmPasswordTXTController = TextEditingController();

  String? selectedGender = "female";
  bool isAccept = true;
  String? imagepath;
  String? selectedCity = "sanaa";
  String? countryCode = "+967";
  DateTime? selectedBirthdate;
  File? _selectedImage;
  bool _isLoading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Register').tr(),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Picker (Now Required)
                Center(
                  child: Column(
                    children: [
                      InkWell(
                        onTap: _showImageSourceDialog,
                        child: Container(
                          width: 120,
                          height: 120,
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(60),
                          ),
                          child: imagepath == null
                              ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, size: 30, color: Colors.grey),
                              SizedBox(height: 5),
                              Text("AddPhoto".tr(),
                                  style: TextStyle(fontSize: 12),
                                  textAlign: TextAlign.center),
                            ],
                          )
                              : ClipRRect(
                            borderRadius: BorderRadius.circular(55),
                            child: Image.file(File(imagepath!), fit: BoxFit.cover),
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      if (imagepath == null)
                        Text(
                          "PictureRequired".tr(),
                          style: TextStyle(fontSize: 12, color: Colors.red),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: 30),

                // Name and Surname Row
                Row(
                  children: [
                    Expanded(
                      child: AppTextformfield(
                        label: "FirstName".tr(),
                        controller: nameTXTController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your first name';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: AppTextformfield(
                        label: "LastName".tr(),
                        controller: surnameTXTController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your last name';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),

                // Email
                AppTextformfield(
                  label: "Email".tr(),
                  controller: emailTXTController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),

                // Password
                AppTextformfield(
                  label: "Password".tr(),
                  hint: 'Enter your password',
                  ispassword: true,
                  controller: passwordTXTController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),

                // Confirm Password
                AppTextformfield(
                  label: "confirmPassword".tr(),
                  hint: 'Confirm your password',
                  ispassword: true,
                  controller: confirmPasswordTXTController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != passwordTXTController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),

                // Phone with Country Code
                Row(
                  children: [
                    Container(
                      width: 100,
                      child: DropdownButtonFormField(
                        value: countryCode,
                        items: [
                          DropdownMenuItem(value: "+967", child: Text("+967")),
                          DropdownMenuItem(value: "+966", child: Text("+966")),
                          DropdownMenuItem(value: "+971", child: Text("+971")),
                        ],
                        onChanged: (x) {
                          setState(() {
                            countryCode = x;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: "Code".tr(),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: AppTextformfield(
                        label: "PhoneNumber".tr(),
                        controller: phoneTXTController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your phone number';
                          }
                          if (value.length < 7) {
                            return 'Please enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),

                // Gender
                Text(
                  "Gender".tr(),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Radio(
                        value: "male",
                        groupValue: selectedGender,
                        onChanged: (x) {
                          setState(() {
                            selectedGender = x;
                          });
                        }
                    ),
                    Text("Male").tr(),
                    SizedBox(width: 20),
                    Radio(
                        value: "female",
                        groupValue: selectedGender,
                        onChanged: (x) {
                          setState(() {
                            selectedGender = x;
                          });
                        }
                    ),
                    Text("Female").tr(),
                  ],
                ),
                SizedBox(height: 20),

                // Birthdate (Optional)
                Container(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectBirthdate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[200],
                      foregroundColor: Colors.black,
                    ),
                    child: Text(
                        selectedBirthdate == null
                            ? "SelectBirthday".tr()
                            : "Birthdate: ${selectedBirthdate!.toLocal().toString().split(' ')[0]}"
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // City Dropdown
                DropdownButtonFormField(
                  hint: Text("SelectYourCity").tr(),
                  isExpanded: true,
                  value: selectedCity,
                  items: [
                    DropdownMenuItem(value: "sanaa", child: Text("Sana'a").tr()),
                    DropdownMenuItem(value: "aden", child: Text("Aden").tr()),
                    DropdownMenuItem(value: "taiz", child: Text("Taiz").tr()),
                    DropdownMenuItem(value: "hodeidah", child: Text("Hodeidah").tr()),
                    DropdownMenuItem(value: "ibb", child: Text("Ibb").tr()),
                    DropdownMenuItem(value: "hadramout", child: Text("Hadramout").tr()),
                  ],
                  onChanged: (x) {
                    setState(() {
                      selectedCity = x;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select your city';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),

                // Terms and Conditions
                Row(
                  children: [
                    Checkbox(
                      value: isAccept,
                      onChanged: (x) {
                        setState(() {
                          isAccept = x!;
                        });
                      },
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          _showTermsDialog();
                        },
                        child: Text(
                          "IAcceptTheTermsAndConditions".tr(),
                          style: TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30),

                // Register Button
                _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : Container(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isAccept ? _register : null,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      backgroundColor: Colors.brown,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      "CreateAccount".tr(),
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),

                SizedBox(height: 20),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text("AlreadyhaveAccountLogin").tr(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectBirthdate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        selectedBirthdate = picked;
      });
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: Duration(seconds: 4),
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_camera),
                title: Text('TakePhoto').tr(),
                onTap: () {
                  Navigator.pop(context);
                  _getImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('ChoosefromGallery').tr(),
                onTap: () {
                  Navigator.pop(context);
                  _getImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Terms and Conditions"),
        content: SingleChildScrollView(
          child: Text(
            "By creating an account, you agree to our Terms of Service and Privacy Policy. "
                "You are responsible for maintaining the confidentiality of your account and password."
                "\n\n• You must be at least 13 years old to use this service"
                "\n• You are responsible for all activities under your account"
                "\n• You must not use the service for illegal purposes"
                "\n• We reserve the right to modify these terms at any time",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("I Understand"),
          ),
        ],
      ),
    );
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedImage = await picker.pickImage(
        source: source,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 80,
      );

      if (pickedImage != null) {
        setState(() {
          imagepath = pickedImage.path;
          _selectedImage = File(pickedImage.path);
        });
        print("📸 Image selected: ${pickedImage.path}");
      }
    } catch (e) {
      print('Error picking image: $e');
      _showMessage('Error picking image: $e', isError: true);
    }
  }

  Future<void> _register() async {
    // Validate image is selected
    if (imagepath == null) {
      _showMessage('Please select a profile picture', isError: true);
      return;
    }

    if (_formKey.currentState!.validate() && isAccept) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Format birthdate
        String formattedBirthdate = "";
        if (selectedBirthdate != null) {
          formattedBirthdate = "${selectedBirthdate!.year}-${selectedBirthdate!.month.toString().padLeft(2, '0')}-${selectedBirthdate!.day.toString().padLeft(2, '0')}";
        }

        print("📝 Final registration data being prepared...");
        print("📸 Avatar path: $imagepath");

        // Call API through AuthVM with ACTUAL form data including avatar
        final authVM = Provider.of<AuthVM>(context, listen: false);
        final result = await authVM.register(
          firstName: nameTXTController.text.trim(),
          lastName: surnameTXTController.text.trim(),
          email: emailTXTController.text.trim().toLowerCase(),
          password: passwordTXTController.text,
          passwordConfirmation: confirmPasswordTXTController.text,
          phone: '$countryCode${phoneTXTController.text.trim()}',
          gender: selectedGender ?? 'male',
          city: selectedCity ?? 'sanaa',
          birthdate: formattedBirthdate,
          avatarPath: imagepath, // ✅ Pass the actual image path
        );

        setState(() {
          _isLoading = false;
        });

        // Handle the result
        if (result == true) {
          _showMessage('Registration successful!', isError: false);

          // Navigate to home screen after successful registration
          Future.delayed(Duration(seconds: 2), () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => HomeScreen()),
                  (route) => false,
            );
          });
        } else if (result is String) {
          _showMessage(result, isError: true);
        } else {
          _showMessage('Registration failed: Unknown error', isError: true);
        }

      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        print("❌ Registration error: $e");
        _showMessage('Registration failed: $e', isError: true);
      }
    } else if (!isAccept) {
      _showMessage('Please accept terms and conditions', isError: true);
    }
  }

  @override
  void dispose() {
    nameTXTController.dispose();
    surnameTXTController.dispose();
    emailTXTController.dispose();
    passwordTXTController.dispose();
    confirmPasswordTXTController.dispose();
    phoneTXTController.dispose();
    super.dispose();
  }
}