// ignore_for_file: camel_case_types, prefer_typing_uninitialized_variables

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _homescreenState();
}

class _homescreenState extends State<Homescreen> {
  final String condition = "Cloudy";
  final double angin = 9.0;
  final double arus = 8.0;

  Future<void> _sendDummyData() async {
    final firestore = FirebaseFirestore.instance;
    final String formattedDate = DateFormat(
      'yyyy-MM-dd',
    ).format(DateTime.now());
    final int timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final Map<String, dynamic> data = {
      "$timestamp": {"Angin": angin, "Arus": arus},
    };

    try {
      await firestore
          .collection("wavex")
          .doc(formattedDate)
          .set(data, SetOptions(merge: true));
      debugPrint("✔ Data terkirim ke Firestore! $data");
    } catch (e) {
      debugPrint("❌ Gagal kirim data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / 375;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header Section with Overlapping Wave Status
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // Blue Header Background
                  Container(
                    width: screenWidth,
                    height: 150 * scaleFactor,
                    decoration: const ShapeDecoration(
                      color: Color(0xFF75CBFC),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(10),
                          bottomRight: Radius.circular(10),
                        ),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 50 * scaleFactor,
                          child: Text(
                            'Ocean Wave Monitor',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 30 * scaleFactor,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              height: 1.40,
                              letterSpacing: -0.60 * scaleFactor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Wave Status Card Overlapping Header
                  Positioned(
                    left: 16 * scaleFactor,
                    right: 16 * scaleFactor,
                    top: 120 * scaleFactor,
                    child: Container(
                      height: 90 * scaleFactor,
                      decoration: ShapeDecoration(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20 * scaleFactor),
                        ),
                        shadows: [
                          BoxShadow(
                            color: const Color(0x140D0A2C),
                            blurRadius: 6 * scaleFactor,
                            offset: Offset(0, 2 * scaleFactor),
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(12.0 * scaleFactor),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Wave Status',
                              style: TextStyle(
                                color: const Color(0xFF828282),
                                fontSize: 12 * scaleFactor,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4 * scaleFactor),
                            Text(
                              'Bahaya',
                              style: TextStyle(
                                color: const Color(0xFFFF0000),
                                fontSize: 20 * scaleFactor,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Arus kuat dan angin kencang hindari aktivitas di laut',
                              style: TextStyle(
                                color: const Color(0xFF828282),
                                fontSize: 10 * scaleFactor,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 60 * scaleFactor),
              // Weather Info Cards
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16 * scaleFactor),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildWeatherCard(
                      scaleFactor: scaleFactor,
                      title: 'Current',
                      value: arus,
                      gradientColors: const [
                        Color(0xFF8ADAFF),
                        Color(0xFF3DA3F3),
                      ],
                    ),
                    _buildWeatherCard(
                      scaleFactor: scaleFactor,
                      title: 'Wind',
                      value: angin,
                      gradientColors: const [
                        Color(0x7FFBBC05),
                        Color(0xCCFBBC05),
                        Color(0xFFFBBC05),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16 * scaleFactor),
              // Recommendations Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16 * scaleFactor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommendations For You!',
                      style: TextStyle(
                        color: const Color(0xFF828282),
                        fontSize: 12 * scaleFactor,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8 * scaleFactor),
                    _buildRecommendationCard(
                      scaleFactor: scaleFactor,
                      screenWidth: screenWidth,
                      title: 'Hindari Aktivitas di Pantai',
                      description: 'Kondisi sangat beresiko',
                    ),
                    SizedBox(height: 8 * scaleFactor),
                    _buildRecommendationCard(
                      scaleFactor: scaleFactor,
                      screenWidth: screenWidth,
                      title: 'Segera cari tempat aman',
                      description: 'Usahakan pergi ke tempat yang lebih tinggi',
                    ),
                    SizedBox(height: 8 * scaleFactor),
                    _buildRecommendationCard(
                      scaleFactor: scaleFactor,
                      screenWidth: screenWidth,
                      title: 'Pantau aplikasi secara berkala',
                      description:
                          'Aplikasi akan membantu untuk monitor gelombang',
                    ),
                    SizedBox(height: 8 * scaleFactor),
                    _buildRecommendationCard(
                      scaleFactor: scaleFactor,
                      screenWidth: screenWidth,
                      title: 'Hubungi petugas jika butuh bantuan',
                      description:
                          'Jika membahayakan segera hubungi petugas setempat',
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16 * scaleFactor),
              // Firestore Button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16 * scaleFactor),
                child: ElevatedButton(
                  onPressed: _sendDummyData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75CBFC),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10 * scaleFactor),
                    ),
                    minimumSize: Size(double.infinity, 49 * scaleFactor),
                  ),
                  child: Text(
                    'Kirim Data Dummy ke Firestore',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16 * scaleFactor,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16 * scaleFactor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherCard({
    required double scaleFactor,
    required String title,
    required double value,
    required List<Color> gradientColors,
  }) {
    return Container(
      width: 149 * scaleFactor,
      height: 127 * scaleFactor,
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.50, -0.00),
          end: const Alignment(0.50, 1.00),
          colors: gradientColors,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20 * scaleFactor),
        ),
        shadows: [
          BoxShadow(
            color: const Color(0xFFEDEEF0),
            blurRadius: 8 * scaleFactor,
            offset: Offset(4 * scaleFactor, 4 * scaleFactor),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value.toStringAsFixed(0),
            style: TextStyle(
              color: Colors.white,
              fontSize: 30 * scaleFactor,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            'm/s',
            style: TextStyle(
              color: Colors.white,
              fontSize: 8 * scaleFactor,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 8 * scaleFactor),
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12 * scaleFactor,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard({
    required double scaleFactor,
    required double screenWidth,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      height: 49 * scaleFactor,
      decoration: ShapeDecoration(
        color: const Color(0xFFEEF2FE),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10 * scaleFactor),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(8 * scaleFactor),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.black,
                fontSize: 10 * scaleFactor,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2 * scaleFactor),
            Text(
              description,
              style: TextStyle(
                color: Colors.black,
                fontSize: 10 * scaleFactor,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
