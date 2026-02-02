import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RankDetailScreen extends StatefulWidget {
  final String kecamatanNama;

  // Terima parameter nama kecamatan dari halaman sebelumnya
  RankDetailScreen({required this.kecamatanNama});

  @override
  _RankDetailScreenState createState() => _RankDetailScreenState();
}

class _RankDetailScreenState extends State<RankDetailScreen> {
  Map<String, dynamic>? detailData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  void fetchDetail() async {
    // GANTI IP ADDRESS (sesuaikan laptop)
    String ip = "localhost:8000"; 
    
    // URL mengirim nama kecamatan
    final String apiUrl = "http://$ip/api/ranking-detail/${widget.kecamatanNama}";

    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if(mounted) {
          setState(() {
            detailData = jsonResponse['data'];
            isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error Detail: $e");
      if(mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.kecamatanNama), 
        backgroundColor: Colors.blueAccent,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : detailData == null
              ? Center(child: Text("Detail tidak ditemukan"))
              : SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // SKOR BESAR
                      _buildHeaderCard(),
                      SizedBox(height: 20),
                      Text("Tahapan Perhitungan TOPSIS", 
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[700])),
                      SizedBox(height: 10),
                      
                      // 1. Data Awal
                      _buildStepCard("1. Data Awal (Raw)", 
                        Icons.data_usage, Colors.blue, 
                        _buildRawData(detailData!['raw_data'])),

                      // 2. Normalisasi
                      _buildStepCard("2. Matriks Normalisasi (R)", 
                        Icons.calculate, Colors.orange, 
                        _buildMatrixRow(detailData!['normalisasi'])),

                      // 3. Terbobot
                      _buildStepCard("3. Matriks Terbobot (Y)", 
                        Icons.line_weight, Colors.purple, 
                        _buildMatrixRow(detailData!['terbobot'])),

                      // 4. Jarak Solusi
                      _buildStepCard("4. Jarak Solusi (D)", 
                        Icons.compare_arrows, Colors.teal, 
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("D+ (Jarak Ideal Positif): ${detailData!['jarak_positif']}"),
                            Text("D- (Jarak Ideal Negatif): ${detailData!['jarak_negatif']}"),
                          ],
                        )),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blueAccent,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Text("SKOR PREFERENSI (V)", style: TextStyle(color: Colors.white70, fontSize: 14)),
          
          // --- BAGIAN YANG DIUBAH (Pembulatan 4 Angka) ---
          Text(
            double.parse(detailData!['skor_akhir'].toString()).toStringAsFixed(4),
            style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)
          ),
          // ------------------------------------------------
          
          SizedBox(height: 5),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
            child: Text("Nilai Akhir", style: TextStyle(color: Colors.white, fontSize: 12)),
          )
        ],
      ),
    );
  }

  Widget _buildStepCard(String title, IconData icon, Color color, Widget content) {
    return Card(
      margin: EdgeInsets.only(bottom: 15),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: color),
              SizedBox(width: 10),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
            ]),
            Divider(),
            content
          ],
        ),
      ),
    );
  }

  Widget _buildRawData(Map<String, dynamic> raw) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: raw.entries.map((e) => 
        Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(e.key, style: TextStyle(color: Colors.grey[600])),
              Text("${e.value}", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        )
      ).toList(),
    );
  }

  Widget _buildMatrixRow(List<dynamic> list) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: list.map((val) => 
      Column(
        children: [
          // Tambahkan logika ini: Jika val angka, bulatkan 4 desimal
          Text(
            (val is double || val is int) 
                ? double.parse(val.toString()).toStringAsFixed(4) 
                : val.toString(), 
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)
          ),
          // ...
        ],
      )
    ).toList(),
  );
}
}