import 'package:dio/dio.dart';

Future<MultipartFile> createSpeechFile(String source) {
  return MultipartFile.fromFile(source, filename: 'speech.wav');
}
