import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:ielts_learning/core/configs/env_config.dart';
import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

/// Service để xử lý phát âm (Text-to-Speech)
/// Sử dụng API TTS từ server
@lazySingleton
class PronunciationService {
  final Dio _dio;
  AudioPlayer? _player;
  File? _tempFile;

  PronunciationService(@Named('authorized') this._dio);

  /// Phát âm một từ/cụm từ
  /// 
  /// [text]: Từ hoặc cụm từ cần phát âm
  /// [lang]: Ngôn ngữ (mặc định: 'en')
  /// [onComplete]: Callback khi phát âm xong
  /// [onError]: Callback khi có lỗi
  Future<void> play({
    required String text,
    String lang = 'en',
    Function()? onComplete,
    Function(String error)? onError,
  }) async {
    try {
      // Stop audio hiện tại nếu đang phát
      await stop();

      final url =
          '${EnvConfig.baseUrl}/v1/tts?text=${Uri.encodeComponent(text)}&lang=$lang';

      final response = await _dio.get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'accept': 'audio/mpeg'},
        ),
      );

      final bytes = Uint8List.fromList(response.data ?? []);
      if (bytes.isEmpty) throw Exception('No audio data');

      // Lưu vào file tạm
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/${text.replaceAll(RegExp(r"[^A-Za-z0-9]"), '_')}_${DateTime.now().millisecondsSinceEpoch}.mp3',
      );
      await file.writeAsBytes(bytes);

      // Khởi tạo player mới
      _player = AudioPlayer();
      _tempFile = file;

      await _player!.setFilePath(file.path);
      await _player!.play();

      // Lắng nghe completion
      _player!.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          onComplete?.call();
        }
      });
    } catch (e) {
      onError?.call(e.toString());
    }
  }

  /// Dừng phát âm
  Future<void> stop() async {
    await _player?.stop();
    await _player?.dispose();
    _player = null;

    // Xóa file tạm nếu có
    if (_tempFile != null && _tempFile!.existsSync()) {
      try {
        await _tempFile!.delete();
      } catch (_) {}
      _tempFile = null;
    }
  }

  /// Kiểm tra xem có đang phát không
  bool get isPlaying => _player?.playing ?? false;

  /// Cleanup khi dispose
  Future<void> dispose() async {
    await stop();
  }
}

