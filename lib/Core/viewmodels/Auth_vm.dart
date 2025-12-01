import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:untitled/Core/constants/api_routes.dart';
import 'package:untitled/helpers/Http_helper.dart';
import 'package:untitled/helpers/exception_manager/dio_exception_handler.dart';
import 'package:untitled/helpers/local_storage_helper.dart';

import '../Services/api_service.dart';
import '../models/User.dart';

class AuthVM extends ChangeNotifier{


  LocalStorageHelper? storageHelper = LocalStorageHelper.getInstance;
  HttpHelper _httpHelper = HttpHelper.getInstance;

  bool _isAuthenticated = false;

  //bool checkAuth() => _isAuthenticated;
  AuthVM() {
    // Initialize and check auth status when created
    _initialize();
  }

  Future<void> _initialize() async {
    _isAuthenticated = checkAuth();
    notifyListeners();
  }

  bool checkAuth() {
    try {
      dynamic token = storageHelper?.readKey( key: "token");
      bool isAuthenticated = token != null && token.toString().isNotEmpty;
      print("🔐 Auth status: $isAuthenticated");
      return isAuthenticated;
    } catch (e) {
      return false;
    }
  }

  User? _currentUser;
  String? _token;

  //bool checkAuth() => _isAuthenticated;
  User? get currentUser => _currentUser;
  String? get token => _token;

  // Register with API
  Future<dynamic> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phone,
    required String gender,
    required String city,
    required String birthdate,
    required String? avatarPath,
  }) async {
    try {
      print("🔄 Sending registration data to API...");

      // ✅ Map city name to city_id
      String cityId = _getCityId(city);

      // ✅ Create FormData properly with the actual image file
      FormData formData = FormData.fromMap({
        "name": "$firstName $lastName".trim(),
        "email": email.trim(),
        "password": password,
        "password_confirmation": passwordConfirmation,
        "phone": phone,
        "gender": gender,
        "city_id": cityId,
        "birthdate": birthdate,
        "device_name": "flutter_app",
        "role": "super_admin",
        // ✅ Use the actual image file instead of null
        "avatar": avatarPath != null && avatarPath.isNotEmpty
            ? await MultipartFile.fromFile(
          avatarPath,
          filename: 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg',
        )
            : await _createEmptyAvatar(), // Fallback if no image
      });

      print("📝 Data fields: ${formData.fields}");
      if (avatarPath != null) {
        print("📸 Avatar file included: $avatarPath");
      }

      Dio dio = Dio(BaseOptions(
        baseUrl: 'https://yemensooq.dev-options.com',
        headers: {
          'Content-Type': 'multipart/form-data',
          'Accept': 'application/json',
        },
        validateStatus: (status) => status! < 500,
      ));

      Response<dynamic> response = await dio.post(
        '/api/auth/register',
        data: formData, // Use FormData directly, not FormData.fromMap(registerData)
      );

      print("📥 Response status: ${response.statusCode}");
      print("📥 Response data: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        String? token;

        if (response.data?['token'] != null) {
          token = response.data!['token'].toString();
        } else if (response.data?['data']?['token'] != null) {
          token = response.data!['data']['token'].toString();
        }

        if (token != null && token.isNotEmpty) {
          await storageHelper?.writeKey(key: "token", value: token);
          _isAuthenticated = true;
          notifyListeners();
          print("✅ Registration successful - token saved");
          return true;
        } else {
          return "Registration successful but no token received";
        }
      } else if (response.statusCode == 422) {
        String errorMessage = response.data?['message'] ?? "Validation error. Please check your input.";
        print("❌ Validation error: $errorMessage");
        return errorMessage;
      } else {
        String errorMessage = response.data?['message'] ?? "Registration failed with status: ${response.statusCode}";
        print("❌ Registration failed: $errorMessage");
        return errorMessage;
      }

    } on DioException catch(e) {
      print("💥 Dio Error: ${e.message}");
      print("💥 Response: ${e.response?.data}");

      if (e.response?.statusCode == 422) {
        String errorMessage = e.response?.data?['message'] ?? "Validation error";
        return errorMessage;
      }

      return "Network error: ${e.message}";
    } catch (e) {
      print("❌ General error: $e");
      return "Registration failed: ${e.toString()}";
    }
  }

