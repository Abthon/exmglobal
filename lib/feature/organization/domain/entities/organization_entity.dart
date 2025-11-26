import '../../data/model/organization_model.dart'; 

class OrganizationEntity {
  final String id;
  final String name;
  final String? logoUrl;

  OrganizationEntity({required this.id, required this.name, this.logoUrl});
}

class OrganizationListEntity {
  final List<OrganizationEntity> organizations;
  final String? activeOrganizationId;

  OrganizationListEntity({required this.organizations, this.activeOrganizationId});
}