import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flight_model.dart';
import '../providers/flight_providers.dart';

class ResultsView extends StatefulWidget {
  const ResultsView({super.key});

  @override
  State<ResultsView> createState() => _ResultsViewState();
}

class _ResultsViewState extends State<ResultsView> {
  String selectedSort = "Cheapest";

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FlightProvider>(context);
    final results = provider.searchResults;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${provider.origin?.code} to ${provider.destination?.code}", 
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text("28 Jan | ${provider.passengers} Traveller", 
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal)),
          ],
        ),
        actions: [
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.edit_note))
        ],
      ),
      body: Column(
        children: [
          // 1. Filter Horizontal Bar
          _buildFilterBar(),

          // 2. Sorting Selection
          _buildSortStrip(),

          // 3. Results List
          Expanded(
            child: provider.isLoading 
              ? const Center(child: CircularProgressIndicator())
              : results.isEmpty 
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: () => provider.performSearch(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: results.length,
                      itemBuilder: (context, index) => _buildFlightCard(results[index], provider),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // Filter UI implementation
  Widget _buildFilterBar() {
    return Container(
      height: 60,
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _filterChip("Non-stop", Icons.filter_list),
          _filterChip("Price Range", Icons.currency_rupee),
          _filterChip("Airlines", Icons.flight),
          _filterChip("Departure", Icons.access_time),
        ],
      ),
    );
  }

  Widget _filterChip(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: Colors.blue),
        label: Text(label),
        onPressed: () => _showFilterOptions(label),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey[300]!)),
      ),
    );
  }

  Widget _buildSortStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("${context.read<FlightProvider>().searchResults.length} Flights found", 
              style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
          DropdownButton<String>(
            value: selectedSort,
            underline: const SizedBox(),
            items: ["Cheapest", "Fastest", "Early Morning"].map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text("Sort by: $value", style: const TextStyle(fontSize: 13)));
            }).toList(),
            onChanged: (val) => setState(() => selectedSort = val!),
          ),
        ],
      ),
    );
  }

  Widget _buildFlightCard(Flight flight, FlightProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () async {
          await provider.fetchFlightDetails(flight.id);
          if (mounted) Navigator.pushNamed(context, '/details');
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.flight, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(flight.airlineName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text("₹${flight.price}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _timeCol(flight.departureTime, flight.originCode),
                  Column(
                    children: [
                      Text(flight.duration, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      Container(width: 80, height: 1, color: Colors.grey[300]),
                      Text(flight.stops == 0 ? "Non-stop" : "${flight.stops} Stop", style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  _timeCol(flight.arrivalTime, flight.destCode),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.info_outline, size: 14, color: Colors.green),
                  const SizedBox(width: 4),
                  const Text("Free Cancellation", style: TextStyle(color: Colors.green, fontSize: 11)),
                  const Spacer(),
                  Text("Seats: ${flight.seatsAvailable}", style: const TextStyle(color: Colors.orange, fontSize: 11)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _timeCol(String time, String code) => Column(
    children: [
      Text(time, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      Text(code, style: const TextStyle(color: Colors.grey)),
    ],
  );

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.flight_takeoff, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text("No flights found for this route", style: TextStyle(fontSize: 16, color: Colors.grey)),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Change Search"))
        ],
      ),
    );
  }

  void _showFilterOptions(String type) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Filter by $type", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            if (type == "Price Range") Slider(value: 0.5, onChanged: (v) {}),
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Apply Filter"))
          ],
        ),
      ),
    );
  }
}