// ✅ Add this method to create a default empty avatar if needed
  Future<MultipartFile> _createEmptyAvatar() async {
    // Create a simple transparent 1x1 pixel PNG image in memory
    final pngBytes = Uint8List.fromList([
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
      0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
      0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
      0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x60, 0x00, 0x00, 0x00,
      0x02, 0x00, 0x01, 0xE5, 0x27, 0xDE, 0x7C, 0x00, 0x00, 0x00, 0x00, 0x49,
      0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82
    ]);

    return MultipartFile.fromBytes(pngBytes, filename: 'default_avatar.png');
  }

// ✅ Add this method to map city names to city IDs
  String _getCityId(String cityName) {
    Map<String, String> cityMap = {
      "sanaa": "1",
      "aden": "2",
      "taiz": "3",
      "hodeidah": "4",
      "ibb": "5",
      "dhamar": "6",
      "amran": "7",
      "hajjah": "8",
      "saada": "9",
      "mahwit": "10",
      "al jawf": "11",
      "marib": "12",
      "al mahrah": "13",
      "hadramout": "14",
      "shabwa": "15",
      "lahj": "16",
      "a byan": "17",
      "al dhale": "18",
      "raymah": "19",
      "socotra": "20",
    };

    String cityId = cityMap[cityName.toLowerCase()] ?? "1"; // Default to Sanaa
    print("🏙️ City mapping: '$cityName' -> '$cityId'");
    return cityId;
  }

  Logout() async{

    try {
      print("🚪 Logging out...");

      // Clear token from storage
      await storageHelper?.removeKey( key: "token");

    // Update state
    _isAuthenticated = false;
    notifyListeners();

    print("✅ Logout successful");
    } catch (e) {
    print("❌ Logout error: $e");
    }
  }


/*
 Future<dynamic> login({required String email, required String password}) async{
   try {
     _isAuthenticated = true;
     notifyListeners();
     FormData logininfo = FormData.fromMap({
       "email": email,
       "password" : password
     });
     Response<dynamic> res = await _httpHelper.postRequest(url: ApiRoutes.LOGIN, data: logininfo);

     // ✅ SAFE: Add type checking
     if (res.data == null) {
       return "No response received";
     }

     if (res.data is! Map || res.data["data"] is! Map) {
       return "Invalid response format";
     }
     print("Full response: ${res.data}");
     print("Response type: ${res.data.runtimeType}");
     print("Data field type: ${res.data["data"]?.runtimeType}");
     print("Data field value: ${res.data["data"]}");
     Map<String, dynamic> info = res.data["data"];

     // ✅ SAFE: Check if token exists
     if (info["token"] == null) {
       return "No authentication token received";
     }

     String token = info["token"].toString();
     await storageHelper?.writeKey(key: "token", value: token);
     return token;
   } on DioException catch(e){
     DioExceptionHandler exceptionHandler = DioExceptionHandler();
     return exceptionHandler.handle(e);
   }
  catch (e){
     print("*Error" + e.toString());
    if(e is DioException){

      DioExceptionHandler exceptionHandler = DioExceptionHandler();
      return exceptionHandler.handle(e);
    }else{
      return "Error";
    }
  }
  }

  */
  Future<dynamic> login({required String email, required String password}) async {
    try {
      _isAuthenticated = true;
      notifyListeners();

      print("🔗 Login URL: https://yemensooq.dev-options.com/api/auth/login");
      print("📧 Email being sent: $email");
      print("🔐 Password length: ${password.length}");

      // Try different data formats
      Map<String, dynamic> loginData = {
        "email": email.trim(),
        "password": password
      };

      Dio dio = Dio();

      // Try with FormData instead of JSON
      FormData formData = FormData.fromMap({
        "email": email.trim(),
        "password": password,
      });

      Response<dynamic> response = await dio.post(
        'https://yemensooq.dev-options.com/api/auth/login',
        data: formData, // Using FormData instead of JSON
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data', // or 'application/x-www-form-urlencoded'
            'Accept': 'application/json',
          },
          validateStatus: (status) => status! < 500,
        ),
      );

      print("📥 Response status: ${response.statusCode}");
      print("📥 Response data: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Handle successful login
        if (response.data?['token'] != null) {
          String token = response.data!['token'].toString();
          await storageHelper?.writeKey(key: "token", value: token);
          return true;
        } else if (response.data?['data']?['token'] != null) {
          String token = response.data!['data']['token'].toString();
          await storageHelper?.writeKey(key: "token", value: token);
          return true;
        } else {
          return "Login successful but no token received";
        }
      } else if (response.statusCode == 422) {
        return response.data?['message'] ?? "Validation error. Please check your input.";
      } else {
        return "Login failed with status: ${response.statusCode}";
      }

    } on DioException catch(e) {
      print("❌ Dio Error: ${e.response?.data}");
      return e.response?.data?['message'] ?? "Login failed. Please try again.";
    } catch (e) {
      print("❌ General Error: $e");
      return "An unexpected error occurred.";
    } finally {
      _isAuthenticated = false;
      notifyListeners();
    }
  }

 // register(){}

