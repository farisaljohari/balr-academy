import '../../domain/entities/main_drill.dart';

class MainDrillModel {
  final String id;
  final String image;
  final String title;

  const MainDrillModel({
    required this.id,
    required this.image,
    required this.title,
  });

  factory MainDrillModel.fromJson(Map<String, dynamic> json) => MainDrillModel(
    id: (json['Id'] ?? json['id']).toString(),
    image: (json['Image'] ?? json['image'] ?? '').toString(),
    title: (json['Title'] ?? json['title'] ?? '').toString(),
  );

  Map<String, dynamic> toJson() => {'Id': id, 'Image': image, 'Title': title};

  MainDrill get entity => MainDrill(id: id, image: image, title: title);
}
