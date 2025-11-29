//import 'package:dartz/dartz.dart';
//import 'package:dio/dio.dart';
//import '../../../../core/error/failures.dart' as app_failures;
//import '../models/auth_response_model.dart';
//import '../models/user_model.dart';

//class BetterAuthDataSource {
//  final Dio _dio;
//  final String baseUrl;

//  BetterAuthDataSource({
//    Dio? dio,
//    this.baseUrl = '',
//  }) : _dio = dio ?? Dio() {
//    // Configure Dio to handle cookies for session management
//    _dio.options.headers['Content-Type'] = 'application/json';
//  }

//  Future<Either<app_failures.Failure, AuthResponseModel>> signIn(
//      String email, String password) async {
//    try {
//      print('SignIn: Attempting with email: $email');
      
//      final response = await _dio.post(
//        '${baseUrl}api/authdd/sign-in',
//        data: {'email': email, 'password': password},
//        options: Options(validateStatus: (status) => status! < 500),
//      );

//      print('SignIn: Status ${response.statusCode}, Data: ${response.data}');

//      if (response.statusCode != 200) {
//        final errorMsg = response.data is Map
//            ? (response.data['message'] ?? 'Authentication failed')
//            : 'Authentication failed';
//        return Left(app_failures.Failure.authentication(message: errorMsg));
//      }

//      final data = response.data;
//      if (data == null || data is! Map<String, dynamic>) {
//        return Left(app_failures.Failure.unknown(
//          message: "Invalid response format",
//        ));
//      }

//      final userData = data['user'];
//      if (userData == null) {
//        return Left(app_failures.Failure.unknown(
//          message: "No user data in response",
//        ));
//      }

//      return Right(AuthResponseModel(
//        user: UserModel.fromJson(userData as Map<String, dynamic>),
//        session: null,
//      ));
//    } on DioException catch (e) {
//      print('SignIn DioException: ${e.message}');
//      print('Response: ${e.response?.data}');
//      final errorMsg = e.response?.data is Map
//          ? (e.response!.data['message'] ?? e.message)
//          : e.message;
//      return Left(app_failures.Failure.network(message: "Network error: $errorMsg"));
//    } catch (e, stackTrace) {
//      print('SignIn Error: $e');
//      print('StackTrace: $stackTrace');
//      return Left(app_failures.Failure.network(
//        message: "Network error: ${e.toString()}",
//      ));
//    }
//  }

//  Future<Either<app_failures.Failure, AuthResponseModel>> signUp(
//      String name,
//      String email,
//      String password,
//      String phone,
//      String username) async {
//    try {
//      print(
//          'SignUp: Attempting - name: $name, email: $email, phone: $phone, username: $username');

//      final response = await _dio.post(
//        '${baseUrl}api/auth/sign-up',
//        data: {
//          'name': name,
//          'email': email,
//          'password': password,
//          'phone': phone,
//          'username': username,
//        },
//        options: Options(validateStatus: (status) => status! < 500),
//      );

//      print('SignUp: Status ${response.statusCode}, Data: ${response.data}');

//      if (response.statusCode != 200) {
//        final errorMsg = response.data is Map
//            ? (response.data['message'] ?? 'Sign up failed')
//            : 'Sign up failed';
//        return Left(app_failures.Failure.authentication(message: errorMsg));
//      }

//      final data = response.data;
//      if (data == null || data is! Map<String, dynamic>) {
//        return Left(app_failures.Failure.unknown(
//          message: "Invalid response format",
//        ));
//      }

//      final userData = data['user'];
//      if (userData == null) {
//        return Left(app_failures.Failure.unknown(
//          message: "No user data in response",
//        ));
//      }

//      return Right(AuthResponseModel(
//        user: UserModel.fromJson(userData as Map<String, dynamic>),
//        session: null,
//      ));
//    } on DioException catch (e) {
//      print('SignUp DioException: ${e.message}');
//      print('Response: ${e.response?.data}');
//      final errorMsg = e.response?.data is Map
//          ? (e.response!.data['message'] ?? e.message)
//          : e.message;
//      return Left(app_failures.Failure.network(message: "Network error: $errorMsg"));
//    } catch (e, stackTrace) {
//      print('SignUp Error: $e');
//      print('StackTrace: $stackTrace');
//      return Left(app_failures.Failure.network(
//        message: "Network error: ${e.toString()}",
//      ));
//    }
//  }

//  Future<Either<app_failures.Failure, Unit>> signOut() async {
//    try {
//      await _dio.post('${baseUrl}api/auth/sign-out');
//      return const Right(unit);
//    } catch (e) {
//      return Left(app_failures.Failure.unknown(
//        message: "Sign out failed: ${e.toString()}",
//      ));
//    }
//  }

//  Future<Either<app_failures.Failure, AuthResponseModel>> getSession() async {
//    try {
//      final response = await _dio.get(
//        '${baseUrl}api/auth/get-session',
//        options: Options(validateStatus: (status) => status! < 500),
//      );

//      if (response.statusCode != 200) {
//        return Left(app_failures.Failure.authentication(
//          message: "No active session found",
//        ));
//      }

//      final data = response.data;
//      if (data == null || data is! Map<String, dynamic>) {
//        return Left(app_failures.Failure.authentication(
//          message: "Invalid session response",
//        ));
//      }

//      final userData = data['user'];
//      if (userData == null) {
//        return Left(app_failures.Failure.authentication(
//          message: "Session exists but no user data",
//        ));
//      }

//      return Right(AuthResponseModel(
//        user: UserModel.fromJson(userData as Map<String, dynamic>),
//        session: null,
//      ));
//    } catch (e, stackTrace) {
//      print('GetSession Error: $e');
//      print('StackTrace: $stackTrace');
//      return Left(app_failures.Failure.network(
//        message: "Network error: ${e.toString()}",
//      ));
//    }
//  }
//}