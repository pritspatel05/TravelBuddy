import 'package:flutter/material.dart';
import 'login_page.dart';
import 'package:hive/hive.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'homepage.dart';

class ScreenPage extends StatefulWidget {
  @override
  State<ScreenPage> createState() => ScreenPageState();
}

class ScreenPageState extends State<ScreenPage> {
  final PageController con = PageController();
  int currentPage = 0;

  final List<Map<String, String>> pages = [
    {
      'title': 'Explore the World 🌍',
      'subtitle':
          'Find breathtaking destinations and experience unforgettable journeys.',
      'buttonText': 'Next',
    },
    {
      'title': 'Plan Your Trip ✈️',
      'subtitle':
          'Organize your travel plans effortlessly and explore with confidence.',
      'buttonText': 'Next',
    },
    {
      'title': 'Your Perfect Travel Buddy ❤️',
      'subtitle':
          'Everything you need for adventures, trips, and memories—right in one app.',
      'buttonText': 'Get Started',
    },
  ];

  @override
  void initState() {
    super.initState();
    decideNavigation();
  }

  void decideNavigation() async {
    final box = Hive.box('appState');
    final bool hasSeenOnboarding = box.get(
      'hasSeenOnboarding',
      defaultValue: false,
    );

    final user = FirebaseAuth.instance.currentUser;

    // 🔥 If onboarding already seen
    if (hasSeenOnboarding) {
      if (user != null) {
        // User logged in → go Home
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const TravelHomeScreen()),
          );
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          );
        });
      }
    }
  }

  @override
  void dispose() {
    con.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: con,
              itemCount: pages.length,
              onPageChanged: (index) {
                setState(() => currentPage = index);
              },

              itemBuilder: (context, index) {
                final sub = pages[index];

                return Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/images/splash.jpg"),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.06,
                      vertical: height * 0.03,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          sub["title"]!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        SizedBox(height: height * 0.015),

                        Text(
                          sub["subtitle"]!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: width * 0.040,
                            color: Colors.white70,
                          ),
                        ),

                        SizedBox(height: height * 0.03),
                        ElevatedButton.icon(
                          onPressed: () {
                            if (currentPage < pages.length - 1) {
                              con.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeIn,
                              );
                            } else {
                              final box = Hive.box('appState');
                              box.put('hasSeenOnboarding', true);

                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginPage(),
                                ),
                              );
                            }
                          },

                          label: Text(
                            sub["buttonText"]!,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: width * 0.05,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.tealAccent,
                            minimumSize: Size(width * 0.5, height * 0.06),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        SizedBox(height: height * 0.02),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
