// COMMENTED OUT - MIGRATING TO flutter_better_auth SDK
// import 'package:dartz/dartz.dart';
// import '../../../../core/error/failures.dart';
// import '../../../../core/storage/secure_storage_service.dart';
// import '../../domain/entities/user_entity.dart';
// import '../../domain/repositories/auth_repository.dart';
// import '../datasources/auth_remote_data_source.dart';

// class AuthRepositoryImpl implements AuthRepository {
//   final AuthRemoteDataSource _remoteDataSource;
//   final SecureStorageService _secureStorage;

//   AuthRepositoryImpl(this._remoteDataSource, this._secureStorage);

//   @override
//   Future<Either<Failure, UserEntity>> signIn(String email, String password) async {
//     final result = await _remoteDataSource.signIn(email, password);
//     return result.fold(
//       (failure) => Left(failure),
//       (authResponse) async {
//         if (authResponse.user == null) {
//           return Left(Failure.unknown(message: 'No user data received'));
//         }
//         
//         // Debug: Log the full response structure
//         print('🔍 Login Response Debug:');
//         print('  - User: ${authResponse.user?.email}');
//         print('  - Token: ${authResponse.token}');
//         print('  - Session: ${authResponse.session?.token}');
//         
//         // Note: Token extraction and storage is now handled by SessionTokenInterceptor
//         
//         return Right(authResponse.user!.toEntity());
//       },
//     );
//   }

//   @override
//   Future<Either<Failure, UserEntity>> signUp(
//     String name, String email, String password, String phone, String username) async {
//     final result = await _remoteDataSource.signUp(name, email, password, phone, username);
//     return result.fold(
//       (failure) => Left(failure),
//       (authResponse) async {
//         if (authResponse.user == null) {
//           return Left(Failure.unknown(message: 'No user data received'));
//         }
//         
//         // Store the session token if present
//         if (authResponse.token != null && authResponse.token!.isNotEmpty) {
//           await _secureStorage.saveSessionToken(authResponse.token!);
//           print('Session token stored after signup: ${authResponse.token}');
//         }
//         
//         return Right(authResponse.user!.toEntity());
//       },
//     );
//   }

//   @override
//   Future<Either<Failure, Unit>> signOut() async {
//     // Clear the session token from secure storage
//     await _secureStorage.deleteSessionToken();
//     return await _remoteDataSource.signOut();
//   }

//   @override
//   Future<Either<Failure, UserEntity>> getCurrentUser() async {
//     // For now, return null - no session endpoint yet
//     // You can add a session check endpoint later
//     return Left(Failure.authentication(message: 'No active session'));
//   }
// }
