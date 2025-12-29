import 'package:flutter/material.dart';
import '../models/facture.dart';

class ComparePage extends StatelessWidget {
  const ComparePage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Facture> factures =
        ModalRoute.of(context)!.settings.arguments as List<Facture>;

    final f1 = factures[0];
    final f2 = factures[1];

 
    double? m1 = _parseAmount(f1.montant);
    double? m2 = _parseAmount(f2.montant);

  
    final diff = (m1 != null && m2 != null) ? (m1 - m2).abs() : null;


    final percent = (m1 != null && m2 != null)
        ? (diff! / (m1 < m2 ? m1 : m2)) * 100
        : null;

   
    Facture? recentFacture;
    if (f1.parsedDate != null && f2.parsedDate != null) {
      recentFacture = f1.parsedDate!.isAfter(f2.parsedDate!) ? f1 : f2;
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Comparaison de factures")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            _sectionTitle("Fournisseurs"),
            _compareRow(f1.provider ?? "-", f2.provider ?? "-"),

            const SizedBox(height: 25),
            _sectionTitle("Montant"),
            _compareRow(f1.montant ?? "-", f2.montant ?? "-"),

            const SizedBox(height: 25),
            if (diff != null)
              _resultBox(
                "Écart",
                "${diff.toStringAsFixed(2)} ${factures.isNotEmpty ? factures.first.currency ?? "" : ""} (${percent!.toStringAsFixed(1)}%)",
              ),

            const SizedBox(height: 25),
            _sectionTitle("Dates"),
            _compareRow(f1.date ?? "-", f2.date ?? "-"),

            const SizedBox(height: 25),
            if (recentFacture != null)
              _resultBox(
                "Facture la plus récente",
                "${recentFacture.provider ?? "-"} (${recentFacture.date})",
              ),
          ],
        ),
      ),
    );
  }

  
  static double? _parseAmount(String? raw) {
    if (raw == null) return null;

    final cleaned = raw.replaceAll(RegExp(r'[^\d.,]'), '').replaceAll(',', '.');
    return double.tryParse(cleaned);
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _compareRow(String left, String right) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(left, textAlign: TextAlign.center),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(right, textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }

  Widget _resultBox(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        "$label : $value",
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
