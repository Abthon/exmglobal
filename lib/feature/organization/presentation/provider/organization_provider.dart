import 'package:exmglobal/core/network/dio_provider.dart';
// Note: Assuming the correct path for OrganizationRemoteDataSource is provided
import 'package:exmglobal/feature/organization/data/datasource/organization_remote_data_source.dart'; 
import 'package:exmglobal/feature/organization/data/repositories/organization_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/organization_repository.dart'; 
import '../../domain/entities/organization_entity.dart'; 


// 1. Remote Data Source Provider (No change needed)
final companyRemoteDataSourceProvider = Provider<OrganizationRemoteDataSource>((ref) {
 // Assuming 'apiServiceProvider' gives you the ApiService instance
 final apiService = ref.read(apiServiceProvider); 
 return OrganizationRemoteDataSource(apiService);
});

// 2. Repository Provider (No change needed)
final organizationRepositoryProvider = Provider<OrganizationRepository>((ref) {
 final dataSource = ref.read(companyRemoteDataSourceProvider);
 return OrganizationRepositoryImpl(dataSource);
});

// 3. Data Provider (The state that refreshes on switch - No change needed)
final organizationListProvider = FutureProvider<OrganizationListEntity>((ref) async {
 final repo = ref.read(organizationRepositoryProvider);
 final result = await repo.getOrganizations();
 
 // Convert Either<Failure, Entity> to standard Future behavior
 return result.fold(
  (failure) => Future.error(failure.message), 
  (entity) => entity, 
 );
});


// 4. Controller (Handles the side-effect/action of switching - REFACTORED)
class OrganizationController extends Notifier<AsyncValue<void>> {
  // 1. Declare the dependency field
  late final OrganizationRepository _repo;

  // 2. The build method replaces the constructor in NotifierProvider
  @override
  AsyncValue<void> build() {
    // Get the dependency and initialize the field
    _repo = ref.watch(organizationRepositoryProvider);

    // Return the initial state
    return const AsyncData(null);
  }

 Future<void> switchOrganization(String organizationId) async {
  state = const AsyncLoading();
  try {
   final result = await _repo.switchOrganization(organizationId);
   
   // Handle potential failure from the switch request
   result.fold(
    (failure) => throw failure.message,
    (_) => null,
   );

   // Successfully switched: invalidate the data provider to force a refresh
   ref.invalidate(organizationListProvider);
   
   state = const AsyncData(null);
  } catch (e, stack) {
   state = AsyncError(e, stack);
   // Log or handle the error
  }
 }
}

// 5. The NotifierProvider definition (REFACTORED)
final organizationControllerProvider = NotifierProvider<OrganizationController, AsyncValue<void>>(
  // We simply pass the constructor reference (OrganizationController.new)
  OrganizationController.new, 
);