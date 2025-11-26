// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'organization_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Organization _$OrganizationFromJson(Map<String, dynamic> json) => Organization(
  id: json['id'] as String,
  name: json['name'] as String,
  slug: json['slug'] as String?,
  logo: json['logo'] as String?,
  email: json['email'] as String?,
);

Map<String, dynamic> _$OrganizationToJson(Organization instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'logo': instance.logo,
      'email': instance.email,
    };

OrganizationListResponse _$OrganizationListResponseFromJson(
  Map<String, dynamic> json,
) => OrganizationListResponse(
  organizations:
      (json['organizations'] as List<dynamic>)
          .map((e) => Organization.fromJson(e as Map<String, dynamic>))
          .toList(),
  activeOrganizationId: json['activeOrganizationId'] as String?,
);

Map<String, dynamic> _$OrganizationListResponseToJson(
  OrganizationListResponse instance,
) => <String, dynamic>{
  'organizations': instance.organizations,
  'activeOrganizationId': instance.activeOrganizationId,
};
