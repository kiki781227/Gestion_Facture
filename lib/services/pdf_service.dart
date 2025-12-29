import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfService {
 
  Future<String> extractTextFromFile(String path) async {
  
    final bytes = await File(path).readAsBytes();

    final document = PdfDocument(inputBytes: bytes);

    final extractor = PdfTextExtractor(document);

    final text = extractor.extractText();

    document.dispose();

    return text;
  }
}