import 'package:flutter/material.dart';

class ResultPage extends StatelessWidget {
  final Map<String, String?> data;

  const ResultPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Informations extraites")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            infoTile("Date détectée", data["date"]),
            const SizedBox(height: 15),
            infoTile("Montant détecté", data["montant"]),
            const SizedBox(height: 15),
            infoTile("Fournisseur détecté", data["provider"]),
            const SizedBox(height: 15),
            infoTile("Catégorie détectée", data["category"]),

          ],
        ),
      ),
    );
  }

  Widget infoTile(String title, String? value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Text(
            "$title : ",
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

         
          Expanded(
            child: Text(
              value ?? "Non détecté",
              softWrap: true,
              overflow: TextOverflow.visible,
              style: const TextStyle(fontSize: 17),
            ),
          ),
        ],
      ),
    );
  }
}
