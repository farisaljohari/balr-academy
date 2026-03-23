import 'package:balr_mobile_app/services/api/http_interceptor.dart';
import 'package:balr_mobile_app/services/api/http_service.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';


final GetIt serviceLocator = GetIt.instance;
void initialSetup() {
  serviceLocator.registerSingleton<HTTPInterceptor>(HTTPInterceptor());
  serviceLocator.registerSingleton<Dio>(HTTPService.setupDioClient());
}
