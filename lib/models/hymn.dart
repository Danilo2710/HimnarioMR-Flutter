class HymnContentItem {
  HymnContentItem({
    required this.type,
    required this.text,
    this.number,
  });

  final String type; // 'stanza' | 'chorus' | 'coda'
  final String text;
  final int? number;

  factory HymnContentItem.fromJson(Map<String, dynamic> json) {
    final rawNum = json['number'];
    int? parsedNum;
    if (rawNum is int) {
      parsedNum = rawNum;
    } else if (rawNum != null) {
      parsedNum = int.tryParse(rawNum.toString());
    }
    return HymnContentItem(
      type: (json['type'] ?? 'stanza').toString(),
      text: (json['text'] ?? '').toString(),
      number: parsedNum,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        if (number != null) 'number': number,
        'text': text,
      };
}

class Hymn {
  Hymn({
    required this.number,
    required this.title,
    required this.content,
    this.musicNote,
    this.author,
    this.translator,
  })  : lowerTitle = title.toLowerCase(),
        numberString = number.toString(),
        lowerSearchContent = [
          ...content.map((c) => c.text),
          author ?? '',
          translator ?? '',
        ].join(' ').toLowerCase();

  final int number;
  final String title;
  final String? musicNote;
  final List<HymnContentItem> content;
  final String? author;
  final String? translator;

  final String lowerTitle;
  final String numberString;
  final String lowerSearchContent;

  factory Hymn.fromJson(Map<String, dynamic> json) {
    final rawNum = json['number'];
    final numVal = rawNum is int ? rawNum : int.tryParse('$rawNum') ?? 0;
    final rawContent = json['content'] as List<dynamic>? ?? const [];
    return Hymn(
      number: numVal,
      title: (json['title'] ?? '').toString(),
      musicNote: json['musicNote']?.toString(),
      content: rawContent
          .whereType<Map>()
          .map((e) => HymnContentItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      author: json['author']?.toString(),
      translator: json['translator']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'number': number,
        'title': title,
        if (musicNote != null) 'musicNote': musicNote,
        'content': content.map((e) => e.toJson()).toList(),
        if (author != null) 'author': author,
        if (translator != null) 'translator': translator,
      };
}
