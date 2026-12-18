import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cab_booking/app.dart';
import 'package:cab_booking/user/features/auth/auth_provider.dart';


class SplashScreen extends ConsumerStatefulWidget {

  const SplashScreen({super.key});



  @override

  ConsumerState<SplashScreen> createState() => _SplashScreenState();

}



class _SplashScreenState extends ConsumerState<SplashScreen>

    with TickerProviderStateMixin {

  late final AnimationController _controller;

  late final Animation<double> _logoScale;

  late final Animation<double> _logoOpacity;

  late final Animation<Offset> _taglineSlide;

  late final Animation<double> _taglineOpacity;

  late final Animation<double> _ringScale;

  late final Animation<double> _ringOpacity;

  late final AnimationController _gradientController;



  @override

  void initState() {

    super.initState();



    _controller = AnimationController(

      vsync: this,

      duration: const Duration(milliseconds: 1800),

    );



    _gradientController = AnimationController(

      vsync: this,

      duration: const Duration(seconds: 4),

    )..repeat(reverse: true);



    _logoScale = Tween<double>(begin: 0.4, end: 1.0).animate(

      CurvedAnimation(

        parent: _controller,

        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),

      ),

    );



    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(

      CurvedAnimation(

        parent: _controller,

        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),

      ),

    );



    _ringScale = Tween<double>(begin: 0.6, end: 1.6).animate(

      CurvedAnimation(

        parent: _controller,

        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),

      ),

    );



    _ringOpacity = Tween<double>(begin: 0.5, end: 0.0).animate(

      CurvedAnimation(

        parent: _controller,

        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),

      ),

    );



    // Adjusted begin offset from 0.6 to 0.3 to prevent text clipping at the bottom

    _taglineSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)

        .animate(

          CurvedAnimation(

            parent: _controller,

            curve: const Interval(0.55, 1.0, curve: Curves.easeOutCubic),

          ),

        );



    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(

      CurvedAnimation(

        parent: _controller,

        curve: const Interval(0.55, 1.0, curve: Curves.easeOut),

      ),

    );



    _controller.forward();



    // Trigger the auth check in the background while the entrance animation plays

    ref.read(authProvider);



    // Navigate to the app once the entrance animation has played (no artificial delays).

    Future.delayed(const Duration(milliseconds: 1800), () {

      if (mounted) {

        Navigator.of(context).pushReplacement(

          PageRouteBuilder(

            transitionDuration: const Duration(milliseconds: 0),

            pageBuilder: (_, __, ___) => const MainGate(),

          ),

        );

      }

    });

  }



  @override

  void dispose() {

    _controller.dispose();

    _gradientController.dispose();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

    const accent = Color(0xFFFD8A37);



    return Scaffold(

      body: AnimatedBuilder(

        animation: _gradientController,

        builder: (context, _) {

          final t = _gradientController.value;

          return Container(

            width: double.infinity,

            height: double.infinity,

            decoration: BoxDecoration(

              gradient: LinearGradient(

                begin: Alignment.topLeft,

                end: Alignment.bottomRight,

                stops: const [0.0, 0.5, 1.0],

                colors: [

                  Color.lerp(

                    const Color(0xFF1B1B2F),

                    const Color(0xFF2D1B0F),

                    t,

                  )!,

                  Color.lerp(

                    const Color(0xFF2A1A0E),

                    const Color(0xFF3A2412),

                    t,

                  )!,

                  Color.lerp(

                    const Color(0xFF0F0F1B),

                    const Color(0xFF1A1208),

                    t,

                  )!,

                ],

              ),

            ),

            child: Stack(

              alignment: Alignment.center,

              children: [

                // Soft glowing orbs

                Positioned(

                  top: -80,

                  right: -60,

                  child: _glowOrb(220, accent.withValues(alpha: 0.18)),

                ),

                Positioned(

                  bottom: -100,

                  left: -70,

                  child: _glowOrb(260, Colors.white.withValues(alpha: 0.06)),

                ),



                // Center widget forces the Column content to layout from the absolute center

                Center(

                  child: Column(

                    mainAxisAlignment: MainAxisAlignment.center,

                    mainAxisSize: MainAxisSize.min,

                    children: [

                      ScaleTransition(

                        scale: _logoScale,

                        child: FadeTransition(

                          opacity: _logoOpacity,

                          child: Stack(

                            alignment: Alignment.center,

                            children: [

                              ScaleTransition(

                                scale: _ringScale,

                                child: FadeTransition(

                                  opacity: _ringOpacity,

                                  child: Container(

                                    width: 180,

                                    height: 180,

                                    decoration: BoxDecoration(

                                      shape: BoxShape.circle,

                                      border: Border.all(

                                        color: accent.withValues(alpha: 0.6),

                                        width: 2,

                                      ),

                                    ),

                                  ),

                                ),

                              ),

                              Container(

                                width: 132,

                                height: 132,

                                decoration: BoxDecoration(

                                  shape: BoxShape.circle,

                                  color: Colors.white,

                                  boxShadow: [

                                    BoxShadow(

                                      color: accent.withValues(alpha: 0.45),

                                      blurRadius: 30,

                                      spreadRadius: 4,

                                    ),

                                  ],

                                ),

                                padding: const EdgeInsets.all(14),

                                child: ClipOval(

                                  child: Image.asset(

                                    'assets/images/app_logo.jpeg',

                                    fit: BoxFit.cover,

                                  ),

                                ),

                              ),

                            ],

                          ),

                        ),

                      ),

                      const SizedBox(height: 28),

                      SlideTransition(

                        position: _taglineSlide,

                        child: FadeTransition(

                          opacity: _taglineOpacity,

                          child: const Column(

                            children: [

                              Text(
                                'Sydney Silver Taxi Cabs',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                              ),

                              SizedBox(height: 6),

                              Text(

                                'Your ride, one tap away',

                                style: TextStyle(

                                  color: Colors.white70,

                                  fontSize: 14,

                                  letterSpacing: 0.5,

                                ),

                              ),

                            ],

                          ),

                        ),

                      ),

                      const SizedBox(height: 40),

                      FadeTransition(

                        opacity: _taglineOpacity,

                        child: const SizedBox(

                          width: 36,

                          height: 36,

                          child: CircularProgressIndicator(

                            strokeWidth: 3,

                            valueColor: AlwaysStoppedAnimation<Color>(accent),

                          ),

                        ),

                      ),

                    ],

                  ),

                ),

              ],

            ),

          );

        },

      ),

    );

  }



  Widget _glowOrb(double size, Color color) {

    return Container(

      width: size,

      height: size,

      decoration: BoxDecoration(

        shape: BoxShape.circle,

        color: color,

        boxShadow: [BoxShadow(color: color, blurRadius: 60, spreadRadius: 10)],

      ),

    );

  }

} 

