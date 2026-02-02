import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Untuk status bar style
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'map.dart';   // Pastikan file ini ada
import 'rank.dart'; // Pastikan file ini ada

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _topWilayah = "Memuat...";
  String _topSkor = "-";
  bool _isLoading = true;
  bool _hasError = false;
  
  @override
  void initState() {
    super.initState();
    _fetchQuickStats();
  }

  // Fungsi untuk mengambil data ranking dari API
  Future<void> _fetchQuickStats() async {
    // Gunakan localhost untuk adb reverse (HP fisik) atau 10.0.2.2 (Emulator)
    final String apiUrl = "http://localhost:8000/api/ranking";
    try {
      final response = await http.get(Uri.parse(apiUrl)).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted && data['data'] != null && data['data'].isNotEmpty) {
          setState(() {
            _topWilayah = data['data'][0]['kecamatan'];
            // Format skor menjadi 4 desimal
            _topSkor = (data['data'][0]['skor'] as num).toStringAsFixed(4); 
            _isLoading = false;
            _hasError = false;
          });
        } else {
          setState(() { _topWilayah = "Data Kosong"; _topSkor = "N/A"; _isLoading = false; });
        }
      } else {
        setState(() { _topWilayah = "Gagal Terhubung"; _topSkor = "Error"; _isLoading = false; _hasError = true; });
      }
    } catch (e) {
      print(e);
      if (mounted) {
        setState(() { _topWilayah = "Cek Koneksi"; _topSkor = "Error"; _isLoading = false; _hasError = true; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengubah warna status bar (di atas) agar menyatu dengan header
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent,
    ));

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA), // Background lebih soft
      body: RefreshIndicator(
        onRefresh: _fetchQuickStats,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. WIDGET HEADER BARU DENGAN GRADASI
              _buildHeader(),

              SizedBox(height: 25),

              // 2. JUDUL MENU UTAMA
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  "Menu Utama",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800, // Lebih tebal
                    color: Color(0xFF212529)
                  ),
                ),
              ),
              
              SizedBox(height: 15),

              // 3. DAFTAR KARTU MENU BARU
              _buildMenuSection(),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Widget terpisah untuk header agar build() method bersih
  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 20, 24, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4C63D9), Color(0xFF6C89E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Selamat Datang,", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16)),
                  SizedBox(height: 2),
                  Text("Crime Zone Mobile", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                ],
              ),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.shield_outlined, color: Colors.white, size: 28),
              )
            ],
          ),
          SizedBox(height: 25),
          _buildHighlightCard(), // Kartu statistik
        ],
      ),
    );
  }

  // Widget terpisah untuk kartu statistik wilayah rawan
  Widget _buildHighlightCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: -5,
            offset: Offset(0, 10),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(color: _hasError ? Colors.grey[100] : Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(12)),
            child: _isLoading 
              ? SizedBox(width: 30, height: 30, child: CircularProgressIndicator(strokeWidth: 2)) 
              : Icon(_hasError ? Icons.cloud_off_rounded : Icons.dangerous_outlined, color: _hasError ? Colors.grey : Color(0xFFD32F2F), size: 30),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Wilayah Paling Rawan", style: TextStyle(color: Color(0xFF6C757D), fontSize: 13, fontWeight: FontWeight.w500)),
                SizedBox(height: 2),
                Text(
                  _topWilayah,
                  style: TextStyle(
                    color: Color(0xFF212529),
                    fontSize: 22,
                    fontWeight: FontWeight.bold
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2),
                Text(
                  "Skor Preferensi: $_topSkor",
                  style: TextStyle(
                    color: _hasError ? Colors.grey : Color(0xFFD32F2F),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
  
  // Widget terpisah untuk bagian menu
  Widget _buildMenuSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          _buildMenuCard(
            context,
            title: "Peta Persebaran",
            subtitle: "Visualisasi titik rawan di peta",
            icon: Icons.map_outlined,
            color: Color(0xFF4C63D9),
            destination: MapScreen(),
          ),
          SizedBox(height: 16),
          _buildMenuCard(
            context,
            title: "Prioritas Wilayah",
            subtitle: "Lihat ranking hasil perhitungan",
            icon: Icons.bar_chart_rounded,
            color: Color(0xFFFFA000),
            destination: RankScreen(),
          ),
        ],
      ),
    );
  }

  // Widget terpisah untuk membuat satu kartu menu (reusable)
  Widget _buildMenuCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color color, required Widget destination}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => destination));
        },
        borderRadius: BorderRadius.circular(16),
        splashColor: color.withOpacity(0.1),
        highlightColor: color.withOpacity(0.05),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Color(0xFFDEE2E6).withOpacity(0.5)),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF212529))),
                    SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(color: Color(0xFF6C757D), fontSize: 13)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.grey[300])
            ],
          ),
        ),
      ),
    );
  }
}