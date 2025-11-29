//import 'package:dartz/dartz.dart';
//import '../../../../core/error/failures.dart';
//import '../../domain/entities/user_entity.dart';
//import '../../domain/repositories/auth_repository.dart';
//import '../datasources/better_auth_data_source.dart';

//class BetterAuthRepositoryImpl implements AuthRepository {
//  final BetterAuthDataSource _dataSource;

//  BetterAuthRepositoryImpl(this._dataSource);

//  @override
//  Future<Either<Failure, UserEntity>> signIn(String email, String password) async {
//    final result = await _dataSource.signIn(email, password);
//    return result.fold(
//      (failure) => Left(failure),
//      (authResponse) {
//        if (authResponse.user == null) {
//          return Left(Failure.unknown(message: 'No user data received'));
//        }
//        return Right(authResponse.user!.toEntity());
//      },
//    );
//  }

//  @override
//  Future<Either<Failure, UserEntity>> signUp(
//    String name,
//    String email,
//    String password,
//    String phone,
//    String username,
//  ) async {
//    final result = await _dataSource.signUp(name, email, password, phone, username);
//    return result.fold(
//      (failure) => Left(failure),
//      (authResponse) {
//        if (authResponse.user == null) {
//          return Left(Failure.unknown(message: 'No user data received'));
//        }
//        return Right(authResponse.user!.toEntity());
//      },
//    );
//  }

//  @override
//  Future<Either<Failure, Unit>> signOut() async {
//    return await _dataSource.signOut();
//  }

//  @override
//  Future<Either<Failure, UserEntity>> getCurrentUser() async {
//    final result = await _dataSource.getSession();
//    return result.fold(
//      (failure) => Left(failure),
//      (authResponse) {
//        if (authResponse.user == null) {
//          return Left(Failure.authentication(message: 'No active session'));
//        }
//        return Right(authResponse.user!.toEntity());
//      },
//    );
//  }
//}
