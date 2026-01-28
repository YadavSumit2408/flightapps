import 'package:flutter/material.dart';
import '../views/search_view.dart';
import '../views/results_view.dart';
import '../views/details_view.dart';
import '../views/splash_view.dart';

class AppRoutes {
  static const String splash = '/'; // Initial route
  static const String search = '/search';
  static const String results = '/results';
  static const String details = '/details';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case search:
        return MaterialPageRoute(builder: (_) => const SearchView());
      case results:
        return MaterialPageRoute(builder: (_) => const ResultsView());
      case details:
        return MaterialPageRoute(builder: (_) => const DetailsView());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}