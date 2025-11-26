// COMMENTED OUT - MIGRATING TO flutter_better_auth SDK
// import 'package:dartz/dartz.dart';
// import 'package:dio/dio.dart';
// import '../../../../core/error/failures.dart' as app_failures;
// import '../../../../core/network/api_service.dart';
// import '../models/auth_response_model.dart';

// class AuthRemoteDataSource {
//   final ApiService _apiService;

//   AuthRemoteDataSource(this._apiService);

//   Future<Either<app_failures.Failure, AuthResponseModel>> signIn(
//       String email, String password) async {
//     try {
//       final response = await _apiService.login({
//         'email': email,
//         'password': password,
//       });
//       print('SignIn: Success - User: ${response.user?.email}');
//       return Right(response);
//       
//     } on DioException catch (e) {
//       print('SignIn DioException: ${e.message}');
//       print('Response: ${e.response?.data}');
//       
//       if (e.response?.statusCode == 401) {
//         return Left(app_failures.Failure.authentication(
//           message: 'Invalid email or password',
//         ));
//       }
//       
//       final errorMsg = e.response?.data is Map
//           ? (e.response!.data['error'] ?? e.message ?? 'Login failed')
//           : e.message ?? 'Login failed';
//           
//       return Left(app_failures.Failure.network(message: errorMsg));
//       
//     } catch (e, stackTrace) {
//       print('SignIn Error: $e');
//       print('StackTrace: $stackTrace');
//       return Left(app_failures.Failure.network(
//         message: "Network error: ${e.toString()}",
//       ));
//     }
//   }

//   Future<Either<app_failures.Failure, AuthResponseModel>> signUp(
//       String name,
//       String email,
//       String password,
//       String phone,
//       String username) async {
//     try {
//       print('SignUp: Attempting - name: $name, email: $email, phone: $phone, username: $username');

//       final response = await _apiService.signUp({
//         'name': name,
//         'email': email,
//         'password': password,
//         'phone': phone,
//         'username': username,
//       });

//       print('SignUp: Success - User: ${response.user?.email}');
//       return Right(response);
//       
//     } on DioException catch (e) {
//       print('SignUp DioException: ${e.message}');
//       print('Response: ${e.response?.data}');
//       
//       if (e.response?.statusCode == 400) {
//         final errorData = e.response?.data;
//         if (errorData is Map && errorData['details'] != null) {
//           // Handle validation errors
//           final details = errorData['details'] as Map;
//           final firstError = details.values.first;
//           final errorMsg = firstError is List ? firstError.first : firstError.toString();
//           return Left(app_failures.Failure.validation(message: errorMsg));
//         }
//       }
//       
//       final errorMsg = e.response?.data is Map
//           ? (e.response!.data['error'] ?? e.message ?? 'Sign up failed')
//           : e.message ?? 'Sign up failed';
//           
//       return Left(app_failures.Failure.network(message: errorMsg));
//       
//     } catch (e, stackTrace) {
//       print('SignUp Error: $e');
//       print('StackTrace: $stackTrace');
//       return Left(app_failures.Failure.network(
//         message: "Network error: ${e.toString()}",
//       ));
//     }
//   }

//   Future<Either<app_failures.Failure, Unit>> signOut() async {
//     try {
//       await _apiService.signOut();
//       return const Right(unit);
//     } catch (e) {
//       print('SignOut Error: $e');
//       return Left(app_failures.Failure.unknown(
//         message: "Sign out failed: ${e.toString()}",
//       ));
//     }
//   }
// }
