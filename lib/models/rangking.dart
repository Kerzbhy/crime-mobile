class RankingItem {
  final String kecamatan;
  final double skor;
  final String label;

  RankingItem({
    required this.kecamatan,
    required this.skor,
    required this.label,
  });

  factory RankingItem.fromJson(Map<String, dynamic> json) {
    return RankingItem(
      kecamatan: json['kecamatan'] ?? '-',
      // Parsing skor dengan aman
      skor: double.parse(json['skor'].toString()), 
      label: json['label'] ?? '-',
    );
  }
}