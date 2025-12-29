import 'package:flutter/material.dart';
import 'scan_page.dart';  

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Facturizer")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Bienvenue !",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            const Text(
              "Analyse et compare tes factures facilement.",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 40),

            _menuButton(
              context,
              title: "Analyser une facture",
              icon: Icons.document_scanner,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ScanPage()),
                );
              },
            ),

            const SizedBox(height: 15),

            _menuButton(
              context,
              title: "Mes factures",
              icon: Icons.receipt_long,
              onTap: () => Navigator.pushNamed(context, "/factures"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuButton(
    BuildContext context, 
    {required String title, required IconData icon, required VoidCallback onTap}
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: Colors.blue),
            const SizedBox(width: 14),
            Text(title, style: const TextStyle(fontSize: 18)),
            const Spacer(),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
