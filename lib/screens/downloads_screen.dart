import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:open_filex/open_filex.dart';
import '../services/file_transfer_service.dart';

class DownloadsScreen extends Scaffold {
  DownloadsScreen({super.key})
      : super(
          appBar: AppBar(
            title: const Text('Downloads'),
            actions: [
              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () {
                    _showClearHistoryDialog(context);
                  },
                  tooltip: 'Clear History',
                ),
              ),
            ],
          ),
          body: Consumer<FileTransferService>(
            builder: (context, transferService, child) {
              final downloads = transferService.downloadHistory;

              if (downloads.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.download_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No downloads yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Files you receive will appear here',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: downloads.length,
                itemBuilder: (context, index) {
                  final download = downloads[downloads.length - 1 - index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(
                          _getFileIcon(download.fileName),
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        download.fileName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            '${download.fileSizeFormatted} • ${_formatDateTime(download.downloadTime)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          if (download.senderDevice != null)
                            Text(
                              'From: ${download.senderDevice}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.open_in_new),
                        onPressed: () {
                          OpenFilex.open(download.filePath);
                        },
                        tooltip: 'Open File',
                      ),
                      onTap: () {
                        _showFileDetails(context, download);
                      },
                    ),
                  );
                },
              );
            },
          ),
        );

  static IconData _getFileIcon(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(ext)) {
      return Icons.image;
    } else if (['mp4', 'avi', 'mkv', 'mov', 'wmv'].contains(ext)) {
      return Icons.video_file;
    } else if (['mp3', 'wav', 'flac', 'aac', 'm4a'].contains(ext)) {
      return Icons.audio_file;
    } else if (['pdf'].contains(ext)) {
      return Icons.picture_as_pdf;
    } else if (['doc', 'docx', 'txt', 'rtf'].contains(ext)) {
      return Icons.description;
    } else if (['zip', 'rar', '7z', 'tar', 'gz'].contains(ext)) {
      return Icons.folder_zip;
    } else if (['apk'].contains(ext)) {
      return Icons.android;
    }
    return Icons.insert_drive_file;
  }

  static String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  static void _showFileDetails(BuildContext context, DownloadedFile download) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('File Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Name', download.fileName),
            const SizedBox(height: 8),
            _buildDetailRow('Size', download.fileSizeFormatted),
            const SizedBox(height: 8),
            _buildDetailRow(
              'Downloaded',
              _formatDateTime(download.downloadTime),
            ),
            if (download.senderDevice != null) ...[
              const SizedBox(height: 8),
              _buildDetailRow('From', download.senderDevice!),
            ],
            const SizedBox(height: 8),
            _buildDetailRow('Path', download.filePath, isPath: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              OpenFilex.open(download.filePath);
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Open'),
          ),
        ],
      ),
    );
  }

  static Widget _buildDetailRow(String label, String value,
      {bool isPath = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: isPath ? 11 : 14,
            color: Colors.grey[800],
          ),
          maxLines: isPath ? 3 : 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  static void _showClearHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Download History?'),
        content: const Text(
          'This will only remove the history list. Your downloaded files will remain in the Downloads/localshare folder.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Provider.of<FileTransferService>(context, listen: false)
                  .clearDownloadHistory();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Download history cleared'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
