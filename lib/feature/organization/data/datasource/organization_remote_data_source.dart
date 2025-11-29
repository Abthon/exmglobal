import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart' as app_failures;
import '../../../../core/network/api_service.dart';
import '../model/organization_model.dart'; // Ensure this path is correct

class OrganizationRemoteDataSource {
  final ApiService _apiService;

  OrganizationRemoteDataSource(this._apiService);

  Future<Either<app_failures.Failure, OrganizationListResponse>> getOrganizations() async {
    try {
      print('Fetching organizations...');
      final response = await _apiService.getOrganizations();
      print('Organizations fetched successfully: ${response.organizations.length} orgs');
      return Right(response);
    } on DioException catch (e) {
      print('GetOrganizations DioException: ${e.message}');
      print('Response data: ${e.response?.data}');
      
      final errorMsg = e.response?.data is Map
          ? (e.response!.data['error'] ?? e.message ?? 'Failed to fetch organizations')
          : e.message ?? 'Failed to fetch organizations';
          
      return Left(app_failures.Failure.network(message: errorMsg));
    } catch (e, stackTrace) {
      print('GetOrganizations Error: $e');
      print('StackTrace: $stackTrace');
      return Left(app_failures.Failure.network(
        message: "Network error: ${e.toString()}",
      ));
    }
  }

  Future<Either<app_failures.Failure, Unit>> switchOrganization(String organizationId) async {
    try {
      // Pass the required body map to the ApiService
      await _apiService.switchOrganization({'organizationId': organizationId});
      return const Right(unit);
    } on DioException catch (e) {
      print('SwitchOrganization DioException: ${e.message}');

      final errorMsg = e.response?.data is Map
          ? (e.response!.data['error'] ?? e.message ?? 'Failed to switch organization')
          : e.message ?? 'Failed to switch organization';
          
      return Left(app_failures.Failure.network(message: errorMsg));
    } catch (e, stackTrace) {
      print('SwitchOrganization Error: $e');
      print('StackTrace: $stackTrace');
      return Left(app_failures.Failure.network(
        message: "Network error: ${e.toString()}",
      ));
    }
  }
}