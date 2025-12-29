import 'package:flutter/material.dart';
import '../services/facture_store.dart';
import '../models/facture.dart';


class FacturesPage extends StatefulWidget {
  const FacturesPage({super.key});
  @override
  _FacturesPageState createState() => _FacturesPageState();
}

class _FacturesPageState extends State<FacturesPage> {
  Set<String> selectedIds = {};
  bool selectionMode = false;

    void _deleteSelected() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: Text(
            "Supprimer ${selectedIds.length} facture(s) ? Cette action est irréversible."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Annuler"),
          ),
          FilledButton(
            onPressed: () {
              FactureStore().factures
                  .removeWhere((f) => selectedIds.contains(f.id));

              setState(() {
                selectedIds.clear();
                selectionMode = false;
              });

              Navigator.pop(ctx);
            },
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final factures = FactureStore().getAll();

    // TRI DESCENDANT PAR DATE
    factures.sort((a, b) {
      if (a.parsedDate == null || b.parsedDate == null) return 0;
      return b.parsedDate!.compareTo(a.parsedDate!);
    });

    // GROUPEMENT PAR MOIS
    final grouped = groupByMonth(factures);

    return Scaffold(
      appBar: AppBar(
        title: selectionMode
            ? Text("${selectedIds.length} sélectionnée(s)")
            : const Text("Mes Factures"),
        centerTitle: true,

        actions: [
          if (selectionMode)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteSelected,
            ),
        ],
      ),


      body: grouped.isEmpty
          ? const Center(
              child: Text("Aucune facture enregistrée"),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: grouped.entries.map((entry) {
                final month = entry.key;
                final list = entry.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TITRE DU MOIS
                  Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 12),
                    child: Text(
                      "📅 $month",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),

                    // LISTE DES FACTURES DU MOIS
                    ...list.map((f) => _buildFactureTile(f)),
                  ],
                );
              }).toList(),
            ),

      floatingActionButton: selectedIds.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                final selected = FactureStore()
                    .factures
                    .where((f) => selectedIds.contains(f.id))
                    .toList();

                if (selected.length == 1) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Sélectionne au moins 2 factures")),
                  );
                  return;
                }

                if (selected.length == 2) {
                  final f1 = selected[0];
                  final f2 = selected[1];

                  // Vérification devise avant comparaison
                  if (f1.currency != null &&
                      f2.currency != null &&
                      f1.currency != f2.currency) {

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: Colors.red.shade700,
                        content: Text(
                          "Comparaison impossible : devises différentes (${f1.currency} vs ${f2.currency})",
                          style: const TextStyle(color: Colors.white),
                        ),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 3),
                      ),
                    );

                    return; 
                  }

                  
                  Navigator.pushNamed(context, "/compare", arguments: selected);
                } else {
                    final currencies = selected
                        .map((f) => f.currency)
                        .where((c) => c != null)
                        .toSet();

                    if (currencies.length > 1) {
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.red.shade700,
                          content: Text(
                            "Synthèse impossible : devises différentes détectées (${currencies.join(", ")})",
                            style: const TextStyle(color: Colors.white),
                          ),
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 3),
                        ),
                      );
                      return; // Stop navigation
                    }

                   
                    Navigator.pushNamed(context, "/synthesis", arguments: selected);
                  }
              },
              label: Text(
                selectedIds.length == 2
                    ? "Comparer"
                    : "Synthèse (${selectedIds.length})",
              ),
              icon: const Icon(Icons.analytics),
            )
          : null,
    );
  }

Widget _buildFactureTile(Facture f) {
  final isSelected = selectedIds.contains(f.id);

  return Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),

      leading: Checkbox(
        value: isSelected,
        onChanged: (value) {
          setState(() {
            if (value == true) {
              selectedIds.add(f.id);
              selectionMode = true;
            } else {
              selectedIds.remove(f.id);
              if (selectedIds.isEmpty) selectionMode = false;
            }
          });
        },
      ),

      title: Text(f.provider ?? "Fournisseur inconnu"),
      subtitle: Text("${f.montant ?? "-"}  •  ${f.date ?? "-"}  •  ${f.category ?? "-"}"),
    ),
  );
}


  Map<String, List<Facture>> groupByMonth(List<Facture> factures) {
    final Map<String, List<Facture>> grouped = {};

    for (var f in factures) {
      if (f.parsedDate == null) continue;

      final monthKey =
          "${_monthName(f.parsedDate!.month)} ${f.parsedDate!.year}";

      if (!grouped.containsKey(monthKey)) {
        grouped[monthKey] = [];
      }

      grouped[monthKey]!.add(f);
    }

    return grouped;
  }

  String _monthName(int month) {
    const names = [
      "Janvier", "Février", "Mars", "Avril", "Mai", "Juin",
      "Juillet", "Août", "Septembre", "Octobre", "Novembre", "Décembre"
    ];
    return names[month - 1];
  }
}
