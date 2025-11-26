import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signIn(String email, String password);
  Future<Either<Failure, UserEntity>> signUp(
      String name, String email, String password, String phone, String username);
  Future<Either<Failure, Unit>> signOut();
  Future<Either<Failure, UserEntity>> getCurrentUser();
}
