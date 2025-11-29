import 'dart:math';
import 'package:exmglobal/core/constants/app_constants.dart';
import 'package:exmglobal/feature/auth/domain/entities/user_entity.dart';
import 'package:exmglobal/feature/farmer/presentation/provider/farmer_provider.dart';
import 'package:exmglobal/feature/farmer/presentation/widgets/farmers_list.dart';
import 'package:exmglobal/feature/organization/presentation/provider/organization_provider.dart';
import 'package:exmglobal/feature/home/widget/home_topbar.dart';
import 'package:exmglobal/feature/home/widget/organization_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..addListener(() {
        setState(() {});
      });

    _animation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.fastOutSlowIn));

    _scaleAnimation = Tween<double>(begin: 1, end: 0.8).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.fastOutSlowIn));
    
    // Fetch and merge server data on first load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchInitialData();
    });
  }
  
  Future<void> _fetchInitialData() async {
    try {
      final repository = ref.read(farmerRepositoryProvider);
      await repository.fetchAndMergeFromServer();
      // Refresh the list after fetching
      ref.invalidate(farmerListProvider);
      ref.invalidate(syncStatsProvider);
    } catch (e) {
      // Silently fail - user can still add farmers offline
      print('Error fetching initial data: $e');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleDrawer() {
    if (_animationController.isDismissed) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(currentUserProvider);

    return BetterAuthConsumer(
      builder: (context, client) {
        return Scaffold(
          //backgroundColor: Color(0xFF19b07c).withOpacity(.9),
          resizeToAvoidBottomInset: false,
          body: Container(
            decoration: BoxDecoration(
              //color: Color.fromARGB(255, 43, 167, 123).withOpacity(.8),
              color: Color(0xFFECECEC)
            ),
            child: Stack(
              children: [
                // Drawer Layer (Background)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.fastOutSlowIn,
                  width: 288,
                  left: _animationController.value == 0 ? -288 : 0, 
                  height: MediaQuery.of(context).size.height,
                  child: _buildDrawer(authState),
                ),
            
                // Main Screen Layer (Foreground)
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(_animation.value - 30 * _animation.value * pi / 180)
                    ..translate(_animation.value * 265, 0)
                    ..scale(_scaleAnimation.value),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: switch (authState) {
                      AsyncData(:final value) => _buildHomeContent(context, value, client),
                      AsyncError(:final error) => Scaffold(
                          body: Center(
                            child: Text('Error: $error'),
                          ),
                        ),
                      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildDrawer(AsyncValue<dynamic> authState) {
    return SafeArea(
      child: switch (authState) {
        AsyncData(:final value) => Builder(builder: (context) {
            final user = value;
            if (user == null) return const SizedBox();
            return Padding(
              padding: const EdgeInsets.only(left: 24, top: 32, bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // User Info
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(12),
                                  image: DecorationImage(
                                    image: NetworkImage(AppConstants.getCdnUrl(user.image)),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      //"Abeni",
                                      user.name,
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      user.role ?? 'User',
                                      style: TextStyle(
                                          color: Colors.black38, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 48),

                          // Menu Items
                          Text("BROWSE",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 16),
                          _DrawerListTile(
                            icon: Icons.home_outlined,
                            title: "Home",
                            onTap: () {
                              _animationController.reverse();
                            },
                          ),
                          _DrawerListTile(
                            icon: Icons.search,
                            title: "Search",
                            onTap: () {},
                          ),
                          _DrawerListTile(
                            icon: Icons.help_outline,
                            title: "Help",
                            onTap: () {},
                          ),

                          const SizedBox(height: 32),
                          
                          // Add extra padding at the bottom of scroll view
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  
                  // Organization Switcher pinned to bottom
                  const OrganizationSwitcher(),
                ],
              ),
            );
          }),
        AsyncError() =>
          const Center(child: Text("Error", style: TextStyle(color: Colors.white))),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildHomeContent(BuildContext context, dynamic user, dynamic client) {
    if (user == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Not logged in'),
              ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh both user data and farmer list
          ref.invalidate(farmerListProvider);
          
          try {
            // Fetch the session from Better Auth
            final session = await client.getSession();
            if (session.data?.user != null) {
              // Map to UserEntity
              final sessionUser = session.data!.user!;
              final userEntity = UserEntity(
                id: sessionUser.id,
                email: sessionUser.email,
                name: sessionUser.name,
                image: sessionUser.image,
              );
              // Update the provider
              ref.read(currentUserProvider.notifier).setUser(userEntity);
            }
          } catch (e) {
            print("Error refreshing session: $e");
          }
        },
        child: Column(
          children: [
            HomeTopBar(
              username: user.name.split(' ').first,
              avatarUrl: AppConstants.getCdnUrl(user.image),
              onMenuTap: _toggleDrawer,
              onSearchChanged: (value) {
                ref.read(searchQueryProvider.notifier).update(value);
              },
            ),
            // Add padding for the rest of the content
            const SizedBox(height: 16),
            Expanded(child: const FarmersList()),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}


class _DrawerListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerListTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Colors.black),
      title: Text(
        title,
        style: TextStyle(color: Colors.black),
      ),
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}
