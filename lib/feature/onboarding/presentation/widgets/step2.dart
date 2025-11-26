import "package:flutter/material.dart";
import 'package:lottie/lottie.dart';

class Step2 extends StatelessWidget {
  const Step2({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF66B5A3), // More teal-leaning top
            Color(0xFF4A8475), // Deeper teal bottom
          ],
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: size.height * 0.15),
          Lottie.asset(
            'assets/animations/page2.json',
            width: size.width * 0.8,
            height: size.height * 0.4,
          ),
          SizedBox(height: size.height * 0.02),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: size.width * 0.08),
            child: Column(
              children: [
                Text(
                  'Talk. Heal. Grow.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  width: 60.0,
                  height: 4.0,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                SizedBox(height: size.height * 0.02),
                Text(
                  'Guided sessions designed to help you reflect, reset, and recharge whenever you need.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
