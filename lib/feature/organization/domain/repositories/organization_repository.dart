import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/organization_entity.dart';

abstract class OrganizationRepository {
  Future<Either<Failure, OrganizationListEntity>> getOrganizations();
  Future<Either<Failure, Unit>> switchOrganization(String organizationId);
}