import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class TransferProgress {
  final String fileName;
  final int bytesTransferred;
  final int totalBytes;
  final double progress;
  final bool isComplete;
  final String? error;
  final String? deviceName;
  final double speedMBps; // Transfer speed in MB/s
  final DateTime startTime;
  final bool isSending; // true = sending, false = receiving

  TransferProgress({
    required this.fileName,
    required this.bytesTransferred,
    required this.totalBytes,
    required this.progress,
    this.isComplete = false,
    this.error,
    this.deviceName,
    this.speedMBps = 0.0,
    DateTime? startTime,
    this.isSending = false,
  }) : startTime = startTime ?? DateTime.now();

  String get progressPercentage => '${(progress * 100).toStringAsFixed(1)}%';

  String get speedText =>
      speedMBps > 0 ? '${speedMBps.toStringAsFixed(2)} MB/s' : '';
}

class DownloadedFile {
  final String fileName;
  final String filePath;
  final int fileSize;
  final DateTime downloadTime;
  final String? senderDevice;

  DownloadedFile({
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.downloadTime,
    this.senderDevice,
  });

  String get fileSizeFormatted => _formatBytes(fileSize);

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

class PairingRequest {
  final String deviceName;
  final String ipAddress;
  final DateTime timestamp;
  bool isApproved;

  PairingRequest({
    required this.deviceName,
    required this.ipAddress,
    required this.timestamp,
    this.isApproved = false,
  });
}

class FileTransferService extends ChangeNotifier {
  static const int defaultPort = 8080;
  HttpServer? _server;
  bool _isServerRunning = false;
  final Map<String, TransferProgress> _transfers = {};
  final List<PairingRequest> _pairingRequests = [];
  final Set<String> _approvedDevices = {};
  final List<DownloadedFile> _downloadHistory = [];
  final Map<String, CancelToken> _fileCancelTokens = {};
  final Map<String, Completer<bool>> _pendingFileAcceptance = {};

