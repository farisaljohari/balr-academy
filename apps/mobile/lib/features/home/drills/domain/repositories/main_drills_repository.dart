import '../entities/main_drill.dart';

abstract class MainDrillsRepository {
  Future<List<MainDrill>> getMainDrills();
  Future<List<Map<String, dynamic>>> getDrillsForMain(String mainId);
}
