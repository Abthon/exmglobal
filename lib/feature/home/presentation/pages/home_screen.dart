import 'dart:math';

import 'package:exmglobal/core/theme/app_colors.dart';
import 'package:exmglobal/feature/home/widget/home_topbar.dart';
import 'package:exmglobal/feature/home/widget/organization_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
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
                  AsyncData(:final value) => _buildHomeContent(context, value),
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
                  // User Info
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white24,
                        child: Text(
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                          style: const TextStyle(color: Colors.black, fontSize: 20),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: GoogleFonts.delius(
                                color: Colors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.w600
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              user.role ?? 'User',
                              style: GoogleFonts.delius(color: Colors.black38, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24), // Reduced space slightly
                  const OrganizationSwitcher(),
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
                  Text("NOTIFICATION",
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  _DrawerListTile(
                    icon: Icons.notifications_outlined,
                    title: "Notifications",
                    onTap: () {},
                  ),

                  const Spacer(),
                  BetterAuthConsumer(
                    builder: (context, client) {
                      return _DrawerListTile(
                        icon: Icons.logout,
                        title: "Logout",
                        onTap: () async {
                          await client.signOut();
                          ref.read(currentUserProvider.notifier).clearUser();
                          context.go('/login');
                        },
                      );
                    },
                  ),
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

  Widget _buildHomeContent(BuildContext context, dynamic user) {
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
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          HomeTopBar(
            username: user.name.split(' ').first,
            avatarUrl: "",
            onMenuTap: _toggleDrawer,
          ),
          // Add padding for the rest of the content
        ],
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
        style: GoogleFonts.delius(color: Colors.black),
      ),
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}
