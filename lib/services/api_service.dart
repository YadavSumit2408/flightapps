import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/airport_model.dart';
import '../models/flight_model.dart';

class ApiService {
  // Simulates network latency as required by assessment
  Future<void> _simulateNetwork() async {
    await Future.delayed(const Duration(milliseconds: 1000));
  }

  // 1. GET /airports - FIXED: Now correctly implemented
  Future<List<Airport>> getAirports() async {
    await _simulateNetwork();
    
    // Load the airports.json file
    final String response = await rootBundle.loadString('assets/airports.json');
    final Map<String, dynamic> data = json.decode(response);
    final List<dynamic> airportList = data['airports'];
    
    return airportList.map((json) => Airport.fromJson(json)).toList();
  }

  // 2. POST /flights/search - Matches your flights.json structure
 Future<List<Flight>> searchFlights(String originCode, String destCode) async {
  await _simulateNetwork();

  final String response = await rootBundle.loadString('assets/flights.json');
  final Map<String, dynamic> data = json.decode(response);
  final List<dynamic> flightList = data['flights'];

  return flightList.map((json) => Flight.fromJson(json)).toList(); 
}

  // 3. GET /flights/:id - Matches your flight_details.json structure
  Future<Map<String, dynamic>> getFlightDetails() async {
    await _simulateNetwork();
    
    final String response = await rootBundle.loadString('assets/flight_details.json');
    final Map<String, dynamic> data = json.decode(response);
    return data['flightDetails'];
  }
}