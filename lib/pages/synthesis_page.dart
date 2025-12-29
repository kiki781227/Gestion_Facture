import 'package:flutter/material.dart';
import '../models/facture.dart';

class SynthesisPage extends StatelessWidget {
  const SynthesisPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Facture> factures =
        ModalRoute.of(context)!.settings.arguments as List<Facture>;

    final amounts = factures
        .map((f) => _parseAmount(f.montant))
        .where((d) => d != null)
        .cast<double>()
        .toList();

    final total = amounts.fold(0.0, (a, b) => a + b);
    final average = amounts.isNotEmpty ? total / amounts.length : 0.0;

    // Plus chère et moins chère
    final double maxAmount =
        amounts.isNotEmpty ? amounts.reduce((a, b) => a > b ? a : b) : 0;
    final double minAmount =
        amounts.isNotEmpty ? amounts.reduce((a, b) => a < b ? a : b) : 0;

    final Facture mostExpensive = factures.firstWhere(
      (f) => _parseAmount(f.montant) == maxAmount,
      orElse: () => factures.first,
    );

    final Facture leastExpensive = factures.firstWhere(
      (f) => _parseAmount(f.montant) == minAmount,
      orElse: () => factures.first,
    );

    // Fréquence fournisseurs 
    final Map<String, int> countByProvider = {};
    for (var f in factures) {
      final p = f.provider ?? "Inconnu";
      if (p != "Inconnu") {
        countByProvider[p] = (countByProvider[p] ?? 0) + 1;
      }
    }

    final mostFrequentProvider = countByProvider.isNotEmpty
        ? countByProvider.entries
            .reduce((a, b) => a.value >= b.value ? a : b)
        : null;

    // Somme par fournisseur
    final Map<String, double> amountByProvider = {};
    for (var f in factures) {
      final p = f.provider ?? "Inconnu";
      final amt = _parseAmount(f.montant) ?? 0;
      if (p != "Inconnu") {
        amountByProvider[p] = (amountByProvider[p] ?? 0) + amt;
      }
    }

    final highestCostProvider = amountByProvider.isNotEmpty
        ? amountByProvider.entries
            .reduce((a, b) => a.value >= b.value ? a : b)
        : null;

    // Dates : min et max
    final dates = factures
        .map((f) => f.parsedDate)
        .where((d) => d != null)
        .cast<DateTime>()
        .toList()
      ..sort();

    final DateTime? firstDate = dates.isNotEmpty ? dates.first : null;
    final DateTime? lastDate = dates.isNotEmpty ? dates.last : null;

 
    final Map<String, double> totalsByCategory = {};
    final Map<String, String?> currencyByCategory = {};

    for (var f in factures) {
      final cat = f.category ?? "Autres";
      final amount = f.montantValue ?? 0;
      final currency = f.currency ?? "";

      totalsByCategory[cat] = (totalsByCategory[cat] ?? 0) + amount;

    
      currencyByCategory[cat] = currencyByCategory[cat] ?? currency;
    }


    return Scaffold(
      appBar: AppBar(title: const Text("Synthèse")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _bigBox("Total dépensé", "${total.toStringAsFixed(2)} ${factures.isNotEmpty ? factures.first.currency ?? "" : ""}"),
          _bigBox("Dépense moyenne", "${average.toStringAsFixed(2)} ${factures.isNotEmpty ? factures.first.currency ?? "" : ""}"),

          const SizedBox(height: 20),
          _section("Facture la plus chère"),
          _cardFacture(mostExpensive),

          const SizedBox(height: 15),
          _section("Facture la moins chère"),
          _cardFacture(leastExpensive),

          const SizedBox(height: 20),
          _section("Fournisseur le plus fréquent"),
          mostFrequentProvider != null
              ? _info("${mostFrequentProvider.key} (${mostFrequentProvider.value} fois)")
              : _info("Aucun fournisseur identifiable"),

          const SizedBox(height: 15),
          _section("Fournisseur le plus cher"),
          highestCostProvider != null
              ? _info("${highestCostProvider.key} (Total : Rs ${highestCostProvider.value.toStringAsFixed(2)})")
              : _info("Aucun fournisseur identifiable"),

          const SizedBox(height: 20),
          _section("Plage de dates"),
          _info(
            firstDate == null
                ? "Non disponible"
                : "${firstDate.day}/${firstDate.month}/${firstDate.year}  →  "
                    "${lastDate!.day}/${lastDate.month}/${lastDate.year}",
          ),
          const SizedBox(height: 25),
          _section("Dépenses par catégorie"),

          ...totalsByCategory.entries.map((entry) {
              final cat = entry.key;
              final amount = entry.value;
              final currency = currencyByCategory[cat] ?? "";
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                "$cat : ${amount.toStringAsFixed(2)} $currency",
                style: const TextStyle(fontSize: 16),
              ),
            );
          }),

        ],
      ),
    );
  }

  static double? _parseAmount(String? raw) {
    if (raw == null) return null;

    final cleaned =
        raw.replaceAll(RegExp(r'[^\d.,]'), '').replaceAll(',', '.');

    return double.tryParse(cleaned);
  }

  Widget _bigBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(value,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _section(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _info(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(text, style: const TextStyle(fontSize: 16)),
    );
  }

  Widget _cardFacture(Facture? f) {
    if (f == null) return const Text("Aucune donnée disponible");

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(f.provider ?? "Fournisseur inconnu",
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w600)),
          Text("Montant : ${f.montant ?? '-'}"),
          Text("Date : ${f.date ?? '-'}"),
        ],
      ),
    );
  }
}
