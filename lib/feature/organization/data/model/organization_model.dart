import 'package:json_annotation/json_annotation.dart';

part 'organization_model.g.dart'; // Run build_runner to generate this

@JsonSerializable()
class Organization {
  final String id;
  final String name;
  final String? slug;
  final String? logo; // Assuming URL string or null
  final String? email;

  Organization({
    required this.id,
    required this.name,
    this.slug,
    this.logo,
    this.email,
  });

  factory Organization.fromJson(Map<String, dynamic> json) => _$OrganizationFromJson(json);
  Map<String, dynamic> toJson() => _$OrganizationToJson(this);
}

@JsonSerializable()
class OrganizationListResponse {
  final List<Organization> organizations;
  final String? activeOrganizationId;

  OrganizationListResponse({
    required this.organizations,
    this.activeOrganizationId,
  });

  factory OrganizationListResponse.fromJson(Map<String, dynamic> json) => _$OrganizationListResponseFromJson(json);
}