import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';
import '../../../../core/error/failures.dart';

// Using flutter_better_auth SDK directly - no need for custom repository
// The SDK handles all the API calls internally

final currentUserProvider = NotifierProvider<AuthController, AsyncValue<UserEntity?>>(() {
  return AuthController();
});

class AuthController extends Notifier<AsyncValue<UserEntity?>> {
  @override
  AsyncValue<UserEntity?> build() {
    // Start with no user - session will be checked by BetterAuthConsumer in UI
    return const AsyncValue.data(null);
  }

  // Note: We'll need to access the client through BetterAuthConsumer in the UI
  // For now, we'll keep the provider structure but use the SDK in the UI layer

  Future<void> loadCurrentUser() async {
    // This will be called from UI using BetterAuthConsumer
    // For now, just set to null - session will be managed by the SDK
    state = const AsyncValue.data(null);
  }

  void setUser(UserEntity? user) {
    state = AsyncValue.data(user);
  }
  
  void setLoading() {
    state = const AsyncValue.loading();
  }
  
  void setError(Failure failure) {
    state = AsyncValue.error(failure, StackTrace.current);
  }

  void clearUser() {
    state = const AsyncValue.data(null);
  }
  
  // Note: signUp and signOut should be called directly from UI using BetterAuthConsumer
  // These are placeholder methods to maintain compatibility
  Future<void> signUp(
    String name,
    String email,
    String password,
    String phone,
    String username,
  ) async {
    // This should be called from UI using BetterAuthConsumer
    // Keeping for compatibility
    throw UnimplementedError('Use BetterAuthConsumer in UI to call client.signUp.email()');
  }
  
  Future<void> signOut() async {
    // This should be called from UI using BetterAuthConsumer
    // Keeping for compatibility
    throw UnimplementedError('Use BetterAuthConsumer in UI to call client.signOut()');
  }
}
