part of 'download_cubit.dart';

@immutable
abstract class DownloadState {}

/// Represents the initial state before any download operation begins.
class DownloadInitial extends DownloadState {}

/// Indicates that a download is currently in progress.
///
/// The [progress] value is normalized between 0.0 and 1.0, where
/// 0.0 means the download has not started and 1.0 means it is complete.
class DownloadLoading extends DownloadState {
  final double progress;
  DownloadLoading(this.progress);
}

/// Indicates that a download has been paused.
///
/// The [progress] property reflects the percentage of the file that has
/// already been downloaded before the pause.
class DownloadPaused extends DownloadState {
  final double progress;
  DownloadPaused(this.progress);
}

/// Represents a successfully completed download.
///
/// The [filePath] contains the local file path where the downloaded content
/// has been saved.
class DownloadSuccess extends DownloadState {
  final String filePath;
  DownloadSuccess(this.filePath);
}

/// Indicates that a download item was successfully deleted.
class DeleteSuccess extends DownloadState {}

/// Represents a failed download operation.
///
/// The [message] contains a human-readable explanation of the error.
class DownloadError extends DownloadState {
  final String message;
  DownloadError(this.message);
}
