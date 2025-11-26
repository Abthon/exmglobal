import 'package:exmglobal/feature/organization/domain/entities/organization_entity.dart';
import 'package:exmglobal/feature/organization/presentation/provider/organization_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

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
        // Find the active organization entity
        final OrganizationEntity activeOrg = data.organizations.firstWhere(
          (org) => org.id == data.activeOrganizationId,
          orElse: () => data.organizations.first,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER (ALWAYS VISIBLE) ---
            InkWell(
              // Disable tap if a switch is already in progress
              onTap: switchState.isLoading ? null : () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: _buildOrganizationHeader(activeOrg, switchState.isLoading, _isExpanded),
            ),

            // --- DROPDOWN LIST (EXPANDABLE) ---
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _isExpanded
                  ? _buildOrganizationList(data, activeOrg)
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }

  // Helper to build the main active organization display
  Widget _buildOrganizationHeader(OrganizationEntity activeOrg, bool isLoading, bool isExpanded) {
    // [Implementation details for the header UI... same as before]
    return Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: isExpanded ? Colors.black.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Logo / Avatar
            Container(
              height: 40,
              width: 40,
              // ... avatar logic using activeOrg.logoUrl ...
            ),
            const SizedBox(width: 12),
            // Org Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activeOrg.name, style: GoogleFonts.delius(fontSize: 16, fontWeight: FontWeight.w600)),
                  Text("Active Organization", style: GoogleFonts.delius(fontSize: 10, color: Colors.black54)),
                ],
              ),
            ),
            // Spinner or Chevron
            if (isLoading)
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
            else
              Icon(
                isExpanded ? Icons.keyboard_arrow_up : Icons.chevron_left_outlined,
                color: Colors.black45,
                size: 20,
              ),
          ],
        ),
      );
  }


  // Helper to build the selectable list of organizations
  Widget _buildOrganizationList(OrganizationListEntity data, OrganizationEntity activeOrg) {
    return Container(
      // ... dropdown container decoration ...
      child: Column(
        children: data.organizations.map((org) {
          final isActive = org.id == activeOrg.id;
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
                  // ... logo/name display for the item ...
                  Expanded(
                    child: Text(
                      org.name,
                      style: GoogleFonts.delius(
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
      ),
    );
  }
}