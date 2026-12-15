import 'package:dio/dio.dart';

Future<MultipartFile> createSpeechMultipart(String path) {
  return MultipartFile.fromFile(path, filename: 'speech.wav');
}
