class Product {
  late int id;
  late String title, description, thumbnail;
  List<String>? images;
  late double price;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.thumbnail,
    this.images
  });

  Product.fromMap(Map<String, dynamic> product) {
    print("🛠️ Creating Product from map, available keys: ${product.keys}");

    try {
      // Handle different possible ID fields
      id = product["id"] ?? product["ID"] ?? product["product_id"] ?? 0;

      // Handle different possible title fields
      title = product["title"] ?? product["name"] ?? product["product_name"] ?? "No Title";

      // Handle different possible description fields
      description = product["description"] ?? product["desc"] ?? product["product_description"] ?? "";

      // **FIXED: Handle price properly when it comes as String**
      dynamic priceValue = product["price"] ?? product["Price"] ?? product["product_price"] ?? 0.0;

      if (priceValue is String) {
        // Remove any currency symbols and trim whitespace
        String cleanedPrice = priceValue.replaceAll(RegExp(r'[^\d.]'), '').trim();
        price = double.tryParse(cleanedPrice) ?? 0.0;
        print("💰 Converted price from String '$priceValue' to double: $price");
      } else if (priceValue is int) {
        price = priceValue.toDouble();
        print("💰 Converted price from int to double: $price");
      } else if (priceValue is double) {
        price = priceValue;
        print("💰 Price is already double: $price");
      } else {
        price = 0.0;
        print("⚠️  Unknown price type: ${priceValue.runtimeType}");
      }

      // Handle different possible image fields
      thumbnail = product["thumbnail"] ??
          product["image"] ??
          product["Image"] ??
          product["image_url"] ??
          product["main_image"] ??
          product["featured_image"] ??
          "";

      // Handle images array
      if (product["images"] != null && product["images"] is List) {
        images = List<String>.from(product["images"]);
      } else if (product["gallery"] != null && product["gallery"] is List) {
        images = List<String>.from(product["gallery"]);
      } else if (product["product_images"] != null && product["product_images"] is List) {
        images = List<String>.from(product["product_images"]);
      } else if (product["additional_images"] != null && product["additional_images"] is List) {
        images = List<String>.from(product["additional_images"]);
      }

      print("✅ Created product: $title (ID: $id), Price: $price, Image: $thumbnail");
    } catch (e) {
      print("💥 Error creating product from map: $e");
      print("💥 Problematic data: $product");

      // Set default values to avoid crashes
      id = 0;
      title = "Error Loading Product";
      description = "";
      price = 0.0;
      thumbnail = "";
    }
  }

  // Add this method for debugging
  void printProductDetails() {
    print("""
    📦 Product Details:
    ID: $id
    Title: $title
    Price: $price (type: ${price.runtimeType})
    Description: ${description.length > 50 ? '${description.substring(0, 50)}...' : description}
    Thumbnail: $thumbnail
    Images: ${images?.length ?? 0}
    """);
  }
}