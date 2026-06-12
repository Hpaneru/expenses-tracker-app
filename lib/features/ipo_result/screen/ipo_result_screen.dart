import 'package:flutter/material.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

class IPOResultScreen extends StatefulWidget {
  const IPOResultScreen({super.key});

  @override
  State<IPOResultScreen> createState() => _IPOResultScreenState();
}

class _IPOResultScreenState extends State<IPOResultScreen> {
  late final WebViewController _controller;
  late final TextRecognizer _textRecognizer;
  bool _isLoading = true;
  final String _boid = '1301090001296527';

  late DigitClassifier _classifier;

  /// Extract captcha image from webpage and show OTP input dialog
  Future<void> _showCaptchaImage() async {
    try {
      // JavaScript to extract base64 image from captcha
      final jsCode = '''
        (function() {
          var imgElement = document.querySelector('img[alt="captcha"]');
          if (imgElement) {
            return imgElement.src || null;
          }
          return null;
        })();
      ''';

      final result = await _controller.runJavaScriptReturningResult(jsCode);

      print(result); // Debug: Check the result from JavaScript

      // Remove surrounding quotes if present (JSON serialization artifact)
      String cleanResult = result is String ? result : '';
      if (cleanResult.startsWith('"') && cleanResult.endsWith('"')) {
        cleanResult = cleanResult.substring(1, cleanResult.length - 1);
      }

      if (cleanResult.isNotEmpty && cleanResult.startsWith('data:image')) {
        // Extract base64 from data URL
        final base64String = cleanResult.split(',').last;
        final imageBytes = base64Decode(base64String);
        // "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",
        print("BASE64TEXT: $base64String");

        // Auto-extract OTP from image using ML Kit
        await _extractOtpFromImage(imageBytes);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not find captcha image'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _extractOtpFromImage(Uint8List imageBytes) async {
    try {
      // 1️⃣ Enhance image
      final enhancedBytes = enhanceCaptchaImage(imageBytes);

      final img.Image? captchaImage = img.decodeImage(enhancedBytes);

      if (captchaImage == null) return;

      // 2️⃣ Segment digits (simple equal split)
      final digitImages = _segmentDigits(captchaImage);

      String captcha = '';

      for (var digitImg in digitImages) {
        final input = _preprocessDigit(digitImg);
        int digit = _classifier.predict(input);
        captcha += digit.toString();
      }

      print("Predicted CAPTCHA: $captcha");

      await _fillCaptchaField(captcha);
    } catch (e) {
      print("TFLite Error: $e");
    }
  }

  List<img.Image> _segmentDigits(img.Image image) {
    List<int> verticalProjection = List.filled(image.width, 0);

    // Count white pixels in each column
    for (int x = 0; x < image.width; x++) {
      int count = 0;
      for (int y = 0; y < image.height; y++) {
        final pixel = image.getPixel(x, y);
        if (pixel.r > 128) count++;
      }
      verticalProjection[x] = count;
    }

    List<img.Image> digits = [];
    bool inDigit = false;
    int start = 0;

    for (int x = 0; x < image.width; x++) {
      if (!inDigit && verticalProjection[x] > 2) {
        inDigit = true;
        start = x;
      }

      if (inDigit && verticalProjection[x] <= 2) {
        inDigit = false;

        img.Image cropped = img.copyCrop(
          image,
          x: start,
          y: 0,
          width: x - start,
          height: image.height,
        );

        digits.add(cropped);
      }
    }

    return digits;
  }

  List<List<List<double>>> _preprocessDigit(img.Image digitImage) {
    img.Image resized = img.copyResize(digitImage, width: 28, height: 28);

    List<List<List<double>>> input = List.generate(
      28,
      (y) => List.generate(28, (x) {
        final pixel = resized.getPixel(x, y);

        // Convert to grayscale manually
        double gray = (pixel.r * 0.299 + pixel.g * 0.587 + pixel.b * 0.114);

        // 🔥 INVERT (very important)
        gray = 255 - gray;

        double normalized = gray / 255.0;

        return [normalized];
      }),
    );

    return input;
  }

  /// Extract OTP from image using ML Kit text recognition
  // Future<void> _extractOtpFromImage(Uint8List imageBytes) async {
  //   File? tempFile;
  //   try {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Extracting OTP from image...')),
  //     );

  //     // Save image bytes to temporary file
  //     final tempDir = await getTemporaryDirectory();

  //     tempFile = File(
  //       '${tempDir.path}/captcha_${DateTime.now().millisecondsSinceEpoch}.png',
  //     );

  //     await tempFile.writeAsBytes(imageBytes);

  //     print('Image saved to: ${tempFile.path}');

  //     // Create InputImage from file path - this is the correct way!
  //     final inputImage = InputImage.fromFilePath(tempFile.path);

  //     // Process image with text recognizer
  //     final recognizedText = await _textRecognizer.processImage(inputImage);

  //     print('Recognized text: "${recognizedText.text}"');
  //     print('Blocks found: ${recognizedText.blocks.length}');

  //     // Extract all text from image
  //     String extractedText = '';
  //     for (TextBlock block in recognizedText.blocks) {
  //       print('Block text: ${block.text}');
  //       for (TextLine line in block.lines) {
  //         print('Line text: ${line.text}');
  //         extractedText += line.text + ' ';
  //       }
  //     }

  //     print('Extracted text: "$extractedText"');

  //     // Extract only digits (OTP is usually numbers)
  //     String otpCode = extractedText.replaceAll(RegExp(r'[^0-9]'), '');
  //     print('OTP code: "$otpCode"');

  //     if (otpCode.isNotEmpty) {
  //       // Auto-fill the OTP field
  //       await _fillCaptchaField(otpCode);

  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('OTP extracted and filled: $otpCode'),
  //           backgroundColor: Colors.green,
  //         ),
  //       );
  //     } else {
  //       // Could not extract OTP
  //       print('No text recognized from captcha image');
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text(
  //             'Could not extract OTP from image. Please try again.',
  //           ),
  //           backgroundColor: Colors.orange,
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     print('Error extracting OTP: $e');
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text('Error extracting OTP: $e'),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   } finally {
  //     // Clean up temporary file
  //     if (tempFile != null && await tempFile.exists()) {
  //       // await tempFile.delete();
  //       print('Temporary file deleted');
  //     }
  //   }
  // }

  img.Image applyThreshold(img.Image src, int thresholdValue) {
    for (final pixel in src) {
      final luminance = (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b)
          .round();

      if (luminance < thresholdValue) {
        pixel
          ..r = 0
          ..g = 0
          ..b = 0;
      } else {
        pixel
          ..r = 255
          ..g = 255
          ..b = 255;
      }
    }

    return src;
  }

  Uint8List enhanceCaptchaImage(Uint8List originalBytes) {
    final img.Image? originalImage = img.decodeImage(originalBytes);

    if (originalImage == null) {
      throw Exception("Unable to decode image");
    }

    // 1️⃣ Grayscale
    img.Image grayscale = img.grayscale(originalImage);

    // 2️⃣ Increase contrast
    img.Image contrast = img.adjustColor(grayscale, contrast: 2.0);

    // 3️⃣ Threshold
    img.Image thresholded = applyThreshold(contrast, 140);

    // 4️⃣ Sharpen
    img.Image sharpened = img.convolution(
      thresholded,
      filter: [0, -1, 0, -1, 5, -1, 0, -1, 0],
    );

    return Uint8List.fromList(img.encodePng(sharpened));
  }

  /// Fill the OTP field in the web form via JavaScript
  Future<void> _fillCaptchaField(String otpCode) async {
    final jsCode =
        '''
      var captchaInput = document.getElementById('userCaptcha');
      if (captchaInput) {
        captchaInput.value = '$otpCode';
        captchaInput.dispatchEvent(new Event('input', { bubbles: true }));
        captchaInput.dispatchEvent(new Event('change', { bubbles: true }));
      }
    ''';

    await _controller.runJavaScript(jsCode);
  }

  /// Auto-fill BOID field in the web form via JavaScript
  Future<void> _fillBoidInForm() async {
    final jsCode =
        '''
      var boidInput = document.getElementById('boid');
      if (boidInput) {
        boidInput.value = '$_boid';
        boidInput.dispatchEvent(new Event('input', { bubbles: true }));
        boidInput.dispatchEvent(new Event('change', { bubbles: true }));
        boidInput.focus();
      }
    ''';

    await _controller.runJavaScript(jsCode);
  }

  @override
  void initState() {
    super.initState();
    _classifier = DigitClassifier();
    _classifier.loadModel();
    _textRecognizer = TextRecognizer();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${error.description}'),
                backgroundColor: Colors.red,
              ),
            );
          },
        ),
      )
      ..loadRequest(Uri.parse('https://iporesult.cdsc.com.np/'));
  }

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IPO Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _controller.reload();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: <Widget>[
                // Tappable BOID button
                GestureDetector(
                  onTap: _fillBoidInForm,
                  child: Container(
                    padding: const EdgeInsets.all(8.0),
                    margin: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.blue, width: 2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _boid,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.copy, color: Colors.blue, size: 18),
                      ],
                    ),
                  ),
                ),
                const Text(
                  'Tap BOID to auto-fill form',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                // OTP Input Button
                ElevatedButton.icon(
                  onPressed: _showCaptchaImage,
                  icon: const Icon(Icons.image_search),
                  label: const Text('Extract & Fill OTP'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                // WebView
                Expanded(child: WebViewWidget(controller: _controller)),
              ],
            ),
    );
  }
}

// samplebaase64=  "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",

class DigitClassifier {
  late Interpreter _interpreter;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/models/digit_model.tflite',
    );
  }

  int predict(List<List<List<double>>> input) {
    print(_interpreter.getInputTensor(0).type);

    print(_interpreter.getInputTensor(0).shape);
    print(_interpreter.getOutputTensor(0).shape);
    print(_interpreter.getInputTensor(0).type);

    // Output shape: [1, 10]
    var output = List.generate(1, (_) => List.filled(10, 0.0));

    _interpreter.run([input], output);

    // Get index of highest probability
    double maxValue = output[0][0];
    int maxIndex = 0;

    for (int i = 1; i < 10; i++) {
      if (output[0][i] > maxValue) {
        maxValue = output[0][i];
        maxIndex = i;
      }
    }

    print("Predicted: $maxIndex  Confidence: $maxValue");

    return maxIndex;
  }
}
