import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  final textRecognizer = TextRecognizer();

  Future<String> processImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);

    try {
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      return recognizedText.text;
    } catch (e) {
      print("OCR Error: $e");
      return "";
    }
  }

  void dispose() {
    textRecognizer.close();
  }
}
