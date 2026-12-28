import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/prayer_times.dart';
import '../services/hijri_date_service.dart';
import '../services/qibla_service.dart';
import '../theme/app_theme.dart';

class QiblaCalendarScreen extends StatefulWidget {
  const QiblaCalendarScreen({
    super.key,
    required this.selectedCity,
    required this.hijriOffset,
    required this.onHijriOffsetChanged,
  });

  final CityLocation selectedCity;
  final int hijriOffset;
  final ValueChanged<int> onHijriOffsetChanged;

  @override
  State<QiblaCalendarScreen> createState() => _QiblaCalendarScreenState();
}

class _QiblaCalendarScreenState extends State<QiblaCalendarScreen> {
  /// Simulated/manual compass heading (0° = North) for testing alignment without a magnetometer.
  double _heading = 0.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final qibla = QiblaService.calculate(
      widget.selectedCity.latitude,
      widget.selectedCity.longitude,
    );
    final diff = ((qibla.bearingDegrees - _heading + 540) % 360) - 180;
    final aligned = diff.abs() <= 5.0;

    final now = DateTime.now();
    final todayHijri = HijriDateService.fromGregorian(
      now,
      dayOffset: widget.hijriOffset,
    );
    final daysInMonth = HijriDateService.daysInMonth(
      todayHijri.year,
      todayHijri.month,
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('القبلة والتقويم الهجري'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'اتجاه القبلة'),
              Tab(text: 'التقويم الهجري'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Qibla compass
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.location_on_rounded,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.selectedCity.arabicName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'اتجاه القبلة: ${qibla.bearingDegrees.toStringAsFixed(1)}° (${qibla.cardinalDirectionArabic})',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${qibla.distanceKm.round()} كم',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: scheme.primary,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              'إلى الكعبة',
                              style: TextStyle(
                                fontSize: 11,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 268,
                    height: 268,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.surface,
                      border: Border.all(
                        color: aligned ? AppColors.emerald : AppColors.gold,
                        width: aligned ? 4 : 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (aligned ? AppColors.emerald : AppColors.gold)
                              .withValues(alpha: aligned ? 0.35 : 0.14),
                          blurRadius: aligned ? 28 : 16,
                        ),
                      ],
                    ),
                    child: CustomPaint(
                      painter: _QiblaCompassPainter(
                        qiblaBearingDeg: qibla.bearingDegrees,
                        deviceHeadingDeg: _heading,
                        aligned: aligned,
                        primaryColor: scheme.primary,
                        mutedColor: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: aligned
                          ? AppColors.emerald
                          : scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      aligned
                          ? 'أنت الآن مواجه للقبلة المشرفة'
                          : 'وجّه السهم الذهبي نحو الأعلى (${diff.abs().round()}°)',
                      style: TextStyle(
                        color: aligned ? Colors.white : scheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'معايرة اتجاه الهاتف (تجريبي)',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              '${_heading.round()}°',
                              style: TextStyle(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _heading,
                          min: 0,
                          max: 359,
                          onChanged: (v) => setState(() => _heading = v),
                        ),
                        Text(
                          'ملاحظة: عند ربط حساس البوصلة (flutter_compass) على الهاتف سيتحرك السهم تلقائياً مع اتجاه الجهاز.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Tab 2: Hijri Calendar
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [AppColors.emeraldLight, AppColors.emeraldDark],
                    ),
                    border: Border.all(
                      color: AppColors.goldBright.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        todayHijri.formatArabic(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        HijriDateService.formatGregorianArabic(now),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: widget.hijriOffset > -2
                                ? () => widget.onHijriOffsetChanged(
                                      widget.hijriOffset - 1,
                                    )
                                : null,
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: AppColors.goldBright,
                            ),
                          ),
                          Text(
                            'تعديل الرؤية: ${widget.hijriOffset >= 0 ? '+${widget.hijriOffset}' : '${widget.hijriOffset}'} يوم',
                            style: const TextStyle(
                              color: AppColors.goldBright,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          IconButton(
                            onPressed: widget.hijriOffset < 2
                                ? () => widget.onHijriOffsetChanged(
                                      widget.hijriOffset + 1,
                                    )
                                : null,
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: AppColors.goldBright,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'شهر ${todayHijri.monthName} ${todayHijri.year} هـ',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                          itemCount: daysInMonth,
                          itemBuilder: (_, index) {
                            final day = index + 1;
                            final isToday = day == todayHijri.day;
                            final event = HijriDateService.eventOn(
                              todayHijri.month,
                              day,
                            );
                            return Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isToday
                                    ? AppColors.emerald
                                    : event != null
                                        ? AppColors.gold.withValues(alpha: 0.22)
                                        : scheme.surfaceContainerHighest
                                            .withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(10),
                                border: event != null
                                    ? Border.all(color: AppColors.gold)
                                    : null,
                              ),
                              child: Text(
                                '$day',
                                style: TextStyle(
                                  fontWeight: isToday || event != null
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isToday
                                      ? Colors.white
                                      : scheme.onSurface,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'أهم المناسبات الإسلامية',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0;
                          i < HijriDateService.majorEvents.length;
                          i++) ...[
                        if (i > 0)
                          const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${HijriDateService.majorEvents[i].day}',
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          title: Text(
                            HijriDateService.majorEvents[i].title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Text(
                            HijriDateService.monthNames[
                                HijriDateService.majorEvents[i].month - 1],
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QiblaCompassPainter extends CustomPainter {
  _QiblaCompassPainter({
    required this.qiblaBearingDeg,
    required this.deviceHeadingDeg,
    required this.aligned,
    required this.primaryColor,
    required this.mutedColor,
  });

  final double qiblaBearingDeg;
  final double deviceHeadingDeg;
  final bool aligned;
  final Color primaryColor;
  final Color mutedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 18;

    // Tick marks rotated by -deviceHeading
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-deviceHeadingDeg * math.pi / 180.0);

    final tickPaint = Paint()
      ..color = mutedColor.withValues(alpha: 0.4)
      ..strokeWidth = 1.5;

    for (var deg = 0; deg < 360; deg += 15) {
      final rad = (deg - 90) * math.pi / 180.0;
      final isMajor = deg % 90 == 0;
      final inner = radius - (isMajor ? 14 : 7);
      canvas.drawLine(
        Offset(math.cos(rad) * inner, math.sin(rad) * inner),
        Offset(math.cos(rad) * radius, math.sin(rad) * radius),
        tickPaint..strokeWidth = isMajor ? 2.5 : 1.2,
      );
    }

    // Cardinal labels (N/E/S/W in Arabic initials)
    const labels = {'ش': 0, 'ق': 90, 'ج': 180, 'غ': 270};
    labels.forEach((label, deg) {
      final rad = (deg - 90) * math.pi / 180.0;
      final pos = Offset(
        math.cos(rad) * (radius - 30),
        math.sin(rad) * (radius - 30),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: deg == 0 ? AppColors.gold : mutedColor,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    });

    // Qibla needle pointing to bearing
    canvas.rotate(qiblaBearingDeg * math.pi / 180.0);
    final needlePath = Path()
      ..moveTo(0, -(radius - 42))
      ..lineTo(13, 18)
      ..lineTo(0, 6)
      ..lineTo(-13, 18)
      ..close();

    final needlePaint = Paint()
      ..color = aligned ? AppColors.emerald : AppColors.gold
      ..style = PaintingStyle.fill;
    canvas.drawPath(needlePath, needlePaint);

    // Kaaba icon dot at needle tip
    canvas.drawRect(
      Rect.fromCenter(center: Offset(0, -(radius - 40)), width: 12, height: 12),
      Paint()..color = const Color(0xFF1A1A1A),
    );
    canvas.drawLine(
      Offset(-6, -(radius - 43)),
      Offset(6, -(radius - 43)),
      Paint()
        ..color = AppColors.goldBright
        ..strokeWidth = 2,
    );

    canvas.restore();

    // Center cap
    canvas.drawCircle(center, 8, Paint()..color = primaryColor);
    canvas.drawCircle(center, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _QiblaCompassPainter old) =>
      old.deviceHeadingDeg != deviceHeadingDeg ||
      old.qiblaBearingDeg != qiblaBearingDeg ||
      old.aligned != aligned;
}
