import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:untitled/Core/models/product.dart';
import 'package:untitled/Views/Screens/HomeScreen.dart';
import 'package:untitled/Views/Screens/RegisterScreen.dart';

import '../Views/Screens/Login.dart';
import '../Views/Screens/product_details.dart';

class RouteManager{
  static Route<dynamic>? generateRoutes(RouteSettings settings){
    switch(settings.name){
      case "/home": return MaterialPageRoute(builder: (ctx)=> HomeScreen());
      case "/login": return MaterialPageRoute(builder: (ctx)=> Login());
      case "/register": return MaterialPageRoute(builder: (ctx)=> RegisterScreen());
      case "/splash": return MaterialPageRoute(builder: (ctx)=> HomeScreen());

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