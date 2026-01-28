import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/flight_providers.dart';


class DetailsView extends StatelessWidget {
  const DetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FlightProvider>(context);
    final details = provider.selectedFlightDetails;

    if (provider.isLoading || details == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text("Flight Details")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Airline Header
          Row(
            children: [
              const Icon(Icons.flight_takeoff, color: Colors.blue, size: 40),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(details['airline']['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(details['aircraft']['model'], style: const TextStyle(color: Colors.grey)),
                ],
              )
            ],
          ),
          const Divider(height: 32),

          // Itinerary Segment
          _buildSegment(details['itinerary']['segments'][0]),

          const SizedBox(height: 20),
          _sectionHeader("Baggage Info"),
          ListTile(
            leading: const Icon(Icons.business_center),
            title: Text("Check-in: ${details['baggage']['checkin']['allowance']}"),
            subtitle: Text("Cabin: ${details['baggage']['cabin']['allowance']}"),
          ),

          const SizedBox(height: 20),
          _sectionHeader("Fare Breakup"),
          _fareRow("Base Fare", "₹${details['fare']['breakdown']['baseFare']}"),
          _fareRow("Taxes & Fees", "₹${details['fare']['breakdown']['taxes']}"),
          const Divider(),
          _fareRow("Total", "₹${details['fare']['breakdown']['total']}", isTotal: true),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(onPressed: () {}, child: const Text("PROCEED TO BOOK")),
      ),
    );
  }

  Widget _sectionHeader(String title) => Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold));

  Widget _fareRow(String label, String val, {bool isTotal = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(val, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, fontSize: isTotal ? 18 : 14)),
      ],
    ),
  );

  Widget _buildSegment(Map<String, dynamic> segment) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _timeCol(segment['origin']['code'], segment['departure']['scheduledTime']),
              const Icon(Icons.arrow_right_alt),
              _timeCol(segment['destination']['code'], segment['arrival']['scheduledTime']),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timeCol(String code, String time) => Column(
    children: [
      Text(code, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      Text(time, style: const TextStyle(fontSize: 16)),
    ],
  );
}