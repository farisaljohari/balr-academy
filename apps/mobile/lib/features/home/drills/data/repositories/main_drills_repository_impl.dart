import '../../domain/entities/main_drill.dart';
import '../../domain/repositories/main_drills_repository.dart';
import '../datasources/main_drills_remote_data_source.dart';
import '../models/main_drill_model.dart';

class MainDrillsRepositoryImpl implements MainDrillsRepository {
  final MainDrillsRemoteDataSource remote;

  MainDrillsRepositoryImpl({MainDrillsRemoteDataSource? remote})
    : remote = remote ?? MainDrillsRemoteDataSource();

  @override
  Future<List<MainDrill>> getMainDrills() async {
    final list = await remote.fetchMainDrillsRaw();
    return list.map((e) => MainDrillModel.fromJson(e).entity).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getDrillsForMain(String mainId) async {
    return await remote.fetchDrillsByMainId(mainId);
  }
}
