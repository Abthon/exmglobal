import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import 'package:exmglobal/core/error/failures.dart';
import 'package:exmglobal/feature/farmer/data/model/farmer_model.dart';
import 'package:exmglobal/core/network/api_service.dart';

class FarmerRemoteDataSource {
  final ApiService _apiService;

  FarmerRemoteDataSource(this._apiService);

  Future<Either<Failure, List<FarmerModel>>> getFarmers({String? search}) async {
    try {
      final response = await _apiService.getFarmers(search);
      return Right(response.farmers);
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response!.data['error'] ?? e.message ?? 'Failed to fetch farmers')
          : e.message ?? 'Failed to fetch farmers';
      return Left(Failure.network(message: errorMsg));
    } catch (e) {
      return Left(Failure.network(message: e.toString()));
    }
  }

  Future<Either<Failure, String>> uploadImage(File file, {required String refId}) async {
    try {
      // Using 'user' as tableName, 'profile' as folder as per instructions
      final response = await _apiService.uploadFile(
        "user", 
        refId, 
        "profile", 
        file
      );
      return Right(response.fileUrl);
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response!.data['error'] ?? e.message ?? 'Failed to upload image')
          : e.message ?? 'Failed to upload image';
      return Left(Failure.network(message: errorMsg));
    } catch (e) {
      return Left(Failure.network(message: e.toString()));
    }
  }

  Future<Either<Failure, FarmerModel>> addFarmer(Map<String, dynamic> farmerData) async {
    try {
      final response = await _apiService.addFarmer(farmerData);
      return Right(response.farmer);
    } on DioException catch (e) {
      final errorMsg = e.response?.data is Map
          ? (e.response!.data['error'] ?? e.message ?? 'Failed to add farmer')
          : e.message ?? 'Failed to add farmer';
      return Left(Failure.network(message: errorMsg));
    } catch (e) {
      return Left(Failure.network(message: e.toString()));
    }
  }
}
