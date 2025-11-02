import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:untitled/Core/constants/api_routes.dart';

import '../../helpers/Http_helper.dart';
import '../models/product.dart';
import '../models/category.dart';

class ProductsVM extends ChangeNotifier {
  // Add these to your ProductsVM class

  List<Category> _categories = [];
  bool _isLoadingCategories = false;
  String? _categoriesError;

  List<Category> get categories => _categories;
  bool get isLoadingCategories => _isLoadingCategories;
  String? get categoriesError => _categoriesError;

  // Method to fetch categories from API
  Future<List<Category>> getCategories() async {
  if (_isLoadingCategories) {
  return _categories;
  }

  _isLoadingCategories = true;
  _categoriesError = null;
  notifyListeners();

  HttpHelper http = HttpHelper.getInstance;

  try {
  print("🔄 Fetching categories from API...");
  Response res = await http.getRequest(url: "https://yemensooq.dev-options.com/api/categories");

  print("📡 Categories API Status: ${res.statusCode}");
  print("📡 Categories API Response: ${res.data}");

  if (res.statusCode == 200) {
  // Check different possible response structures
  List<dynamic> apiCategories = [];

  if (res.data["data"] is List) {
  apiCategories = res.data["data"];
  } else if (res.data["categories"] is List) {
  apiCategories = res.data["categories"];
  } else if (res.data["items"] is List) {
  apiCategories = res.data["items"];
  } else if (res.data is List) {
  apiCategories = res.data;
  }

  print("📦 Found ${apiCategories.length} categories");

  _categories.clear();
  for (var categoryData in apiCategories) {
  try {
  Category category = Category.fromJson(categoryData);
  _categories.add(category);
  print("✅ Added category: ${category.name}");
  } catch (e) {
  print("❌ Error parsing category: $e");
  print("💥 Problematic category data: $categoryData");
  }
  }

  print("🎯 Total categories loaded: ${_categories.length}");
  } else {
  _categoriesError = "Failed to load categories: ${res.statusCode}";
  }
  } catch (e) {
  _categoriesError = "Error loading categories: $e";
  print("💥 Categories API error: $e");
  } finally {
  _isLoadingCategories = false;
  notifyListeners();
  }

  return _categories;
  }

  // Debug method to check API response
  Future<void> debugCategoriesAPI() async {
  HttpHelper http = HttpHelper.getInstance;
  try {
  print("🔍 Debugging categories API...");
  Response res = await http.getRequest(url: "https://yemensooq.dev-options.com/api/categories");

  print("📡 Categories API Status: ${res.statusCode}");
  print("📡 Categories API Response Type: ${res.data.runtimeType}");
  print("📡 Categories API Full Response: ${res.data}");

  if (res.data is Map) {
  print("🔑 Top-level keys: ${res.data.keys}");

  if (res.data.containsKey("data")) {
  print("📊 Data type: ${res.data["data"].runtimeType}");

  if (res.data["data"] is List) {
  List<dynamic> categoriesData = res.data["data"];
  print("📦 Number of categories: ${categoriesData.length}");

  if (categoriesData.isNotEmpty) {
  print("🎯 First category item: ${categoriesData[0]}");
  print("🔑 First category keys: ${categoriesData[0].keys}");
  }
  }
  }
  }
  } catch (e) {
  print("💥 Categories API debug error: $e");
  }
  }

  // ... your existing methods

  List<Product> _allProducts = [];
  bool _isLoading = false;
  String? _error;
  List<String> _ads = [];
  bool _isLoadingAds = false;

  List<String> get ads => _ads;
  bool get isLoadingAds => _isLoadingAds;
/*
  Future<void> getAds() async {
    _isLoadingAds = true;
    notifyListeners();

    try {
      // Use the API fetching method shown above
      //_ads = await fetchAdsFromAPI();
    } catch (e) {
      print("Error loading ads: $e");
      _ads = [];
    } finally {
      _isLoadingAds = false;
      notifyListeners();
    }
  }*/