  // Increased timeouts for large files (2.3GB+)
  late final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(minutes: 30),
    receiveTimeout: const Duration(minutes: 30),
    sendTimeout: const Duration(minutes: 30),
    receiveDataWhenStatusError: true,
  ));

  bool get isServerRunning => _isServerRunning;
  Map<String, TransferProgress> get transfers => _transfers;
  List<PairingRequest> get pairingRequests => _pairingRequests;
  List<DownloadedFile> get downloadHistory => _downloadHistory;

  // Callbacks for notifications
  Function(String fileName, double progress, bool isComplete)?
      onReceiveProgress;
  Function(String deviceName, String ipAddress)? onPairingRequest;
  Function(String message)? onNotification;
  Function(String fileName, String senderIp, VoidCallback onAccept,
      VoidCallback onReject)? onFileReceiveRequest;

  void approvePairing(String ipAddress) {
    _approvedDevices.add(ipAddress);
    final request = _pairingRequests.firstWhere(
      (r) => r.ipAddress == ipAddress,
      orElse: () => PairingRequest(
        deviceName: 'Unknown',
        ipAddress: ipAddress,
        timestamp: DateTime.now(),
      ),
    );
    request.isApproved = true;
    notifyListeners();
    onNotification?.call('✅ ${request.deviceName} paired successfully');
  }

  void rejectPairing(String ipAddress) {
    _pairingRequests.removeWhere((r) => r.ipAddress == ipAddress);
    notifyListeners();
  }

  Future<bool> startServer(String ipAddress) async {
    if (_isServerRunning) {
      await stopServer();
    }

    try {
      _server = await HttpServer.bind(
        InternetAddress.anyIPv4,
        defaultPort,
        shared: true,
      );

      // Increase connection timeout
      _server!.idleTimeout = const Duration(minutes: 30);

      _server!.listen(
        (HttpRequest request) async {
          _handleHttpRequest(request);
        },
        onError: (error) {
          debugPrint('Server error: $error');
        },
      );

      _isServerRunning = true;
      debugPrint('Server started at http://$ipAddress:$defaultPort');
      onNotification?.call('📡 Server started - Ready to receive');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error starting server: $e');
      _isServerRunning = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> stopServer() async {
    if (_server != null) {
      await _server!.close(force: true);
      _server = null;
      _isServerRunning = false;
      notifyListeners();
      debugPrint('Server stopped');
    }
  }

  Future<void> _handleHttpRequest(HttpRequest request) async {
    final senderIp = request.connectionInfo?.remoteAddress.address ?? 'Unknown';

    if (request.method == 'POST' && request.uri.path == '/pair') {
      await _handlePairingRequest(request, senderIp);
    } else if (request.method == 'POST' && request.uri.path == '/upload') {
      await _handleUpload(request, senderIp);
    } else if (request.method == 'GET' && request.uri.path == '/ping') {
      request.response
        ..statusCode = HttpStatus.ok
        ..write('pong')
        ..close();
    } else {
      request.response
        ..statusCode = HttpStatus.notFound
        ..write('Not Found')
        ..close();
    }
  }

  Future<void> _handlePairingRequest(
      HttpRequest request, String senderIp) async {
    try {
      final body = await utf8.decoder.bind(request).join();
      final deviceName = body.isNotEmpty ? body : 'Unknown Device';

      final pairingRequest = PairingRequest(
        deviceName: deviceName,
        ipAddress: senderIp,
        timestamp: DateTime.now(),
      );

      _pairingRequests.add(pairingRequest);
      notifyListeners();

      onPairingRequest?.call(deviceName, senderIp);
      onNotification?.call('🔔 Pairing request from $deviceName');

      request.response
        ..statusCode = HttpStatus.ok
        ..write('Pairing request received')
        ..close();
    } catch (e) {
      debugPrint('Error handling pairing request: $e');
      request.response
        ..statusCode = HttpStatus.badRequest
        ..close();
    }
  }

  Future<void> _handleUpload(HttpRequest request, String senderIp) async {
    // Auto-approve device on first contact (simplified for now)
    if (!_approvedDevices.contains(senderIp)) {
      _approvedDevices.add(senderIp);
      debugPrint('Auto-approved device: $senderIp');
    }

    try {
      // Increase request timeout for large files
      request.response.deadline = const Duration(minutes: 30);

      final contentType = request.headers.contentType;

      if (contentType == null ||
          contentType.mimeType != 'multipart/form-data') {
        request.response
          ..statusCode = HttpStatus.badRequest
          ..write('Must be multipart/form-data')
          ..close();
        return;
      }

      final boundary = contentType.parameters['boundary'];
      if (boundary == null) {
        request.response
          ..statusCode = HttpStatus.badRequest
          ..write('No boundary found')
          ..close();
        return;
      }

      // Get content length for progress tracking
      final contentLength = request.headers.contentLength;

      // Stream request body to handle large files efficiently
      String? fileName;
      int receivedBytes = 0;
      final totalBytes = contentLength > 0 ? contentLength : 0;
      File? targetFile;
      IOSink? fileSink;

      try {
        // Simple multipart parsing for filename
        bool inHeaders = true;
        final headerBuffer = StringBuffer();

        await for (final chunk in request) {
          if (inHeaders) {
            // Parse headers to get filename
            headerBuffer.write(String.fromCharCodes(chunk));
            final headers = headerBuffer.toString();

            if (headers.contains('\r\n\r\n')) {
              inHeaders = false;
              final match = RegExp(r'filename="([^"]+)"').firstMatch(headers);
              if (match != null) {
                fileName = match.group(1)!;

                // Wait for user to accept or reject the file
                final completer = Completer<bool>();
                _pendingFileAcceptance[fileName] = completer;

                onFileReceiveRequest?.call(
                  fileName,
                  senderIp,
                  () => completer.complete(true), // onAccept
                  () => completer.complete(false), // onReject
                );

                // Wait for user decision (with 2 minute timeout)
                final accepted = await completer.future.timeout(
                  const Duration(minutes: 2),
                  onTimeout: () => false,
                );

                _pendingFileAcceptance.remove(fileName);

                if (!accepted) {
                  request.response
                    ..statusCode = HttpStatus.forbidden
                    ..write('Receiver rejected the file')
                    ..close();
                  onNotification?.call('❌ Rejected: $fileName');
                  return;
                }

                // Setup file for writing in Downloads/localshare folder
                Directory downloadsDir;
                if (Platform.isAndroid) {
                  // Use public Downloads folder for Android (user accessible)
                  final dir =
                      Directory('/storage/emulated/0/Download/localshare');
                  downloadsDir = dir;
                } else {
                  // Use system Downloads for other platforms
                  final dir = await getDownloadsDirectory() ??
                      await getApplicationDocumentsDirectory();
                  downloadsDir = Directory('${dir.path}/localshare');
                }

                if (!await downloadsDir.exists()) {
                  await downloadsDir.create(recursive: true);
                }

                onNotification?.call('📥 Receiving: $fileName');

                final filePath = path.join(downloadsDir.path, fileName);
                targetFile = File(filePath);
                fileSink = targetFile.openWrite();

                // Write remaining data from this chunk
                final dataStart = headers.indexOf('\r\n\r\n') + 4;
                if (dataStart < chunk.length) {
                  final dataChunk = chunk.sublist(dataStart);
                  fileSink.add(dataChunk);
                  receivedBytes += dataChunk.length;
                }
              }
            }
          } else if (fileSink != null && fileName != null) {
            // Write file data
            fileSink.add(chunk);
            receivedBytes += chunk.length;

            if (totalBytes > 0) {
              final progress = (receivedBytes / totalBytes).clamp(0.0, 1.0);
              _updateTransferProgress(
                fileName,
                receivedBytes,
                totalBytes,
                progress,
                isSending: false,
              );
              onReceiveProgress?.call(fileName, progress * 100, false);
            }
          }
        }

        if (fileSink != null && fileName != null && targetFile != null) {
          await fileSink.flush();
          await fileSink.close();

          _updateTransferProgress(
            fileName,
            receivedBytes,
            receivedBytes,
            1.0,
            isComplete: true,
            isSending: false,
          );

          // Add to download history
          addToDownloadHistory(
            fileName,
            targetFile.path,
            receivedBytes,
            senderDevice: senderIp,
          );

          onReceiveProgress?.call(fileName, 100, true);
          onNotification?.call('✅ Received: $fileName');

          debugPrint('File saved: ${targetFile.path} ($receivedBytes bytes)');

          request.response
            ..statusCode = HttpStatus.ok
            ..write('File uploaded successfully')
            ..close();
          return;
        }
      } catch (e) {
        if (fileSink != null) {
          await fileSink.close();
        }
        debugPrint('Error writing file: $e');
        if (fileName != null) {
          onNotification?.call('❌ Failed to receive: $fileName');
        }
        rethrow;
      }

      request.response
        ..statusCode = HttpStatus.badRequest
        ..write('No file found in request')
        ..close();
    } catch (e) {
      debugPrint('Error handling upload: $e');
      request.response
        ..statusCode = HttpStatus.internalServerError
        ..write('Upload failed: $e')
        ..close();
    }
  }

  Future<bool> requestPairing(String targetIp, String deviceName) async {
    try {
      final url = 'http://$targetIp:$defaultPort/pair';
      final response = await _dio.post(
        url,
        data: deviceName,
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200) {
        onNotification?.call('🔔 Pairing request sent');
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error sending pairing request: $e');
      onNotification?.call('❌ Failed to send pairing request');
      return false;
    }
  }

  Future<bool> sendFile(String filePath, String targetIp) async {
    final fileName = path.basename(filePath);

    try {
      final file = File(filePath);
      if (!await file.exists()) {
        debugPrint('File does not exist: $filePath');
        onNotification?.call('❌ File not found');
        return false;
      }

      final fileSize = await file.length();
      onNotification?.call('📤 Sending: $fileName');

      // Create cancel token for this file
      final cancelToken = CancelToken();
      _fileCancelTokens[fileName] = cancelToken;

      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
      });

      final url = 'http://$targetIp:$defaultPort/upload';

      // Send in background with extended timeouts
      await _dio.post(
        url,
        data: formData,
        cancelToken: cancelToken,
        options: Options(
          headers: {
            'Connection': 'keep-alive',
          },
          // Increased timeouts for 2.3GB+ files
          sendTimeout: const Duration(minutes: 30),
          receiveTimeout: const Duration(minutes: 30),
        ),
        onSendProgress: (sent, total) {
          final progress = total > 0 ? sent / total : 0.0;
          _updateTransferProgress(
            fileName,
            sent,
            total,
            progress,
            isSending: true,
          );
        },
      );

      _updateTransferProgress(
        fileName,
        fileSize,
        fileSize,
        1.0,
        isComplete: true,
        isSending: true,
      );

      onNotification?.call('✅ Sent: $fileName');
      return true;
    } catch (e) {
      debugPrint('Error sending file: $e');

      // Check if receiver rejected
      String errorMsg = 'Failed to send';
      if (e.toString().contains('403') ||
          e.toString().contains('Forbidden') ||
          e.toString().contains('rejected')) {
        errorMsg = 'Receiver rejected the file';
      }

      onNotification?.call('❌ $errorMsg: $fileName');
      _updateTransferProgress(
        fileName,
        0,
        0,
        0,
        error: errorMsg,
        isSending: true,
      );
      return false;
    }
  }

  void _updateTransferProgress(
    String fileName,
    int bytesTransferred,
    int totalBytes,
    double progress, {
    bool isComplete = false,
    String? error,
    bool isSending = false,
  }) {
    // Calculate speed
    final existing = _transfers[fileName];
    final startTime = existing?.startTime ?? DateTime.now();
    final elapsed =
        DateTime.now().difference(startTime).inMilliseconds / 1000.0;
    final speedMBps =
        elapsed > 0 ? (bytesTransferred / (1024 * 1024)) / elapsed : 0.0;

    _transfers[fileName] = TransferProgress(
      fileName: fileName,
      bytesTransferred: bytesTransferred,
      totalBytes: totalBytes,
      progress: progress,
      isComplete: isComplete,
      error: error,
      speedMBps: speedMBps,
      startTime: startTime,
      isSending: isSending,
    );
    notifyListeners();
  }

  void cancelTransfer(String fileName) {
    _fileCancelTokens[fileName]?.cancel('Transfer cancelled by user');
    _fileCancelTokens.remove(fileName);
    notifyListeners();
  }

  void cancelAllTransfers() {
    for (var token in _fileCancelTokens.values) {
      token.cancel('All transfers cancelled');
    }
    _fileCancelTokens.clear();
    notifyListeners();
  }

  void clearTransfers() {
    _transfers.clear();
    notifyListeners();
  }

  void addToDownloadHistory(String fileName, String filePath, int fileSize,
      {String? senderDevice}) {
    _downloadHistory.add(DownloadedFile(
      fileName: fileName,
      filePath: filePath,
      fileSize: fileSize,
      downloadTime: DateTime.now(),
      senderDevice: senderDevice,
    ));
    notifyListeners();
  }

  void clearDownloadHistory() {
    _downloadHistory.clear();
    notifyListeners();
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  void dispose() {
    stopServer();
    _dio.close();
    super.dispose();
  }
}
