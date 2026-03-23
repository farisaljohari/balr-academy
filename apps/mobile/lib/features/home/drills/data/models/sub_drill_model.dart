class SubDrillModel {
  final String id;
  final String image;
  final String title;
  final int balls; // ممكن تكون 0..N
  final int walls; // ممكن تكون 0..N

  const SubDrillModel({
    required this.id,
    required this.image,
    required this.title,
    required this.balls,
    required this.walls,
  });

  factory SubDrillModel.fromJson(Map<String, dynamic> json) {
    int _asInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is bool) return v ? 1 : 0;
      return int.tryParse(v.toString()) ?? 0;
    }

    return SubDrillModel(
      id: (json['Id'] ?? json['id'] ?? '').toString(),
      image: (json['Image'] ?? json['image'] ?? '').toString(),
      title: (json['Title'] ?? json['title'] ?? '').toString(),
      balls: _asInt(json['Balls'] ?? json['balls']),
      walls: _asInt(json['Walls'] ?? json['walls']),
    );
  }
}
