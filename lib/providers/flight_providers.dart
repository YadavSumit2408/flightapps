import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/airport_model.dart';
import '../models/flight_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class FlightProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  // --- State Variables ---
  bool isLoading = false;
  String? errorMessage;
  
  List<Airport> airports = [];
  List<Flight> searchResults = [];
  List<SearchCriteria> recentSearches = [];
  Map<String, dynamic>? selectedFlightDetails;

  // --- Search Inputs ---
  String tripType = "One way";
  bool zeroCancellation = false;
  int passengers = 1;
  String cabinClass = "Economy";

  // Standard Search (One way / Roundtrip)
  Airport? origin;
  Airport? destination;
  DateTime departureDate = DateTime.now().add(const Duration(days: 1));
  DateTime? returnDate;

  // Multicity State: A list of legs (each has its own origin, dest, and date)
  List<Map<String, dynamic>> multicityLegs = [
    {'origin': null, 'destination': null, 'date': DateTime.now().add(const Duration(days: 1))},
    {'origin': null, 'destination': null, 'date': DateTime.now().add(const Duration(days: 3))},
  ];

  // --- Initialization ---
  Future<void> init() async {
    if (airports.isNotEmpty) return;
    isLoading = true;
    notifyListeners();
    
    await loadAirports();
    await loadHistory();
    
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadAirports() async {
    try {
      airports = await _apiService.getAirports();
    } catch (e) {
      errorMessage = "Failed to load airports";
    }
    notifyListeners();
  }

  Future<void> loadHistory() async {
    recentSearches = await _storageService.getHistory();
    notifyListeners();
  }

  // --- Multicity Logic ---
  void addLeg() {
    if (multicityLegs.length < 5) {
      multicityLegs.add({
        'origin': null, 
        'destination': null, 
        'date': DateTime.now().add(const Duration(days: 5))
      });
      notifyListeners();
    }
  }

  void removeLeg(int index) {
    if (multicityLegs.length > 2) {
      multicityLegs.removeAt(index);
      notifyListeners();
    }
  }

  void updateLeg(int index, String key, dynamic value) {
    multicityLegs[index][key] = value;
    notifyListeners();
  }

  // --- Validation ---
  bool validateForm() {
    if (tripType == "Multicity") {
      for (var leg in multicityLegs) {
        if (leg['origin'] == null || leg['destination'] == null) {
          errorMessage = "Please select all cities for Multicity segments.";
          notifyListeners();
          return false;
        }
      }
    } else {
      if (origin == null || destination == null) {
        errorMessage = "Please select both Origin and Destination.";
        notifyListeners();
        return false;
      }
      if (origin?.code == destination?.code) {
        errorMessage = "Origin and Destination cannot be the same.";
        notifyListeners();
        return false;
      }
    }
    errorMessage = null;
    return true;
  }

  // --- Perform Search ---
  Future<void> performSearch() async {
    if (!validateForm()) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Create criteria based on the first leg for the history/search
      final criteria = SearchCriteria(
        origin: tripType == "Multicity" ? multicityLegs[0]['origin'].code : origin!.code,
        destination: tripType == "Multicity" ? multicityLegs[0]['destination'].code : destination!.code,
        date: DateFormat('yyyy-MM-dd').format(departureDate),
        passengers: passengers,
        cabinClass: cabinClass,
      );

      await _storageService.saveSearch(criteria);
      
      // In a real app, Multicity would call a different endpoint. 
      // For this mock, we fetch flights for the first leg.
      searchResults = await _apiService.searchFlights(criteria.origin, criteria.destination);
      
      await loadHistory();
    } catch (e) {
      errorMessage = "No flights found for this route.";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // --- Setters ---
  void setTripType(String type) {
    tripType = type;
    errorMessage = null;
    notifyListeners();
  }

  void toggleZeroCancellation(bool value) {
    zeroCancellation = value;
    notifyListeners();
  }

  void setOrigin(Airport? val) { origin = val; notifyListeners(); }
  void setDestination(Airport? val) { destination = val; notifyListeners(); }
  void setDate(DateTime date) { departureDate = date; notifyListeners(); }
  void setPassengers(int count) { passengers = count; notifyListeners(); }
  void setCabinClass(String val) { cabinClass = val; notifyListeners(); }

  Future<void> fetchFlightDetails(String id) async {
    isLoading = true;
    notifyListeners();
    try {
      selectedFlightDetails = await _apiService.getFlightDetails();
    } catch (e) {
      errorMessage = "Failed to load details";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}