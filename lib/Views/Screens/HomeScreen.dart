import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:untitled/Core/models/product.dart';
import 'package:untitled/Core/viewmodels/Auth_vm.dart';
import 'package:untitled/Views/Screens/add_product_screen.dart';
import 'package:untitled/Views/Screens/map_screen.dart';
import 'package:untitled/Views/Screens/product_details.dart';
import 'package:untitled/Views/Screens/settings_screen.dart';

import '../../Core/models/category.dart';
import '../../Core/viewmodels/cart_vm.dart';
import '../../Core/viewmodels/products_vm.dart';
import 'Login_screen.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isFavorite = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Debug categories API first
      Provider.of<ProductsVM>(context, listen: false).debugCategoriesAPI();
      // Then load categories
      Provider.of<ProductsVM>(context, listen: false).getCategories();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "app_title".tr(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        foregroundColor: Colors.brown,
        backgroundColor: Colors.white,
        actions: [
          Consumer<CartVM>(
            builder: (context, cartVM, child) {
              return Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CartScreen()),
                      );
                    },
                    icon: Icon(Icons.shopping_cart),
                  ),
                  if (cartVM.totalItems > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${cartVM.totalItems}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          Consumer<AuthVM>(
            builder: (context, authVM, child) {
              print("🔄 Auth Consumer rebuilding - isAuthenticated: ${authVM.checkAuth()}");
              return authVM.checkAuth()
                  ? IconButton(
                  onPressed: () {
                    _handleLogout(context, authVM);
                  },
                  icon: Icon(Icons.logout))
                  : IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginScreen()),
                    );
                  },
                  icon: Icon(Icons.login));
            },
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsScreen()),
              );
            },
            icon: Icon(Icons.settings),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Column(
        children: [
          _buildWelcomeHeader(),
          _buildCarouselSlider(),
          _buildCategories(),
          Expanded(
            child: Consumer<ProductsVM>(
              builder: (context, productsVM, child) {
                return _buildProductsContent(productsVM);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to Add Product Screen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddProductScreen()),
          );
        },
        child: Icon(Icons.add), // Basic add icon
        tooltip: 'Add Product',
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }
/*
  void _handleLogout(BuildContext context, AuthVM authVM) {
    authVM.Logout();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('logged_out'.tr())),
    );
    Provider.of<AuthVM>(context, listen: false);
  }
*/

  void _handleLogout(BuildContext context, AuthVM authVM) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Logout"),
        content: Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              await authVM.Logout();
              // Optional: Navigate to login screen or home
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
                    (route) => false,
              );
            },
            child: Text("Logout"),
          ),
        ],
      ),
    );
  }
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            height: 200,
            padding: EdgeInsets.only(top: 70),
            decoration: BoxDecoration(
              color: Colors.brown,
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(50),
              ),
            ),
            child: Consumer<AuthVM>(
              builder: (context, authVM, child) {
                return ListTile(
                  title: Text(
                    authVM.checkAuth() ? "hello_user".tr() : "hello_guest".tr(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Text(
                    authVM.checkAuth() ? "welcome_back".tr() : "please_login".tr(),
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                  leading: CircleAvatar(
                    backgroundImage: AssetImage("assets/favpng.png"),
                    radius: 30,
                  ),
                );
              },
            ),
          ),
          ListTile(
            title: Text("home".tr()),
            leading: Icon(Icons.home, color: Colors.brown),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: Consumer<CartVM>(
              builder: (context, cartVM, child) {
                return Row(
                  children: [
                    Text("my_cart".tr()),
                    if (cartVM.totalItems > 0) ...[
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${cartVM.totalItems}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ]
                  ],
                );
              },
            ),
            leading: Icon(Icons.shopping_cart, color: Colors.brown),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CartScreen()),
              );
            },
          ),
          ListTile(
            title: Text("favorites".tr()),
            leading: Icon(Icons.favorite, color: Colors.brown),
            onTap: () {
              // Navigate to favorites
            },
          ),
          ListTile(
            title: Text("profile".tr()),
            leading: Icon(Icons.person, color: Colors.brown),
            onTap: () {
              // Navigate to profile
            },
          ),
          ListTile(
            title: Text("location".tr()),
            leading: Icon(Icons.location_on_sharp, color: Colors.brown),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MapScreen()),
              );
            },
          ),
          Consumer<AuthVM>(
            builder: (context, authVM, child) {
              return authVM.checkAuth()
                  ? ListTile(
                title: Text("logout".tr()),
                leading: Icon(Icons.logout, color: Colors.red),
                onTap: () {
                  _handleLogout(context, authVM);
                  Navigator.pop(context);
                },
              )
                  : ListTile(
                title: Text("login".tr()),
                leading: Icon(Icons.login, color: Colors.brown),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginScreen()),
                  );
                },
              );
            },
          ),
          Expanded(child: SizedBox()),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Container(
      height: 90,
      padding: EdgeInsets.all(10),
      margin: EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(
          "welcome".tr(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        subtitle: Text(
          "discover_products".tr(),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: CircleAvatar(
          backgroundImage: AssetImage("assets/favpng.png"),
          radius: 25,
        ),
        trailing: Icon(Icons.notifications, color: Colors.white),
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.grey,
            width: 1.0,
          ),
          bottom: BorderSide(
            color: Colors.grey,
            width: 0.5,
          ),
        ),
        color: Colors.brown,
      ),
    );
  }

  Widget _buildCarouselSlider() {
    return FutureBuilder<List<String>>(
      future: Provider.of<ProductsVM>(context, listen: false).getAds(),
      builder: (context, snapshot) {
        // Show loading while fetching data
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              color: Colors.grey[200],
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 10),
                  Text("Loading ads..."),
                ],
              ),
            ),
          );
        }

        // Handle errors or no data
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          print("❌ Carousel error - Has error: ${snapshot.hasError}, Has data: ${snapshot.hasData}, Data length: ${snapshot.data?.length ?? 0}");

          // Fallback to local assets or show message
          return _buildFallbackCarousel();
        }

        // Build carousel with API data
        return CarouselSlider(
          options: CarouselOptions(
            height: 150.0,
            autoPlay: true,
            autoPlayInterval: Duration(seconds: 3),
            autoPlayAnimationDuration: Duration(milliseconds: 800),
            viewportFraction: 0.9,
            enlargeCenterPage: true,
          ),
          items: snapshot.data!.map((imageUrl) {
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 5.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                image: DecorationImage(
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

// Fallback carousel using local assets
  Widget _buildFallbackCarousel() {
    return CarouselSlider(
      options: CarouselOptions(
        height: 150.0,
        autoPlay: true,
        autoPlayInterval: Duration(seconds: 3),
        autoPlayAnimationDuration: Duration(milliseconds: 800),
      ),
      items: ["s1", "s2", "s3"].map((i) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 5.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            image: DecorationImage(
              image: AssetImage("assets/$i.png"),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
          /*  child: Text(
             // "Featured Products",
              *//*style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    blurRadius: 10,
                    color: Colors.black,
                    offset: Offset(2, 2),
                  ),
                ],
              ),*//*
            ),*/
          ),
        );
      }).toList(),
    );
  }
  /*
  Widget _buildCategories() {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey,
            width: 0.5,
          ),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildCategoryItem("category1".tr()),
          _buildCategoryItem("category2".tr()),
          _buildCategoryItem("category3".tr()),
          _buildCategoryItem("category4".tr()),
          _buildCategoryItem("category5".tr()),
          _buildCategoryItem("category6".tr()),
        ],
      ),
    );
  }
  */
  Widget _buildCategories() {
    return Consumer<ProductsVM>(
      builder: (context, productsVM, child) {
        // Load categories if not already loading and empty
        if (productsVM.categories.isEmpty && !productsVM.isLoadingCategories) {
          Future.microtask(() => productsVM.getCategories());
        }

        return Container(
          height: 100,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey,
                width: 0.5,
              ),
            ),
          ),
          child: _buildCategoriesContent(productsVM),
        );
      },
    );
  }

  Widget _buildCategoriesContent(ProductsVM productsVM) {
    // Show loading indicator
    if (productsVM.isLoadingCategories && productsVM.categories.isEmpty) {
      return Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 10),
            Text("Loading categories..."),
          ],
        ),
      );
    }

    // Show error message
    if (productsVM.categoriesError != null && productsVM.categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(height: 5),
            Text(
              "Failed to load categories",
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
            SizedBox(height: 5),
            ElevatedButton(
              onPressed: () => productsVM.getCategories(),
              child: Text("Retry", style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ],
        ),
      );
    }

    // Show categories list
    if (productsVM.categories.isNotEmpty) {
      return ListView(
        scrollDirection: Axis.horizontal,
        children: [
          SizedBox(width: 8), // Add some padding at start
          ...productsVM.categories.map((category) =>
              _buildCategoryItem(category)
          ).toList(),
          SizedBox(width: 8), // Add some padding at end
        ],
      );
    }

    // Fallback if no categories
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        _buildCategoryItem("All"),
        _buildCategoryItem("Fiction"),
        _buildCategoryItem("Science"),
        _buildCategoryItem("History"),
        _buildCategoryItem("Biography"),
        _buildCategoryItem("Children"),
      ].map((category) => _buildCategoryItem(category)).toList(),
    );
  }

