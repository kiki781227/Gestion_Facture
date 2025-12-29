import 'package:flutter/material.dart';
import '../services/extraction_service.dart';
import 'result_page.dart';
import '../models/facture.dart';
import '../services/facture_store.dart';

class DetailsPage extends StatelessWidget {
  final String originalText;

  const DetailsPage({super.key, required this.originalText});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Texte extrait")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  ExtractionService().cleanText(originalText),
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
              onPressed: () async{
                final extraction = await ExtractionService().extractAll(originalText);

                final facture = Facture(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  ocrText: originalText,
                  cleanText: ExtractionService().cleanText(originalText),
                  date: extraction["date"],
                  montant: extraction["montant"],
                  provider: extraction["provider"],
                  category: extraction["category"],
                  currency: extraction["currency"],
                );

                // Sauvegarde dans le store
                FactureStore().addFacture(facture);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResultPage(data: extraction),
                  ),
                );
              },
                child: const Text("Analyser les informations"),
              ),
            ),

            const SizedBox(height: 10),

       

          ],
        ),
      ),
    );
  }
}
