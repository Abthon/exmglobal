import 'package:dio/dio.dart';
import 'package:exmglobal/feature/organization/data/model/organization_model.dart';
import 'package:retrofit/retrofit.dart';
import '../../feature/auth/data/models/auth_response_model.dart';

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
  @POST('/mobile/organization/switch')
  Future<void> switchOrganization(@Body() Map<String, String> body);
}