// Updated _buildCategoryItem to handle both Category objects and strings
  Widget _buildCategoryItem(dynamic category) {
    String categoryName;
    String? categoryImage;

    if (category is Category) {
      categoryName = category.name;
      categoryImage = category.image;
    } else {
      categoryName = category.toString();
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      width: 100,
      height: 70,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // You can add category image here if available
          if (categoryImage != null && categoryImage.isNotEmpty)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: NetworkImage(categoryImage),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Icon(Icons.category, size: 30, color: Colors.brown),
          SizedBox(height: 5),
          Text(
            categoryName.length > 12 ? '${categoryName.substring(0, 12)}...' : categoryName,
            style: TextStyle(
              color: Colors.brown,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Color(0xFFE4B7A7).withOpacity(0.3),
        border: Border.all(color: Colors.brown.withOpacity(0.3)),
      ),
    );
  }
  /*
  Widget _buildCategoryItem(String name) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      width: 100,
      height: 70,
      child: Center(
        child: Text(
          name,
          style: TextStyle(
            color: Colors.brown,
            fontSize: 15,
          ),
        ),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: Color(0xFFE4B7A7),
      ),
    );
  }
*/
  Widget _buildProductsContent(ProductsVM productsVM) {
    // If loading, show loading indicator
    if (productsVM.isLoading && productsVM.allProducts.isEmpty) {
      return Center(child: CircularProgressIndicator());
    }

    // If there's an error and no products, show error
    if (productsVM.error != null && productsVM.allProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              "Error loading products",
              style: TextStyle(fontSize: 18, color: Colors.red),
            ),
            SizedBox(height: 8),
            Text(
              productsVM.error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                productsVM.clearError();
                productsVM.getAllProducts();
              },
              child: Text("Retry"),
            ),
          ],
        ),
      );
    }

    // If we have products, show them
    if (productsVM.allProducts.isNotEmpty) {
      return _buildProductGrid(productsVM.allProducts);
    }

    // If no products and not loading, show empty state
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
          //  "No products available",
            "NoProdAva".tr(),
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              productsVM.getAllProducts();
            },
            child: Text("loadProdcuts".tr(),),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid(List<Product> products) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.0,
        mainAxisSpacing: 12.0,
        childAspectRatio: 0.75,
      ),
      padding: const EdgeInsets.all(12.0),
      itemBuilder: (ctx, index) {
        final product = products[index];
        return _buildProductItem(product);
      },
    );
  }

  Widget _buildProductItem(Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 130,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                image: DecorationImage(
                  image: NetworkImage(product.thumbnail ?? ''),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        product.title ?? 'No Title',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "\$${product.price}",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildActionButtons(product),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Product product) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        IconButton(
        icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_outline,
          size: 18,
          color: isFavorite ? Colors.red : null,
        ),
        onPressed: () {
        setState(() {
        isFavorite = !isFavorite;
        });
        },
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        ),
        Consumer<CartVM>(
          builder: (context, cartVM, child) {
            return IconButton(
              icon: const Icon(Icons.shopping_cart, size: 18),
              onPressed: () {
                cartVM.addToCart(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${product.title} ${'added_to_cart'.tr()}')),
                );
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.share_outlined, size: 18),
          onPressed: () => _shareContent(product),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return Consumer<CartVM>(
      builder: (context, cartVM, child) {
        return BottomNavigationBar(
          fixedColor: Colors.brown,
          backgroundColor: Color(0xBEF3DFDF),
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: "home".tr(),
            ),
            BottomNavigationBarItem(
              icon: Stack(
                children: [
                  Icon(Icons.shopping_cart),
                  if (cartVM.totalItems > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 12,
                          minHeight: 12,
                        ),
                        child: Text(
                          '${cartVM.totalItems}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              label: "my_cart".tr(),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: "profile".tr(),
            ),
          ],
          onTap: (index) {
            if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CartScreen()),
              );
            }
          },
        );
      },
    );
  }

  void _shareContent(Product product) {
    Share.share(
      'Check out this amazing product: ${product.title} for \$${product.price}',
      subject: 'Amazing Product - ${product.title}',
    );
  }
}