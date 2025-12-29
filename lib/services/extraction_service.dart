import '../services/entity_extractor_service.dart';

class ExtractionService {
  final entityExtractor = EntityExtractorService();

  String cleanText(String text) {
    return text
        .replaceAll('\n', ' ')
        .replaceAll('\t', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<Map<String, String?>> extractAll(String text) async {
    final clean = cleanText(text);


    final mlEntities = await entityExtractor.extractEntities(clean);

    final provider = extractProvider(text);

    final category = classifyFacture(provider, text);

    return {
      "date": mlEntities["date"],
      "montant": mlEntities["montant"],
      "provider": provider,
      "category": category,
      "currency": extractCurrency(mlEntities["montant"]),
    };
  }

  // ---------- FOURNISSEUR ----------
String? extractProvider(String text) {

  final rawLines = text.split('\n');

  final List<String> lines = [];
  for (var l in rawLines) {
    final line = l.trim();

    if (line.isEmpty) continue;

    if (RegExp(r'^[^A-Za-z0-9]+$').hasMatch(line)) continue;

    lines.add(line);
  }

  final header = lines.take(10).toList();


  final banned = RegExp(
    r"(TOTAL|INVOICE|RECEIPT|FACTURE|DATE|BILL)",
    caseSensitive: false,
  );


  final companyKeywords = RegExp(
    r"(LTD|LIMITED|STORE|SHOP|MART|CENTER|MAURITIUS|SUPERMARKET|COMPANY)",
    caseSensitive: false,
  );

  for (int i = 0; i < header.length; i++) {
    String line = header[i];

    if (banned.hasMatch(line)) continue;

    if (!RegExp(r"[A-Za-z]{3,}").hasMatch(line)) continue;

    bool looksLikeCompany = companyKeywords.hasMatch(line);

    if (i + 1 < header.length) {
      final next = header[i + 1];

      if (!banned.hasMatch(next) && next.length <= 8) {
        line = "$line $next"; 
      }
    }

    if (looksLikeCompany || line.split(' ').length <= 4) {
      return line;
    }
  }

  return null;
}


  // ---------- CATÉGORISATION ----------
  String classifyFacture(String? provider, String fullText) {
    final p = (provider ?? "").toLowerCase();
    final t = fullText.toLowerCase();

  // CLASSIFICATION PAR FOURNISSEUR 
  if (p.contains("shell") || p.contains("total") || p.contains("engen") || p.contains("mobil")) {
    return "Carburant";
  }

  if (p.contains("intermart") || p.contains("winners") || p.contains("super u") || p.contains("dreamprice")) {
    return "Courses";
  }

  if (p.contains("myt") || p.contains("emtel") || p.contains("canal") || p.contains("netflix") || p.contains("amazon")) {
    return "Abonnement";
  }

  if (p.contains("mcdonald") || p.contains("kfc") || p.contains("burger") || p.contains("pizza") || p.contains("restaurant")) {
    return "Restauration";
  }

  if (p.contains("pharm")) {
    return "Santé";
  }

  if (p.contains("ceb") || p.contains("cwa") || p.contains("wastewater")) {
    return "Maison";
  }


  // CLASSIFICATION PAR MOTS-CLÉS (analyse du texte complet) 
  if (t.contains("unleaded") || t.contains("diesel") || t.contains("fuel") || t.contains("gasoline")) {
    return "Carburant";
  }

  if (t.contains("grocery") || t.contains("supermarket") || t.contains("panier")) {
    return "Courses";
  }

  if (t.contains("invoice") || t.contains("monthly") || t.contains("subscription") || t.contains("bill")) {
    return "Abonnement";
  }

  if (t.contains("menu") || t.contains("table") || t.contains("order") || t.contains("food")) {
    return "Restauration";
  }

  if (t.contains("pharmacy") || t.contains("med") || t.contains("drug")) {
    return "Santé";
  }

  if (t.contains("water") || t.contains("electricity")) {
    return "Maison";
  }

  if (t.contains("gas") || t.contains("electricity")) {
    return "Maison";
  }

if (t.contains("unleaded") || t.contains("diesel") || t.contains("fuel") || t.contains("gasoline")) {
  return "Carburant";
}

  return "Autres";
}


  // ---------- DEVISE ----------
  String? extractCurrency(String? amountText) {
    if (amountText == null) return null;

    final match = RegExp(r'(Rs|MUR|€|\$|£)').firstMatch(amountText);
    return match?.group(0);
  }
}



