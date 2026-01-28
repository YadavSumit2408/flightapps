import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/flight_providers.dart';
import '../models/airport_model.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String selectedFare = "Student";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Future.microtask(() => context.read<FlightProvider>().init());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FlightProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {},
        ),
        title: const Text(
          "Flight Search",
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _buildCustomTabBar(provider),
            const SizedBox(height: 20),
            if (provider.tripType == "Multicity")
              _buildMulticityForm(provider)
            else
              _buildStandardForm(provider),
            const SizedBox(height: 20),
            _buildSectionLabel("TRAVELLER & CLASS"),
            _buildTravelerCard(provider),
            const SizedBox(height: 24),
            _buildSectionLabel("SPECIAL FARES"),
            _buildSpecialFaresList(),
            const SizedBox(height: 24),
            _buildZeroCancellationCard(provider),
            const SizedBox(height: 30),
            _buildGradientSearchButton(provider),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: TextStyle(
            fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCustomTabBar(FlightProvider provider) {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: ["One way", "Roundtrip", "Multicity"].map((type) {
          bool isSelected = provider.tripType == type;
          return Expanded(
            child: GestureDetector(
              onTap: () => provider.setTripType(type),
              child: Container(
                decoration: BoxDecoration(
                  color:
                      isSelected ? const Color(0xFFE3F2FD) : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: isSelected ? Border.all(color: Colors.blue) : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  type,
                  style: TextStyle(
                    color: isSelected ? Colors.blue : Colors.grey[600],
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

 Widget _buildStandardForm(FlightProvider provider) {
    return Column(
      children: [
        // FROM and TO in the same Row as per the reference screenshots
        Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildLocationBox(
                    "FROM",
                    provider.origin?.city ?? "Select City",
                    provider.origin?.code ?? "FROM",
                    provider.origin?.name ?? "Select Departure Airport",
                    () => _showAirportPicker(
                        context, (a) => provider.setOrigin(a)),
                  ),
                ),
                const SizedBox(width: 8), // Small gap between the two boxes
                Expanded(
                  child: _buildLocationBox(
                    "TO",
                    provider.destination?.city ?? "Select City",
                    provider.destination?.code ?? "TO",
                    provider.destination?.name ?? "Select Destination Airport",
                    () => _showAirportPicker(
                        context, (a) => provider.setDestination(a)),
                  ),
                ),
              ],
            ),
            // Floating Swap Icon
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey[300]!),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.all(6.0),
                child: Icon(Icons.swap_horiz, color: Colors.blue, size: 20),
              ),
            )
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildDateBox(
                "DEPARTURE DATE",
                DateFormat('dd MMM').format(provider.departureDate),
                DateFormat('EEE, yyyy').format(provider.departureDate),
                () => _selectDate(context, provider, isDeparture: true),
              ),
            ),
            // Only shows Return Date if the tab is set to Roundtrip
            if (provider.tripType == "Roundtrip") ...[
              const SizedBox(width: 10),
              Expanded(
                child: provider.returnDate != null
                    ? _buildDateBox(
                        "RETURN DATE",
                        DateFormat('dd MMM').format(provider.returnDate!),
                        DateFormat('EEE, yyyy').format(provider.returnDate!),
                        () =>
                            _selectDate(context, provider, isDeparture: false),
                      )
                    : _buildAddReturnBox(() =>
                        _selectDate(context, provider, isDeparture: false)),
              ),
            ]
          ],
        ),
      ],
    );
  }
  Widget _buildLocationBox(
      String label, String city, String code, String sub, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(city,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: city == "Select City"
                            ? Colors.black
                            : Colors.black)),
                const SizedBox(width: 5),
                if (city != "Select City")
                  Text(code,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            Text(sub,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildDateBox(
      String label, String date, String day, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(date,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(day, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildAddReturnBox(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text("+ ADD RETURN DATE",
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text("Save more on round trips!",
                style: TextStyle(fontSize: 10, color: Color(0xFF00695C))),
          ],
        ),
      ),
    );
  }

  Widget _buildTravelerCard(FlightProvider provider) {
    return GestureDetector(
      onTap: () => _showTravelerPicker(context, provider),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.person_outline, color: Colors.grey[400]),
            const SizedBox(width: 10),
            Text("${provider.passengers}, ${provider.cabinClass}",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecialFaresList() {
    final List<Map<String, String>> fares = [
      {"title": "Student", "sub": "Extra discounts/baggage"},
      {"title": "Senior Citizen", "sub": "Up to ₹ 600 off"},
      {"title": "Armed Forces", "sub": "Up to ₹ 600 off"},
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: fares.map((f) {
          bool isSel = selectedFare == f['title'];
          return GestureDetector(
            onTap: () => setState(() => selectedFare = f['title']!),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.all(12),
              width: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: isSel ? Colors.blue : Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f['title']!,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(f['sub']!,
                      style: const TextStyle(
                          fontSize: 10, color: Color(0xFF00796B))),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildZeroCancellationCard(FlightProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: CheckboxListTile(
        value: provider.zeroCancellation,
        onChanged: (v) => provider.toggleZeroCancellation(v ?? false),
        activeColor: Colors.blue,
        controlAffinity: ListTileControlAffinity.leading,
        title: Row(
          children: const [
            Text("Add Zero Cancellation",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            SizedBox(width: 5),
            Icon(Icons.info_outline, size: 14, color: Colors.blue),
          ],
        ),
        subtitle: const Text("Get 100% refund on cancellations",
            style: TextStyle(fontSize: 11)),
        secondary:
            const Icon(Icons.bookmark, color: Colors.deepPurple, size: 20),
      ),
    );
  }

  Widget _buildGradientSearchButton(FlightProvider provider) {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF64B5F6), Color(0xFF1E88E5)]),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () {
          if (provider.validateForm()) {
            provider.performSearch();
            Navigator.pushNamed(context, '/results');
          }
        },
        child: const Text(
          "SEARCH FLIGHTS",
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildMulticityForm(FlightProvider provider) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _buildLocationBox("FROM", provider.origin?.city ?? "DEL",
                    provider.origin?.code ?? "DEL", "", () {})),
            const SizedBox(width: 10),
            Expanded(child: _buildLocationBox("TO", "TO", "", "", () {})),
            const SizedBox(width: 10),
            Expanded(child: _buildDateBox("DATE", "28 Jan", "Wed", () {})),
          ],
        ),
        const SizedBox(height: 15),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue, width: 1),
          ),
          child: const Center(
            child: Text("+ ADD CITY",
                style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ),
        )
      ],
    );
  }

  // Helper Methods for Pickers
  void _showAirportPicker(BuildContext context, Function(Airport) onSelect) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final provider = Provider.of<FlightProvider>(context);
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text("Select Airport",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  hintText: "Search city or airport",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: provider.airports.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: provider.airports.length,
                        itemBuilder: (context, i) {
                          final airport = provider.airports[i];
                          return ListTile(
                            leading: const Icon(Icons.flight),
                            title: Text("${airport.city} (${airport.code})"),
                            subtitle: Text(airport.name),
                            onTap: () {
                              onSelect(airport);
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context, FlightProvider provider,
      {required bool isDeparture}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDeparture
          ? provider.departureDate
          : (provider.returnDate ??
              provider.departureDate.add(const Duration(days: 1))),
      firstDate: isDeparture ? DateTime.now() : provider.departureDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      if (isDeparture) {
        provider.setDate(picked);
      } else {
        provider.returnDate = picked;
        provider.notifyListeners();
      }
    }
  }

  void _showTravelerPicker(BuildContext context, FlightProvider provider) {
    showModalBottomSheet(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Select Travelers",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Adults"),
                  Row(
                    children: [
                      IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () {
                            provider.setPassengers(provider.passengers - 1);
                            setModalState(() {});
                          }),
                      Text("${provider.passengers}"),
                      IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () {
                            provider.setPassengers(provider.passengers + 1);
                            setModalState(() {});
                          }),
                    ],
                  )
                ],
              ),
              ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Apply"))
            ],
          ),
        ),
      ),
    );
  }
}
