import 'package:exmglobal/core/constants/app_constants.dart';
import 'package:exmglobal/feature/auth/presentation/providers/auth_providers.dart';
import 'package:exmglobal/feature/organization/domain/entities/organization_entity.dart';
import 'package:exmglobal/feature/organization/presentation/provider/organization_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OrganizationSwitcher extends ConsumerStatefulWidget {
  const OrganizationSwitcher({super.key});

  @override
  ConsumerState<OrganizationSwitcher> createState() => _OrganizationSwitcherState();
}

class _OrganizationSwitcherState extends ConsumerState<OrganizationSwitcher> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    // 👈 1. WATCH the FutureProvider for the organization list data
    final orgListAsync = ref.watch(organizationListProvider);
    
    // 👈 2. WATCH the NotifierProvider state for loading/error feedback on switching
    final switchState = ref.watch(organizationControllerProvider);
    
    // 👈 3. WATCH current user for avatar
    final currentUserAsync = ref.watch(currentUserProvider);

    return orgListAsync.when(
      // --- LOADING STATE ---
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(12.0),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      // --- ERROR STATE ---
      error: (err, _) => Text(
        "Failed to load orgs: ${err.toString()}", // Show the error message from the failure
        style: TextStyle(color: Colors.red)
      ),
      // --- DATA STATE (SUCCESS) ---
      data: (data) {
        // Find the active organization entity by matching activeOrganizationId
        final OrganizationEntity? activeOrg = data.organizations.cast<OrganizationEntity?>().firstWhere(
          (org) => org?.id == data.activeOrganizationId,
          orElse: () => null,
        );

        print("the active ${activeOrg}");
        
        // Fallback to first org if no match
        final displayOrg = activeOrg ?? data.organizations.first;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end, // Align to bottom
          children: [
            // --- DROPDOWN LIST (EXPANDABLE) - Positioned above header, opens upward ---
            if (_isExpanded)
              _buildOrganizationList(data, data.activeOrganizationId),

            // --- HEADER (ALWAYS VISIBLE) ---
            InkWell(
              // Disable tap if a switch is already in progress
              onTap: switchState.isLoading ? null : () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: _buildOrganizationHeader(displayOrg, currentUserAsync, switchState.isLoading, _isExpanded),
            ),
          ],
        );
      },
    );
  }

  // Helper to build the main active organization display
  Widget _buildOrganizationHeader(OrganizationEntity activeOrg, AsyncValue currentUserAsync, bool isLoading, bool isExpanded) {
    return Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: isExpanded ? Colors.black.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // User Avatar (from current user, not org)
            currentUserAsync.when(
              data: (user) => Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(width: 1.0, color: Colors.black.withOpacity(.5)),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey.shade200,
                  image: (activeOrg.logoUrl?.isNotEmpty ?? false)
                      ? DecorationImage(
                          image: NetworkImage(AppConstants.getCdnUrl(activeOrg.logoUrl)),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: (activeOrg.logoUrl?.isEmpty ?? true)
                    ? Center(child: Text(activeOrg.name.substring(0, 1).toUpperCase()))
                    : null,
              ),
              loading: () => Container(width: 40, height: 40, decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Colors.grey.shade200), child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
              error: (_, __) => Container(width: 40, height: 40, decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Colors.grey.shade200), child: const Icon(Icons.person)),
            ),
            const SizedBox(width: 12),
            // Org Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activeOrg.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis,),
                  Text("Active Organization", style: TextStyle(fontSize: 10, color: Colors.black54)),
                ],
              ),
            ),
            // Spinner or Chevron
            if (isLoading)
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
            else
              Icon(
                isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
                color: Colors.black45,
                size: 20,
              ),
          ],
        ),
      );
  }


  // Helper to build the selectable list of organizations
  Widget _buildOrganizationList(OrganizationListEntity data, String? activeOrganizationId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Organizations list
          ...data.organizations.map((org) {
            final isActive = org.id == activeOrganizationId;
            return InkWell(
              onTap: () {
                if (!isActive) {
                  setState(() => _isExpanded = false);
                  
                  // 👈 3. READ the Notifier instance and CALL the method
                  ref.read(organizationControllerProvider.notifier)
                     .switchOrganization(org.id);
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  children: [
                    // Org Logo
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade200,
                        image: org.logoUrl != null && org.logoUrl!.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(AppConstants.getCdnUrl(org.logoUrl)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: org.logoUrl == null || org.logoUrl!.isEmpty
                          ? Center(child: Text(org.name.substring(0, 1).toUpperCase(), style: const TextStyle(fontSize: 12)))
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        org.name,
                        style: TextStyle(
                          color: isActive ? Colors.black : Colors.black54,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (isActive)
                      const Icon(Icons.check, size: 16, color: Colors.green),
                  ],
                ),
              ),
            );
          }).toList(),
          // Divider
          const Divider(height: 1),
          // Logout button
          InkWell(
            onTap: () {
              setState(() => _isExpanded = false);
              // Clear user state and navigate to login
              ref.read(currentUserProvider.notifier).clearUser();
              context.go('/login');
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.logout, size: 20, color: Colors.red),
                  const SizedBox(width: 12),
                  Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}