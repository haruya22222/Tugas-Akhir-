import 'package:flutter/material.dart';

class Profilscreen extends StatefulWidget {
  const Profilscreen({super.key});

  @override
  State<Profilscreen> createState() => _ProfilscreenState();
}

class _ProfilscreenState extends State<Profilscreen> {
  // Contoh data dummy
  final List<Map<String, String>> dataList = [
    {
      "waktu": "2025/04/22 12:30",
      "angin": "5.2",
      "arus": "0.8",
      "kondisi": "Sedang",
    },
    {
      "waktu": "2025/04/22 12:45",
      "angin": "6.1",
      "arus": "1.2",
      "kondisi": "Bahaya",
    },
    {
      "waktu": "2025/04/22 13:00",
      "angin": "4.8",
      "arus": "0.6",
      "kondisi": "Aman",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil"),
        backgroundColor: Colors.blue[300],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Histori Kondisi Gelombang",
              style: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Header Tabel
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("Waktu", textAlign: TextAlign.center),
                  Text("Angin (m/s)", textAlign: TextAlign.center),
                  Text("Arus (m/s)", textAlign: TextAlign.center),
                  Text("Kondisi", textAlign: TextAlign.center),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // List Data
            ...dataList.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(item["waktu"]!, textAlign: TextAlign.center),
                    Text(item["angin"]!, textAlign: TextAlign.center),
                    Text(item["arus"]!, textAlign: TextAlign.center),
                    Text(item["kondisi"]!, textAlign: TextAlign.center),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
