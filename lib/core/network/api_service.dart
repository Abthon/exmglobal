import 'dart:io';
import 'package:dio/dio.dart';
import 'package:exmglobal/feature/organization/data/model/organization_model.dart';
import 'package:retrofit/retrofit.dart';
import '../../feature/auth/data/models/auth_response_model.dart';
import '../../feature/farmer/data/model/farmer_model.dart';

part 'api_service.g.dart';

@RestApi()
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  @POST('/api/mobile/user/login')
  Future<AuthResponseModel> login(@Body() Map<String, dynamic> body);

  @POST('/api/mobile/user/signup')
  Future<AuthResponseModel> signUp(@Body() Map<String, dynamic> body);

  @POST('apim/sign-out')
  Future<void> signOut();

  // Fetch list of orgs and the active ID
  @GET('/api/mobile/organization')
  Future<OrganizationListResponse> getOrganizations();

  // Switch active organization
  @POST('/api/mobile/organization/switch')
  Future<void> switchOrganization(@Body() Map<String, String> body);

  // --- FARMER ENDPOINTS ---
  
  @GET('/api/mobile/farmers')
  Future<FarmerListResponse> getFarmers(@Query("search") String? search);

  @POST('/api/mobile/farmers/add')
  Future<FarmerResponse> addFarmer(@Body() Map<String, dynamic> body);

  @POST('/api/mobile/upload')
  @MultiPart()
  Future<UploadResponse> uploadFile(
    @Part(name: "tableName") String tableName,
    @Part(name: "refId") String refId,
    @Part(name: "folder") String folder,
    @Part(name: "file") File file,
  );
}

class UploadResponse {
  final String fileUrl;
  final String filename;

  UploadResponse({required this.fileUrl, required this.filename});

  factory UploadResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return UploadResponse(
      fileUrl: data['fileUrl'],
      filename: data['filename'],
    );
  }
}