  // Add this to your ProductsVM
  Future<void> debugAdsAPI() async {
    HttpHelper http = HttpHelper.getInstance;
    try {
      print("🔍 Debugging ads API...");
      Response res = await http.getRequest(url: "https://yemensooq.dev-options.com/api/ads");

      print("📡 Ads API Status Code: ${res.statusCode}");
      print("📡 Ads API Response Type: ${res.data.runtimeType}");
      print("📡 Ads API Full Response: ${res.data}");

      if (res.data is Map) {
        print("🔑 Top-level keys: ${res.data.keys}");

        if (res.data.containsKey("data")) {
          print("📊 Data type: ${res.data["data"].runtimeType}");

          if (res.data["data"] is List) {
            List<dynamic> adsData = res.data["data"];
            print("📦 Number of ads: ${adsData.length}");

            if (adsData.isNotEmpty) {
              print("🎯 First ad item: ${adsData[0]}");
              print("🔑 First ad keys: ${adsData[0].keys}");
            }
          }
        }
      }

    } catch (e) {
      print("💥 Ads API debug error: $e");
    }
  }
  List<Product> get allProducts => _allProducts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<List<Product>> getAllProducts() async {
    // Prevent multiple simultaneous calls
    if (_isLoading) {
      print("⏳ Already loading products, skipping...");
      return _allProducts;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    HttpHelper http = HttpHelper.getInstance;

    try {
      print("🔄 Fetching products from API...");

      Response res = await http.getRequest(url: ApiRoutes.PRODUCT_PAGE);

      print("📡 API Response Status: ${res.statusCode}");

      if (res.statusCode == 200) {
        // Check if the API call was successful
        if (res.data["code"] == 200 || res.data["code"] == "success") {

          if (res.data.containsKey("data") && res.data["data"] is List) {
            List<dynamic> apiProducts = res.data["data"];
            print("📦 Found ${apiProducts.length} products in 'data' key");

            _allProducts.clear();
            int successCount = 0;

            for (var item in apiProducts) {
              try {
                Product product = Product.fromMap(item);
                _allProducts.add(product);
                successCount++;
              } catch (e) {
                print("❌ Error processing product: $e");
                // Skip problematic products instead of adding fallback
              }
            }

            print("✅ Successfully loaded $successCount products");
          } else {
            _error = "No products data found in response";
            print("❌ $_error");
          }
        } else {
          _error = "API error: ${res.data["message"]}";
          print("❌ $_error");
        }
      } else {
        _error = "HTTP error: ${res.statusCode}";
        print("❌ $_error");
      }
    } catch (e) {
      _error = "Network error: $e";
      print("💥 $_error");
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return _allProducts;
  }


  /* Add this to your ProductsVM or similar ViewModel
  Future<List<String>> getAds() async {
    HttpHelper http = HttpHelper.getInstance;
    try {
      Response res = await http.getRequest(url: ApiRoutes.ADS);

      if (res.statusCode == 200) {
        // Adjust the data parsing based on your API response structure
        if (res.data["code"] == 200 || res.data["code"] == "success") {
          if (res.data.containsKey("data") && res.data["data"] is List) {
            List<dynamic> apiAds = res.data["data"];
            // Extract image URLs - adjust field names according to your API
            List<String> imageUrls = apiAds.map<String>((ad) => ad['image_url'] as String).toList();
            return imageUrls;
          }
        }
      }
      return []; // Return empty list if no data
    } catch (e) {
      print("💥 Error fetching ads: $e");
      return [];
    }
  }


  */
  //Add this to your ProductsVM or similar ViewModel
// Update your getAds method in ProductsVM
  Future<List<String>> getAds() async {
    HttpHelper http = HttpHelper.getInstance;
    try {
      print("🔄 Fetching ads from API...");
      Response res = await http.getRequest(url: "https://yemensooq.dev-options.com/api/ads");

      if (res.statusCode == 200) {
        print("✅ Ads API call successful");

        // Try different possible response structures
        List<dynamic> apiAds = [];

        // Structure 1: data contains ads array
        if (res.data["data"] is List) {
          apiAds = res.data["data"];
        }
        // Structure 2: ads is directly in response
        else if (res.data["ads"] is List) {
          apiAds = res.data["ads"];
        }
        // Structure 3: banners key
        else if (res.data["banners"] is List) {
          apiAds = res.data["banners"];
        }
        // Structure 4: slider key
        else if (res.data["slider"] is List) {
          apiAds = res.data["slider"];
        }

        print("📦 Found ${apiAds.length} ads in response");

        if (apiAds.isNotEmpty) {
          List<String> imageUrls = [];

          for (var ad in apiAds) {
            // Try different possible image field names
            String? imageUrl = ad["image"] ??
                ad["image_url"] ??
                ad["url"] ??
                ad["banner"] ??
                ad["banner_image"] ??
                ad["slider_image"] ??
                ad["photo"] ??
                ad["picture"];

            if (imageUrl != null && imageUrl is String && imageUrl.isNotEmpty) {
              // Make sure URL is absolute (add base URL if needed)
              if (!imageUrl.startsWith('http')) {
                imageUrl = 'https://yemensooq.dev-options.com/$imageUrl';
              }
              imageUrls.add(imageUrl);
              print("🖼️ Added ad image: $imageUrl");
            } else {
              print("❌ No valid image URL found in ad: $ad");
            }
          }

          print("✅ Successfully extracted ${imageUrls.length} ad images");
          return imageUrls;
        } else {
          print("❌ No ads found in response");
        }
      } else {
        print("❌ Ads API returned status: ${res.statusCode}");
      }

      return [];
    } catch (e) {
      print("💥 Error fetching ads: $e");
      return [];
    }
  }
  // Clear error method
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh products
  Future<void> refreshProducts() async {
    await getAllProducts();
  }

  List<Product> cartItems = [];

  void addToCart(Product p) {
    cartItems.add(p);
    notifyListeners();
  }

// ... other methods
}