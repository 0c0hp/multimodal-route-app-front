import 'package:dio/dio.dart';
import '../models/route_model.dart';
import '../../../../app/config/app_constants.dart';

class RouteApi {
  final Dio dio;

  RouteApi(this.dio);

  Future<List<RouteModel>> searchRoute({
    required LocationModel origin,
    required LocationModel destination,
    required RouteMode mode,
  }) async {
    final response = await dio.post(
      '/routes/search',
      data: {
        'origin': origin.toJson(),
        'destination': destination.toJson(),
        'mode': mode.toString().split('.').last,
      },
    );

    final List<dynamic> data = response.data['data']['routes'];
    return data.map((json) => RouteModel.fromJson(json)).toList();
  }

  Future<RouteModel> getRouteDetail(String routeId) async {
    final response = await dio.get('/routes/$routeId');
    return RouteModel.fromJson(response.data['data']);
  }
}