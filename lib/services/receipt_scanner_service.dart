import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class ReceiptScannerService {
  static Future<String?> scanReceipt(File imageFile) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final inputImage = InputImage.fromFile(imageFile);

    try {
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      // Look for amount after ₹, Total, Amount, INR
      final amountRegExp = RegExp(
        r'(?:Total|Amount|INR|₹)\s?[:]?\s?([\d,]+\.\d{2})',
        caseSensitive: false,
      );

      for (TextBlock block in recognizedText.blocks) {
        for (TextLine line in block.lines) {
          final match = amountRegExp.firstMatch(line.text);
          if (match != null) return match.group(1);
        }
      }
      return null;
    } catch (e) {
      return null;
    } finally {
      textRecognizer.close();
    }
  }
}
