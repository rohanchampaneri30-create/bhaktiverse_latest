class GitaVerse {
  final String id;
  final int chapterNo;
  final int verseNo;
  final String sanskrit;
  final String english;
  final String hindi;
  final String gujarati;
  final String? audioUrl;

  const GitaVerse({
    required this.id,
    required this.chapterNo,
    required this.verseNo,
    required this.sanskrit,
    required this.english,
    required this.hindi,
    required this.gujarati,
    this.audioUrl,
  });

  factory GitaVerse.fromMap(String id, Map<String, dynamic> map) {
    return GitaVerse(
      id: id,
      chapterNo: (map['chapterNo'] as num?)?.toInt() ?? 0,
      verseNo: (map['verseNo'] as num?)?.toInt() ?? 0,
      sanskrit: map['sanskrit'] as String? ?? '',
      english: map['english'] as String? ?? '',
      hindi: map['hindi'] as String? ?? '',
      gujarati: map['gujarati'] as String? ?? '',
      audioUrl: map['audioUrl'] as String?,
    );
  }
}
