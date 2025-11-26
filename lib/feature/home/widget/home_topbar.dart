import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeTopBar extends StatelessWidget {
  final String username;
  final String avatarUrl;
  final VoidCallback onMenuTap;

  const HomeTopBar({
    super.key,
    required this.username,
    required this.avatarUrl,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // GREEN TOP BAR
        Container(
          decoration: const BoxDecoration(
            color: Color(0xFF19b07c),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(48),
              bottomRight: Radius.circular(48),
            ),
          ),
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 12,
            left: 24,
            right: 24,
            bottom: 75, // Extra space for overlapping search bar
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Menu
              GestureDetector(
                onTap: onMenuTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 24, height: 2, color: Colors.white.withOpacity(0.8)),
                    const SizedBox(height: 6),
                    Container(width: 14, height: 2, color: Colors.white.withOpacity(0.8)),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Greeting + Avatar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Hi $username!',
                      style: GoogleFonts.delius(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.2),
                    ),
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white,
                      child: avatarUrl.isNotEmpty
                          ? ClipOval(
                              child: Image.network(
                                avatarUrl,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Text(
                              'NA',
                              style: GoogleFonts.delius(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Color(0xFF19b07c),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // SEARCH BAR (half inside, half outside)
        Positioned(
          bottom: -20, // Push the bar halfway out
          left: 24,
          right: 24,
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: TextField(
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: 'Search',
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 16),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  border: InputBorder.none,
                  suffixIcon: Icon(Icons.search, color: Colors.grey[400], size: 24),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
