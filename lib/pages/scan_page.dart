import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/ocr_service.dart';
import '../services/pdf_service.dart';
import 'details_page.dart';
import 'package:file_picker/file_picker.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final ImagePicker _picker = ImagePicker();
  final OcrService _ocrService = OcrService();
  final PdfService _pdfService = PdfService();

  File? selectedImage;
  String? selectedPdfPath;
  String? selectedPdfName;

  bool isLoading = false;

  Future<void> pickImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;

    setState(() {
      selectedImage = File(file.path);
      selectedPdfPath = null;
      selectedPdfName = null;
    });
  }

  // Importer un PDF 
  Future<void> pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null) return;

    setState(() {
      selectedPdfPath = result.files.single.path!;
      selectedPdfName = result.files.single.name;
      selectedImage = null;
    });
  }

  // Analyser l’image (OCR)
  Future<void> analyzeImage() async {
    if (selectedImage == null) return;

    setState(() => isLoading = true);

    final File image = selectedImage!;
    final String text = await _ocrService.processImage(image);

    setState(() {
      selectedImage = null;
      isLoading = false;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailsPage(originalText: text),
      ),
    );
  }

  // Analyser le PDF (extraction texte)
  Future<void> analyzePdf() async {
    if (selectedPdfPath == null) return;

    setState(() => isLoading = true);

    final text = await _pdfService.extractTextFromFile(selectedPdfPath!);

    setState(() {
      selectedPdfPath = null;
      selectedPdfName = null;
      isLoading = false;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailsPage(originalText: text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = selectedImage != null;
    final hasPdf = selectedPdfPath != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analyser une facture"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // -------- ZONE DE PRÉVISUALISATION --------
            Expanded(
              child: Center(
                child: hasImage
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          selectedImage!,
                          fit: BoxFit.contain,
                          width: double.infinity,
                        ),
                      )
                    : hasPdf
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.picture_as_pdf,
                                  size: 80, color: Colors.red),
                              const SizedBox(height: 12),
                              Text(
                                selectedPdfName ?? "PDF sélectionné",
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.receipt_long,
                                  size: 80, color: Colors.grey.shade500),
                              const SizedBox(height: 12),
                              const Text(
                                "Aucun fichier sélectionné",
                                style: TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
              ),
            ),

            const SizedBox(height: 20),

            // -------- BOUTON IMPORT IMAGE --------
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isLoading ? null : pickImage,
                icon: const Icon(Icons.photo_library),
                label: const Text("Importer une image"),
              ),
            ),

            const SizedBox(height: 10),

            // -------- BOUTON IMPORT PDF --------
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isLoading ? null : pickPdf,
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text("Importer un PDF"),
              ),
            ),

            const SizedBox(height: 15),

            // -------- BOUTON ANALYSER IMAGE --------
            if (hasImage)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isLoading ? null : analyzeImage,
                  icon: const Icon(Icons.search),
                  label: isLoading
                      ? const Text("Extraction en cours...")
                      : const Text("Extraire les infos de l'image"),
                ),
              ),

            // -------- BOUTON ANALYSER PDF --------
            if (hasPdf)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isLoading ? null : analyzePdf,
                  icon: const Icon(Icons.search),
                  label: isLoading
                      ? const Text("Extraction en cours...")
                      : const Text("Extraire les infos du PDF"),
                ),
              ),

            if (isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}
