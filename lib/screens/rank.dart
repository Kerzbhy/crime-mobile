import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/rangking.dart'; 
import 'rank_detail.dart';

class RankScreen extends StatefulWidget {
  @override
  _RankScreenState createState() => _RankScreenState();
}

class _RankScreenState extends State<RankScreen> {
  List<RankingItem> rankingData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRanking();
  }

  void fetchRanking() async {
    // Pastikan IP Address ini BENAR sesuai Laptop Anda saat ini
    final String apiUrl = "http://localhost:8000/api/ranking"; 

    try {
      final response = await http.get(Uri.parse(apiUrl));
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        List<dynamic> rawList = jsonResponse['data'];

        if(mounted) {
          setState(() {
            rankingData = rawList.map((item) => RankingItem.fromJson(item)).toList();
            isLoading = false;
          });
        }
      } else {
        throw Exception("Gagal memuat data ranking");
      }
    } catch (e) {
      print("Error fetching ranking: $e");
      if(mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Prioritas Wilayah", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        elevation: 0,
        centerTitle: true,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : rankingData.isEmpty
              ? Center(child: Text("Belum ada data ranking."))
              : ListView.builder(
                  padding: EdgeInsets.all(15),
                  itemCount: rankingData.length,
                  itemBuilder: (context, index) {
                    final item = rankingData[index];
                    
                    // Warna Juara 1, 2, 3 beda
                    Color rankColor = Colors.grey;
                    if (index == 0) rankColor = Colors.red;
                    else if (index == 1) rankColor = Colors.orange;
                    else if (index == 2) rankColor = Colors.amber;

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      margin: EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        
                        // --- NAVIGASI KE HALAMAN DETAIL (KUNCI UTAMANYA DISINI) ---
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RankDetailScreen(
                                kecamatanNama: item.kecamatan // Kirim nama kecamatan ke detail
                              ),
                            ),
                          );
                        },
                        // --------------------------------------------------------

                        leading: CircleAvatar(
                          backgroundColor: rankColor,
                          child: Text(
                            "${index + 1}",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          item.kecamatan, 
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 4),
                            Text("Skor Preferensi: ${item.skor}"),
                            Text(
                              item.label, 
                              style: TextStyle(
                                color: (index < 3) ? Colors.red : Colors.grey[700],
                                fontSize: 12,
                                fontWeight: FontWeight.w500
                              ),
                            ),
                          ],
                        ),
                        trailing: Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
                      ),
                    );
                  },
                ),
    );
  }
}