import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/flight_providers.dart';
import '../widgets/selection_tile.dart';
import '../models/airport_model.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String selectedFare = ""; 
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
        title: const Text(
          "Flight Search App",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.blue,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.blue,
              onTap: (i) => provider.setTripType(["One way", "Roundtrip", "Multicity"][i]),
              tabs: const [
                Tab(text: "One way"),
                Tab(text: "Roundtrip"),
                Tab(text: "Multicity")
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (provider.tripType == "Multicity") 
                    _buildMulticityForm(provider) 
                  else 
                    _buildStandardForm(provider),
                  
                  const SizedBox(height: 20),
                  const Text("TRAVELLER & CLASS", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _buildTravelerRow(provider),
                  
                  const SizedBox(height: 24),
                  const Text("SPECIAL FARES", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _buildSpecialFares(provider),

                  const SizedBox(height: 24),
                  _buildZeroCancellationToggle(provider),
                  
                  const SizedBox(height: 20),
                  if (provider.errorMessage != null)
                    Center(child: Text(provider.errorMessage!, style: const TextStyle(color: Colors.red))),
                  
                  const SizedBox(height: 20),
                  _buildSearchButton(provider),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandardForm(FlightProvider provider) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          SelectionTile(
            icon: Icons.flight_takeoff,
            label: "FROM",
            value: provider.origin?.city ?? "Select City",
            onTap: () => _showAirportPicker(context, (a) => provider.setOrigin(a)),
          ),
          const Divider(height: 1),
          SelectionTile(
            icon: Icons.flight_land,
            label: "TO",
            value: provider.destination?.city ?? "Select City",
            onTap: () => _showAirportPicker(context, (a) => provider.setDestination(a)),
          ),
          const Divider(height: 1),
          Row(
            children: [
              Expanded(
                child: SelectionTile(
                  icon: Icons.calendar_today,
                  label: "DEPARTURE DATE",
                  value: DateFormat('dd MMM yyyy').format(provider.departureDate),
                  onTap: () => _selectDate(context, provider, isDeparture: true),
                ),
              ),
              if (provider.tripType == "Roundtrip") ...[
                const VerticalDivider(width: 1),
                Expanded(
                  child: SelectionTile(
                    icon: Icons.event_repeat,
                    label: "RETURN DATE",
                    value: provider.returnDate != null 
                        ? DateFormat('dd MMM yyyy').format(provider.returnDate!)
                        : "Add Return Date",
                    onTap: () => _selectDate(context, provider, isDeparture: false),
                  ),
                ),
              ]
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMulticityForm(FlightProvider provider) {
    return Column(
      children: [
        ...provider.multicityLegs.asMap().entries.map((entry) {
          int idx = entry.key;
          var leg = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                ListTile(
                  dense: true,
                  title: Text("Flight ${idx + 1}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  trailing: idx > 1 ? IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => provider.removeLeg(idx)) : null,
                ),
                SelectionTile(
                  icon: Icons.flight_takeoff,
                  label: "FROM",
                  value: leg['origin']?.city ?? "Select City",
                  onTap: () => _showAirportPicker(context, (a) => provider.updateLeg(idx, 'origin', a)),
                ),
                SelectionTile(
                  icon: Icons.flight_land,
                  label: "TO",
                  value: leg['destination']?.city ?? "Select City",
                  onTap: () => _showAirportPicker(context, (a) => provider.updateLeg(idx, 'destination', a)),
                ),
              ],
            ),
          );
        }).toList(),
        OutlinedButton.icon(
          onPressed: provider.addLeg,
          icon: const Icon(Icons.add),
          label: const Text("ADD CITY"),
        )
      ],
    );
  }

  Widget _buildSpecialFares(FlightProvider provider) {
    final List<String> fares = ["Student", "Senior Citizen", "Armed Forces"];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: fares.map((fare) {
          bool isSelected = selectedFare == fare;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(fare, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : Colors.black)),
              selected: isSelected,
              selectedColor: Colors.blue,
              backgroundColor: Colors.grey[200],
              onSelected: (bool selected) {
                setState(() {
                  selectedFare = selected ? fare : "";
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildZeroCancellationToggle(FlightProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: CheckboxListTile(
        title: const Text("Add Zero Cancellation", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: const Text("Get 100% refund on cancellations", style: TextStyle(fontSize: 11)),
        secondary: const Icon(Icons.verified_user, color: Colors.blue),
        value: provider.zeroCancellation,
        onChanged: (val) => provider.toggleZeroCancellation(val ?? false),
      ),
    );
  }

  Widget _buildSearchButton(FlightProvider provider) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: provider.isLoading ? null : () {
          if (provider.validateForm()) {
            provider.performSearch();
            Navigator.pushNamed(context, '/results');
          }
        },
        child: provider.isLoading 
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text("SEARCH FLIGHTS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  void _showAirportPicker(BuildContext context, Function(Airport) onSelect) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final provider = Provider.of<FlightProvider>(context);
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text("Select Airport", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  hintText: "Search city or airport",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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

  void _showTravelerPicker(BuildContext context, FlightProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder( 
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Select Travelers", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Adults", style: TextStyle(fontSize: 16)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline, color: Colors.blue),
                            onPressed: provider.passengers > 1 ? () {
                              provider.setPassengers(provider.passengers - 1);
                              setModalState(() {});
                            } : null,
                          ),
                          SizedBox(width: 20, child: Center(child: Text("${provider.passengers}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline, color: Colors.blue),
                            onPressed: () {
                              provider.setPassengers(provider.passengers + 1);
                              setModalState(() {});
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context), 
                      child: const Text("Apply")
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context, FlightProvider provider, {required bool isDeparture}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isDeparture ? provider.departureDate : (provider.returnDate ?? provider.departureDate.add(const Duration(days: 1))),
      firstDate: isDeparture ? DateTime.now() : provider.departureDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      if (isDeparture) {
        provider.setDate(picked);
       
        if (provider.tripType == "Roundtrip") {
           provider.returnDate = picked.add(const Duration(days: 1));
           provider.notifyListeners(); 
        }
      } else {
        provider.returnDate = picked;
        provider.notifyListeners();
      }
    }
  }

  Widget _buildTravelerRow(FlightProvider provider) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SelectionTile(
        icon: Icons.person,
        label: "PASSENGERS",
        value: "${provider.passengers} Traveler, ${provider.cabinClass}",
        onTap: () => _showTravelerPicker(context, provider),
      ),
    );
  }
}