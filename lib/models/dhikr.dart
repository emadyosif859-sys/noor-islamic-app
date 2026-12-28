enum DhikrCategory {
  morning('أذكار الصباح'),
  evening('أذكار المساء'),
  afterPrayer('بعد الصلاة'),
  sleep('أذكار النوم'),
  general('أذكار متنوعة');

  const DhikrCategory(this.label);
  final String label;
}

class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.category,
    required this.text,
    required this.targetCount,
    this.virtue,
    this.reference,
  });

  final String id;
  final DhikrCategory category;
  final String text;
  final int targetCount;
  final String? virtue;
  final String? reference;
}

class TasbihPreset {
  const TasbihPreset({
    required this.id,
    required this.phrase,
    required this.target,
  });

  final String id;
  final String phrase;
  final int target;
}
