enum CourseFileType {
  pdf('PDF', 'PDF'),
  zip('ZIP', 'ZIP'),
  doc('DOC', 'DOCX');

  const CourseFileType(this.badge, this.fileExtension);

  final String badge;
  final String fileExtension;
}

class CourseFileModel {
  const CourseFileModel({
    required this.name,
    required this.type,
    required this.sizeInKb,
    this.isDownloaded = false,
    this.downloadProgress,
    this.section,
    this.downloadUrl,
  });

  final String name;
  final CourseFileType type;
  final int sizeInKb;
  final bool isDownloaded;
  final double? downloadProgress;
  final String? section;
  final String? downloadUrl;

  bool get isDownloading => !isDownloaded && downloadProgress != null;

  String get sizeLabel => formatSize(sizeInKb);

  String get subtitle => '${type.fileExtension} · $sizeLabel';

  static String formatSize(int kb) {
    if (kb < 1024) return '$kb KB';

    final mb = kb / 1024;

    return '${mb.toStringAsFixed(mb >= 10 ? 0 : 1)} MB';
  }
}