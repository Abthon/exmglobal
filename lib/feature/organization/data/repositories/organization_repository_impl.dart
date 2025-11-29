import 'package:dartz/dartz.dart';
import 'package:exmglobal/feature/organization/data/datasource/organization_remote_data_source.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/organization_entity.dart';
import '../../domain/repositories/organization_repository.dart';
import '../model/organization_model.dart';

// Extension for mapping (part of the data layer implementation)
extension OrganizationModelMapper on Organization {
  OrganizationEntity toEntity() {
    return OrganizationEntity(
      id: this.id,
      name: name,
      logoUrl: logo,
    );
  }
}

class OrganizationRepositoryImpl implements OrganizationRepository {
  final OrganizationRemoteDataSource _remoteDataSource;

  OrganizationRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, OrganizationListEntity>> getOrganizations() async {
    final result = await _remoteDataSource.getOrganizations();
    
    return result.fold(
      (failure) => Left(failure),
      (responseModel) {
        final entities = responseModel.organizations.map((m) => m.toEntity()).toList();
        
        return Right(OrganizationListEntity(
          organizations: entities,
          activeOrganizationId: responseModel.activeOrganizationId,
        ));
      },
    );
  }

  @override
  Future<Either<Failure, Unit>> switchOrganization(String organizationId) async {
    // Passes the request to the data source which handles the API call
    return await _remoteDataSource.switchOrganization(organizationId);
  }
}