import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class DiagnosticResult {
  final String label;
  final double confidence;
  DiagnosticResult(this.label, this.confidence);
}

class DiagnosticService {
  static const String _modelAsset = 'assets/model/model.tflite';
  static const String _labelsAsset = 'assets/model/labels.txt';
  static const int _inputSize = 224;

  Interpreter? _interpreter;
  List<String> _labels = const [];
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    try {
      _interpreter = await Interpreter.fromAsset(_modelAsset);
      final raw = await rootBundle.loadString(_labelsAsset);
      _labels = raw.split(RegExp(r'\r?\n')).where((e) => e.trim().isNotEmpty).toList();
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  bool get isReady => _ready;

  Future<DiagnosticResult?> predict(File file) async {
    if (!_ready) {
      await init();
      if (!_ready) return null;
    }
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    final resized = img.copyResize(decoded, width: _inputSize, height: _inputSize);
    final input = _imageToFloat32(resized);

    final outputShape = _interpreter!.getOutputTensor(0).shape;
    final outputSize = outputShape.reduce((a, b) => a * b);
    final output = List.filled(outputSize, 0.0).reshape(outputShape);

    _interpreter!.run(input, output);

    final flat = output.first as List;
    final scores = List<double>.generate(flat.length, (i) => (flat[i] as num).toDouble());

    int bestIdx = 0;
    double bestScore = scores[0];
    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > bestScore) {
        bestScore = scores[i];
        bestIdx = i;
      }
    }
    final label = bestIdx < _labels.length ? _labels[bestIdx] : 'Classe $bestIdx';
    return DiagnosticResult(label, bestScore.clamp(0.0, 1.0).toDouble());
  }

  List<List<List<List<double>>>> _imageToFloat32(img.Image image) {
    final buf = List.generate(
      1,
      (_) => List.generate(
        _inputSize,
        (y) => List.generate(_inputSize, (x) {
          final p = image.getPixel(x, y);
          return [p.r / 255.0, p.g / 255.0, p.b / 255.0];
        }),
      ),
    );
    return buf;
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _ready = false;
  }
}
