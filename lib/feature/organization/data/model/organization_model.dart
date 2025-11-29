import 'package:json_annotation/json_annotation.dart';

part 'organization_model.g.dart'; // Run build_runner to generate this

@JsonSerializable()
class Organization {
  final String id;
  final String name;
  final String? slug;
  final String? logo; // URL string or null
  final String? email;

  Organization({
    required this.id,
    required this.name,
    this.slug,
    this.logo,
    this.email,
  });

  factory Organization.fromJson(Map<String, dynamic> json) {
    // Handle logo field - can be string or object with 'url' property
    String? logoUrl;
    final logoField = json['logo'];
    if (logoField is String) {
      logoUrl = logoField.isEmpty ? null : logoField;
    } else if (logoField is Map<String, dynamic>) {
      logoUrl = logoField['url'] as String?;
    }

    return Organization(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String?,
      logo: logoUrl,
      email: json['email'] as String?,
    );
  }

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

  factory OrganizationListResponse.fromJson(Map<String, dynamic> json) {
    // Handle the nested data structure from backend
    final data = json['data'] as Map<String, dynamic>?;
    
    if (data != null) {
      // Backend returns: { data: { organizations: [...], activeOrganizationId: "..." } }
      // Check for 'organizations' (new format) or 'userOrganizations' (old format fallback)
      final orgsList = (data['organizations'] ?? data['userOrganizations']) as List<dynamic>?;
      
      // Check for direct activeOrganizationId (new format) or inside session/userSession (old format)
      String? activeId = data['activeOrganizationId'] as String?;
      if (activeId == null) {
        // Try 'session' first, then 'userSession'
        final sessionObj = (data['session'] ?? data['userSession']) as Map<String, dynamic>?;
        if (sessionObj != null) {
          activeId = sessionObj['activeOrganizationId'] as String?;
        }
      }
      
      return OrganizationListResponse(
        organizations: orgsList?.map((e) => Organization.fromJson(e as Map<String, dynamic>)).toList() ?? [],
        activeOrganizationId: activeId,
      );
    }
    
    // Fallback to standard format if data is not nested
    return _$OrganizationListResponseFromJson(json);
  }
}