import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:untitled/Core/models/product.dart';
import 'package:untitled/Views/Screens/HomeScreen.dart';
import 'package:untitled/Views/Screens/RegisterScreen.dart';

import '../Views/Screens/Login_screen.dart';
import '../Views/Screens/location_picker_screen.dart';
import '../Views/Screens/map_screen.dart';
import '../Views/Screens/product_details.dart';

class RouteManager{
  static Route<dynamic>? generateRoutes(RouteSettings settings){
    switch(settings.name){
      case "/home": return MaterialPageRoute(builder: (ctx)=> HomeScreen());
      case "/login": return MaterialPageRoute(builder: (ctx)=> LoginScreen());
      case "/register": return MaterialPageRoute(builder: (ctx)=> RegisterScreen());
      case "/splash": return MaterialPageRoute(builder: (ctx)=> HomeScreen());
      case "/location-picker": return MaterialPageRoute(builder: (ctx)=> LocationPickerScreen());
      case "/map": return MaterialPageRoute(builder: (ctx)=> MapScreen());
 //   '/location-picker': (context) => LocationPickerScreen(),
   // '/map': (context) => YourMapScreen(), // Your updated map screen

      case "/product_details":
        final product = settings.arguments as Product;
        return MaterialPageRoute(
          builder: (ctx) => ProductDetailScreen(product: product),

        );

      //case "/product_details": {
      //  int pId = settings.arguments as int

      //}
      //return MaterialPageRoute(builder: (ctx)=> HomeScreen());

      //default: return MaterialPageRoute(builder: (ctx)=> NotFound404());
    }

  }
}