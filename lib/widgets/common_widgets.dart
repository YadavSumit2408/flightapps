import 'package:flutter/material.dart';

// 1. Primary Button
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const PrimaryButton({
    super.key, 
    required this.text, 
    required this.onPressed, 
    this.isLoading = false
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading 
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
            : Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// 2. Flight Result Card
class FlightCard extends StatelessWidget {
  final String airline;
  final String time;
  final String price;
  final String duration;
  final VoidCallback onTap;

  const FlightCard({
    super.key,
    required this.airline,
    required this.time,
    required this.price,
    required this.duration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    const Icon(Icons.flight_takeoff, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(airline, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(time.split('-')[0], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  Column(
                    children: [
                      Text(duration, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                    ],
                  ),
                  Text(time.split('-')[1], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}