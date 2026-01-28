import 'package:flightapp/utils/routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/flight_providers.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FlightProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flight App',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/', 
        onGenerateRoute: AppRoutes.generateRoute, 
      ),
    );
  }
}