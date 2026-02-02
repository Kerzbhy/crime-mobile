class MapPoint {
  final int clusterId;
  final String kecamatan;
  final double lat;
  final double lng;
  final String jenis;
  final double rugi;
  final String status;

  MapPoint({
    required this.clusterId,
    required this.kecamatan,
    required this.lat,
    required this.lng,
    required this.jenis,
    required this.rugi,
    required this.status,
  });

  // Fungsi Factory: Mengubah JSON menjadi Object MapPoint
  factory MapPoint.fromJson(Map<String, dynamic> json) {
    return MapPoint(
      clusterId: int.parse(json['cluster_id'].toString()), // Pastikan jadi int
      kecamatan: json['kecamatan'] ?? '-',
      // Parse double agar aman jika API kirim string atau int
      lat: double.parse(json['lat'].toString()),
      lng: double.parse(json['lng'].toString()),
      jenis: json['jenis'] ?? '-',
      rugi: double.parse(json['rugi'].toString()),
      status: json['status'] ?? 'Unknown',
    );
  }
}