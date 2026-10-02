// lib/features/quran/data/models/error_bookmark_model.dart
class ErrorBookmarkModel {
  final int? id;
  final String? recorde;
  final int surahNumber;
  final int verseNumber;
  final int wordIndex;
  final String wordText;
  final String errorsData;
  final String createdAt;
  final int color;

  ErrorBookmarkModel({
    this.id,
    this.recorde
,    required this.surahNumber,
    required this.verseNumber,
    required this.wordIndex,
    required this.wordText,
    required this.errorsData,
    required this.createdAt,  this.color = 4294922834,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recorde':recorde,
      'surah_number': surahNumber,
      'verse_number': verseNumber,
      'word_index': wordIndex,
      'word_text': wordText,
      'errors_data': errorsData,
      'color': color,
      'created_at': createdAt,
    };
  }

  factory ErrorBookmarkModel.fromMap(Map<String, dynamic> map) {
    return ErrorBookmarkModel(
      id: map['id'],
      recorde: map['recorde'],
      surahNumber: map['surah_number'],
      verseNumber: map['verse_number'],
      wordIndex: map['word_index'],
      wordText: map['word_text'],
      errorsData: map['errors_data'],
      createdAt: map['created_at'],
      color: map['color'] ?? 4294922834,
    );
  }
}
