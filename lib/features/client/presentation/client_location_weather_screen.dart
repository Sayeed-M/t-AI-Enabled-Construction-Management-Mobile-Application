import 'package:flutter/material.dart';

class ClientLocationWeatherScreen extends StatelessWidget {
  const ClientLocationWeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Site Location & Weather')),
      body: Column(
        children: [
          // 1. Mock Map Area
          Container(
            height: 300,
            width: double.infinity,
            color: Colors.grey.shade200,
            child: Stack(
              children: [
                const Center(
                    child: Text('Map View Integration (Google Maps)',
                        style: TextStyle(color: Colors.grey))),
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 5)
                        ]),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.red),
                        const SizedBox(width: 12),
                        const Expanded(
                            child: Text('Whitefield, Bengaluru, KA',
                                style: TextStyle(fontWeight: FontWeight.bold))),
                        IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.directions,
                                color: Colors.blue)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Site Weather (Simulated)',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  // Today
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Today',
                                style: TextStyle(color: Colors.blueGrey)),
                            const SizedBox(height: 4),
                            const Text('28°C',
                                style: TextStyle(
                                    fontSize: 32, fontWeight: FontWeight.bold)),
                            Text('Light Rain',
                                style:
                                    TextStyle(color: Colors.blueGrey.shade700)),
                          ],
                        ),
                        const Icon(Icons.wb_cloudy,
                            size: 64, color: Colors.blue),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Forecast
                  Row(
                    children: [
                      Expanded(
                          child: _buildForecastCard('Tomorrow', '26°C',
                              'Heavy Rain', Icons.thunderstorm, Colors.indigo)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _buildForecastCard('Wed', '30°C', 'Sunny',
                              Icons.wb_sunny, Colors.orange)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _buildForecastCard('Thu', '29°C', 'Cloudy',
                              Icons.cloud, Colors.grey)),
                    ],
                  ),

                  const SizedBox(height: 24),
                  // AI Alert
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade100)),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: Colors.orange.shade800),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(
                                "AI Risk: Heavy rain tomorrow might delay excavation work by 0.5 days.",
                                style: TextStyle(
                                    color: Colors.orange.shade900,
                                    fontSize: 13))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastCard(
      String day, String temp, String conf, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100)),
      child: Column(
        children: [
          Text(day, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 8),
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(temp, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
