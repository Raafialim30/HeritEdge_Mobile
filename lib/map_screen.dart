import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final markers = [
      const Marker(point: LatLng(-7.7520, 110.2039), width: 60, height: 60, child: Icon(Icons.location_on, color: Colors.red, size: 40)),
      const Marker(point: LatLng(-8.6212, 115.0869), width: 60, height: 60, child: Icon(Icons.location_on, color: Colors.red, size: 40)),
      const Marker(point: LatLng(-5.1354, 119.4238), width: 60, height: 60, child: Icon(Icons.location_on, color: Colors.red, size: 40)),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Peta Warisan"), backgroundColor: Colors.transparent, elevation: 0),
      body: FlutterMap(
        options: const MapOptions(initialCenter: LatLng(-2.5489, 118.0149), initialZoom: 5.0),
        children: [
          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
          MarkerLayer(markers: markers),
        ],
      ),
    );
  }
}