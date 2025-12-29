import 'package:intl/intl.dart';


class Facture {
  final String id;
  final String? date;        // date brute OCR
  final String? montant;     // montant brut OCR
  final String? category;    // catégorie extraite
  final String? provider;    // fournisseur extrait
  final String ocrText;      // texte OCR complet
  final String cleanText;    // texte nettoyé
  final String? imagePath;   // chemin image sauvegardée
  final String? currency;    // devise extraite 

  Facture({
    required this.id,
    required this.ocrText,
    required this.cleanText,
    this.date,
    this.category,
    this.montant,
    this.provider,
    this.imagePath,
    this.currency,
  });


  DateTime? get parsedDate {
    if (date == null) return null;

    final d = date!.trim();

    try {
    final dt = DateFormat("dd/M/yy").parse(d);

    // On normalise l'année sur 2000+ 
    final year = dt.year < 100 ? dt.year + 2000 : dt.year;
    return DateTime(year, dt.month, dt.day);
    } catch (_) {}

    // Format ISO standard 
    try {
      return DateTime.parse(d);
    } catch (_) {}

    // Format anglais : "18 Mar 2010"
    try {
      return DateFormat("dd MMM yyyy").parse(d);
    } catch (_) {}

    // Format anglais long : "18 March 2010"
    try {
      return DateFormat("dd MMMM yyyy").parse(d);
    } catch (_) {}

    // Format FR : "18 Mars 2010"
    try {
      return DateFormat("dd MMMM yyyy", "fr_FR").parse(d);
    } catch (_) {}

    // Format chiffres : 18/03/2010 ou 18-03-2010
    try {
      return DateFormat("dd/MM/yyyy").parse(d);
    } catch (_) {}
    try {
      return DateFormat("dd-MM-yyyy").parse(d);
    } catch (_) {}

    // Format compact : 12032024
    if (RegExp(r'^\d{8}$').hasMatch(d)) {
      final yyyy = d.substring(4, 8);
      final mm = d.substring(2, 4);
      final dd = d.substring(0, 2);
      return DateTime.tryParse("$yyyy-$mm-$dd");
    }

    return null;
  }


  String get formattedDate {
    final dt = parsedDate;
    if (dt == null) return date ?? "Date inconnue";
    return DateFormat("dd MMM yyyy").format(dt);
  }


  double? get montantValue {
    if (montant == null) return null;

    // Ex: "£92.62" → "92.62"
    String clean = montant!
        .replaceAll(RegExp(r'[^0-9,.\-]'), '') 
        .replaceAll(",", ".");

    return double.tryParse(clean);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'montant': montant,
      'category': category,
      'provider': provider,
      'ocrText': ocrText,
      'cleanText': cleanText,
      'imagePath': imagePath,
      'currency': currency,
    };
  }

  factory Facture.fromMap(Map<String, dynamic> map) {
    return Facture(
      id: map['id'],
      date: map['date'],
      montant: map['montant'],
      provider: map['provider'],
      category: map['category'],
      ocrText: map['ocrText'],
      cleanText: map['cleanText'],
      imagePath: map['imagePath'],
      currency: map['currency'],
    );
  }
}
