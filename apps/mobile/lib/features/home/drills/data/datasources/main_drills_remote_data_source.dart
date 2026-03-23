import '../../../../../services/api/http_service.dart';
import '../../../../../services/api_endpoint.dart';

class MainDrillsRemoteDataSource {
  final HTTPService _httpService = HTTPService();

  Future<List<Map<String, dynamic>>> fetchMainDrillsRaw() async {
    try {
      final response = await _httpService.client.get(ApiEndpoints.getDrillCategories);

      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        // Convert to format expected by the app
        return data.map((category) {
          return {
            'Id': category['uuid'],
            'Image': category['image'],
            'Title': category['title'],
          };
        }).toList();
      }

      return [];
    } catch (e) {
      print('Error fetching drill categories: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchDrillsByMainId(String mainId) async {
    try {
      final response = await _httpService.client.get(
        ApiEndpoints.getDrillsByCategory(mainId),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        // Convert to format expected by the app
        return data.map((drill) {
          return {
            'id': drill['uuid'],
            'image': drill['image'],
            'title': drill['title'],
            'videoUrl': drill['videoUrl'] ?? '',
            'touches': drill['touches'] ?? '',
            'reps': drill['reps'] ?? '',
            'time': drill['time'] ?? '',
            'timeUnit': drill['timeUnit'] ?? '',
            'distanceMeters': drill['distanceMeters'],
            'distanceFeet': drill['distanceFeet'],
            'level': drill['level'] ?? '',
            'improves': drill['improves'] ?? [],
            'equipment': drill['equipment'] ?? [],
            'showTitle': drill['showTitle'] ?? true,
            'drillType': drill['drillType'] ?? '',
            'timerPerRep': drill['timerPerRep'],
            'breakTimeBetweenReps': drill['breakTimeBetweenReps'] ?? 10,
            'drillSubtype': drill['drillSubtype'] ?? 'normal',
            'numberOfShoots': drill['numberOfShoots'],
            'targetGoals': drill['targetGoals'],
            'createdAt': drill['createdAt'] ?? '',
          };
        }).toList();
      }

      return [];
    } catch (e) {
      print('Error fetching drills for category $mainId: $e');
      return [];
    }
  }
}
