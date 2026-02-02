import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; 

// == BARU: Definisikan Enum untuk Gaya Peta ==
enum MapStyle { street, satellite }

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<dynamic> points = [];
  bool isLoading = true;
  
  // == BARU: Variabel State untuk menyimpan gaya yang aktif ==
  MapStyle _currentStyle = MapStyle.street;

  // Sesuaikan dengan IP Address Komputer Anda
  final String apiUrl = "http://localhost:8000/api/map-data";

  @override
  void initState() {
    super.initState();
    fetchMapData();
  }

  void fetchMapData() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if(mounted) {
          setState(() {
            points = jsonResponse['data'];
            isLoading = false;
          });
        }
      } else {
        throw Exception("Gagal memuat data dari server");
      }
    } catch (e) {
      print("Terjadi kesalahan saat mengambil data peta: $e");
      if(mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // == BARU: Fungsi untuk mengubah gaya peta ==
  void _toggleMapStyle() {
    setState(() {
      _currentStyle = _currentStyle == MapStyle.street
          ? MapStyle.satellite
          : MapStyle.street;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Peta Kriminalitas")),
      // == BARU: Menggunakan Stack untuk menumpuk Peta dan Tombol ==
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(-3.9985, 122.5126),
                    initialZoom: 13.0,
                  ),
                  children: [
                    // == BARU: Layer Peta sekarang dinamis ==
                    _buildMapLayer(),

                    // Layer Marker (kode Anda, sedikit dimodifikasi)
                    MarkerLayer(
                      markers: points.map((point) {
                        Color warna = Colors.blueGrey; // Warna default untuk noise/mentah
                        // Peningkatan Logika Warna
                        switch (point['cluster_id']) {
                          case 0: // C1
                            warna = Colors.green; // Aman
                            break;
                          case 1: // C2
                            warna = Colors.orange; // Sedang
                            break;
                          case 2: // C3 (atau lebih tinggi jika ada)
                            warna = Colors.red; // Rawan
                            break;
                        }

                        return Marker(
                          point: LatLng(double.parse(point['lat'].toString()), double.parse(point['lng'].toString())),
                          width: 30,
                          height: 30,
                          child: GestureDetector(
                            onTap: () {
                              final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
                              String kerugianFormatted = formatter.format(double.parse(point['rugi'].toString()));

                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(point['kecamatan']),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Status: ${point['status'] ?? '-'}"),
                                      Text("Jenis: ${point['jenis'] ?? '-'}"),
                                      Text("Kerugian: $kerugianFormatted"),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: Text("Tutup"),
                                    ),
                                  ],
                                ),
                              );
                            },
                            child: Icon(Icons.location_on, color: warna, size: 30),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                
                // == BARU: Tombol untuk beralih gaya peta ==
                Positioned(
                  top: 10,
                  right: 10,
                  child: FloatingActionButton(
                    onPressed: _toggleMapStyle,
                    mini: true,
                    backgroundColor: Colors.white,
                    tooltip: 'Ubah Tampilan Peta',
                    child: Icon(
                      _currentStyle == MapStyle.street ? Icons.satellite_alt_rounded : Icons.map_rounded,
                      color: Colors.blueAccent,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // == BARU: Widget Helper untuk memilih URL peta yang benar ==
  TileLayer _buildMapLayer() {
    switch (_currentStyle) {
      case MapStyle.satellite:
        // Sumber gambar satelit dari ESRI (gratis dan berkualitas tinggi)
        return TileLayer(
          urlTemplate:
              'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
          subdomains: const [],
        );
      case MapStyle.street:
        // Sumber gambar peta jalan dari OpenStreetMap
        return TileLayer(
          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c'],
        );
    }
  }
}