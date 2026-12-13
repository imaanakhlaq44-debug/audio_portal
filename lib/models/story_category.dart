import 'package:flutter/material.dart';

import 'series.dart';

enum StoryCategory { prophets, moral }

extension StoryCategoryX on StoryCategory {
  String get label {
    switch (this) {
      case StoryCategory.prophets:
        return 'Prophets';
      case StoryCategory.moral:
        return 'Moral Stories';
    }
  }

  /// The label in the language the child is listening in.
  String labelIn(StoryLanguage language) {
    if (language == StoryLanguage.english) return label;
    switch (this) {
      case StoryCategory.prophets:
        return 'انبیاء کرام';
      case StoryCategory.moral:
        return 'اخلاقی کہانیاں';
    }
  }

  IconData get icon {
    switch (this) {
      case StoryCategory.prophets:
        return Icons.auto_awesome;
      case StoryCategory.moral:
        return Icons.favorite;
    }
  }
}
