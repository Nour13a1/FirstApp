import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/Views/Screens/RegisterScreen.dart';
import 'package:untitled/Views/Screens/product_screen.dart';
import 'package:untitled/helpers/route_manager.dart';
import 'Core/viewmodels/Auth_vm.dart';
import 'Core/viewmodels/Theme_vm.dart';
import 'Core/viewmodels/cart_vm.dart';
import 'Core/viewmodels/products_vm.dart';
import 'Views/Screens/HomeScreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: [Locale('en'), Locale('ar')],
      path: 'assets/translations', // Make sure this path exists
      fallbackLocale: Locale('en'),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ProductsVM()),
          ChangeNotifierProvider(create: (_) => AuthVM()),
          ChangeNotifierProvider(create: (_) => CartVM()),
          ChangeNotifierProvider(create: (_) => ThemeVM()),
        ],
        child: Consumer<ThemeVM>(
          builder: (context, themeVM, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              initialRoute: "/home",
              onGenerateRoute: RouteManager.generateRoutes,

              // EasyLocalization properties
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,

              // Theme properties
              theme: ThemeData.light(),
              darkTheme: ThemeData.dark(),
              themeMode: themeVM.getThemeMode,
            );
          },
        ),
      ),
    );
  }
}