/*  Future<String> resetPassword(String email) async {
    try {

      Dio dio = Dio();
      final  Response<dynamic> response = await dio.post(
          'https://yemensooq.dev-options.com/api/auth/forgot-password',
      );


      if (response.statusCode == 200) {
        return 'success';
      } else {
        return 'Failed to send reset email. Please try again.';
      }
    } catch (e) {
      return 'Network error. Please check your connection.';
    }
  }*/
  Future<String> resetPassword(String email) async {
    print('📧 Sending reset request for: $email');

    try {
      Dio dio = Dio();

      // Add logging to see the actual request
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));

      final Response<dynamic> response = await dio.post(
        'https://yemensooq.dev-options.com/api/auth/forgot-password',
        data: {
          'email': email, // NOT "\"$email\""
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      print('📊 Response Status: ${response.statusCode}');
      print('📦 Response Data: ${response.data}');

      if (response.statusCode == 200) {
        // Check the actual response
        if (response.data is Map) {
          final data = response.data as Map<String, dynamic>;

          if (data.containsKey('message') &&
              data['message'].toString().toLowerCase().contains('sent')) {
            return 'success';
          }

          // If there's any success indicator
          if (data.containsKey('success') && data['success'] == true) {
            return 'success';
          }
        }
        return 'success'; // Assume success on 200
      } else {
        // Handle errors
        if (response.data is Map && response.data.containsKey('message')) {
          return response.data['message'].toString();
        }
        return 'Failed with status ${response.statusCode}';
      }
    } on DioException catch (e) {
      print('❌ Dio Error: ${e.message}');

      if (e.response != null) {
        print('📊 Error Status: ${e.response!.statusCode}');
        print('📦 Error Data: ${e.response!.data}');

        if (e.response!.data is Map && e.response!.data.containsKey('message')) {
          return e.response!.data['message'].toString();
        }
      }

      return 'Network error: ${e.message}';
    } catch (e) {
      print('💥 Unexpected error: $e');
      return 'An unexpected error occurred';
    }
  }
/*  Future<String?> resetPassword(String email) async {
    try {
      Dio dio = Dio();
      final Response<dynamic> response = await dio.post(
        'https://yemensooq.dev-options.com/api/auth/forgot-password',
        data: FormData.fromMap({
          'email': email,
        }),
        options: Options(
          headers: {
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return 'success';
      } else {
        return response.data['message']?.toString() ??
            'Failed to send reset email. Please try again.';
      }
    } on DioException catch (e) {
      // ... same error handling as above ...
    }
  }*/
  // Add this method to your AuthVM class
  Future<String> submitResetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      Dio dio = Dio();

      final response = await dio.post(
        'https://yemensooq.dev-options.com/api/auth/reset-password',
        data: {
          'email': email,
          'token': token,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

   //   final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return 'success';
      } else{
        return 'Error';

    }} catch (e) {
      return 'Network error. Please check your connection.';
    }
  }
}