import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/adhkar_data.dart';
import '../models/dhikr.dart';
import '../theme/app_theme.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({
    super.key,
    required this.initialTasbihTotal,
    required this.onTasbihTotalChanged,
  });

  final int initialTasbihTotal;
  final ValueChanged<int> onTasbihTotalChanged;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  DhikrCategory _category = DhikrCategory.morning;
  final Map<String, int> _progress = {};

  TasbihPreset _preset = tasbihPresets.first;
  int _tasbihCount = 0;
  int _tasbihCycles = 0;
  late int _tasbihTotal;

  @override
  void initState() {
    super.initState();
    _tasbihTotal = widget.initialTasbihTotal;
  }

  void _incrementDhikr(DhikrItem item) {
    final current = _progress[item.id] ?? 0;
    if (current >= item.targetCount) return;
    HapticFeedback.lightImpact();
    setState(() {
      _progress[item.id] = current + 1;
    });
    if (current + 1 == item.targetCount) {
      HapticFeedback.mediumImpact();
    }
  }

  void _resetCategory() {
    setState(() {
      for (final item in adhkarCollection.where((e) => e.category == _category)) {
        _progress.remove(item.id);
      }
    });
  }

  void _tapTasbih() {
    HapticFeedback.selectionClick();
    setState(() {
      _tasbihCount += 1;
      _tasbihTotal += 1;
      if (_tasbihCount >= _preset.target) {
        _tasbihCycles += 1;
        _tasbihCount = 0;
        HapticFeedback.heavyImpact();
      }
    });
    widget.onTasbihTotalChanged(_tasbihTotal);
  }

  void _resetTasbih() {
    setState(() {
      _tasbihCount = 0;
      _tasbihCycles = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = adhkarCollection
        .where((item) => item.category == _category)
        .toList();
    final completedCount =
        items.where((item) => (_progress[item.id] ?? 0) >= item.targetCount).length;
    final overallProgress =
        items.isEmpty ? 0.0 : completedCount / items.length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الأذكار والمسبحة'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'الأذكار اليومية'),
              Tab(text: 'المسبحة الإلكترونية'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Adhkar
            Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      for (final cat in DhikrCategory.values) ...[
                        ChoiceChip(
                          label: Text(cat.label),
                          selected: _category == cat,
                          onSelected: (_) => setState(() => _category = cat),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'أنجزت $completedCount من ${items.length} ذكراً',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: overallProgress,
                                    minHeight: 7,
                                    backgroundColor: scheme.primaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'إعادة العدادات',
                            icon: const Icon(Icons.refresh_rounded),
                            onPressed: _resetCategory,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final item = items[index];
                      final count = _progress[item.id] ?? 0;
                      final done = count >= item.targetCount;
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        color: done
                            ? scheme.primaryContainer.withValues(alpha: 0.45)
                            : scheme.surface,
                        child: InkWell(
                          onTap: () => _incrementDhikr(item),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  item.text,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    height: 1.9,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (item.virtue != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    item.virtue!,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: scheme.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    if (item.reference != null)
                                      Text(
                                        item.reference!,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: done
                                            ? AppColors.emerald
                                            : scheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (done) ...[
                                            const Icon(
                                              Icons.check_rounded,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 4),
                                          ],
                                          Text(
                                            '$count / ${item.targetCount}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13.5,
                                              color: done
                                                  ? Colors.white
                                                  : scheme.primary,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // Tab 2: Digital Tasbih
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final preset in tasbihPresets) ...[
                          ChoiceChip(
                            label: Text(preset.phrase),
                            selected: _preset.id == preset.id,
                            onSelected: (_) {
                              setState(() {
                                _preset = preset;
                                _tasbihCount = 0;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatBox(
                          label: 'الدورات المكتملة',
                          value: '$_tasbihCycles',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatBox(
                          label: 'إجمالي التسبيحات',
                          value: '$_tasbihTotal',
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    _preset.phrase,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'الهدف: ${_preset.target} مرة',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: _tapTasbih,
                    child: SizedBox(
                      width: 220,
                      height: 220,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 220,
                            height: 220,
                            child: CircularProgressIndicator(
                              value: _preset.target == 0
                                  ? 0
                                  : _tasbihCount / _preset.target,
                              strokeWidth: 10,
                              backgroundColor: scheme.primaryContainer,
                              color: AppColors.gold,
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Container(
                            width: 186,
                            height: 186,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: [
                                  AppColors.emeraldLight,
                                  AppColors.emeraldDark,
                                ],
                              ),
                              border: Border.all(
                                color: AppColors.goldBright.withValues(alpha: 0.55),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.emerald.withValues(alpha: 0.3),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$_tasbihCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 54,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                                Text(
                                  'اضغط للتسبيح',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: _resetTasbih,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: const Text('تصفير العداد الحالي'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: scheme.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
