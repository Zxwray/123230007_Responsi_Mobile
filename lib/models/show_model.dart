import 'package:hive/hive.dart';

part 'show_model.g.dart';

@HiveType(typeId: 0)
class ShowModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double? rating;

  @HiveField(3)
  final String? imageUrl;

  @HiveField(4)
  final List<String> genres;

  @HiveField(5)
  final String? summary;

  ShowModel({
    required this.id,
    required this.name,
    this.rating,
    this.imageUrl,
    required this.genres,
    this.summary,
  });

  factory ShowModel.fromJson(Map<String, dynamic> json) {
    return ShowModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      rating: json['rating']?['average']?.toDouble(),
      imageUrl: json['image']?['medium'],
      genres: List<String>.from(json['genres'] ?? []),
      summary: json['summary'],
    );
  }
}
