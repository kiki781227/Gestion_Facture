import 'package:google_mlkit_entity_extraction/google_mlkit_entity_extraction.dart';

class EntityExtractorService {
  final extractor = EntityExtractor(
    language: EntityExtractorLanguage.english,
  );

  Future<Map<String, String?>> extractEntities(String text) async {
    final annotations = await extractor.annotateText(text);

    String? detectedDate;
    String? detectedMoney;

    for (final annotation in annotations) {
      for (final entity in annotation.entities) {
        switch (entity.type) {
          case EntityType.dateTime:
            detectedDate = annotation.text;
            break;

          case EntityType.money:
            detectedMoney = annotation.text;
            break;

          default:
            break;
        }
      }
    }

    return {
      "date": detectedDate?.split(RegExp(r'\s+\d{1,2}:\d{2}')).first,
      "montant": detectedMoney,
    };
  }

  void dispose() {
    extractor.close();
  }
}
