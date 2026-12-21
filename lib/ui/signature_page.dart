import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/l10n.dart';
import '../core/year_summary.dart';
import '../core/theme.dart';
import '../data/store.dart';
import '../ui/record_editor.dart';
import '../ui/widgets.dart';

/// The label the app already uses for a kind, taken from the spec's own choice
/// field, so the summary never invents a second name for the same thing.
String _kindLabel(AppController c, String id) {
  for (final f in c.spec.fields) {
    if (f.id != 'kind') continue;
    for (final o in f.options) {
      if (o.id == id) return o.label(c.arabic);
    }
  }
  return id;
}

/// The health line: weight over time as a curve, with what is due next under
/// it. A trend is the earliest thing a pet gives you.
class SignaturePage extends StatelessWidget {
  const SignaturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    final weights = c.records.where((r) => '${r['kind'] ?? ''}' == 'weight').toList()
      ..sort((a, b) {
        final da = parseDate(a[c.spec.record.dateField]) ?? DateTime(1970);
        final db = parseDate(b[c.spec.record.dateField]) ?? DateTime(1970);
        return da.compareTo(db);
      });
    final weightFields = c.spec.fields.where((f) => f.id == 'weight').toList();
    final weightUnit =
        weightFields.isEmpty ? '' : weightFields.first.unit(arabic);
    final values = weights
        .map((r) => r['weight'])
        .whereType<num>()
        .map((v) => v.toDouble())
        .toList();
    final due = <Map<String, dynamic>>[];
    for (final r in c.records) {
      final next = parseDate(r['nextdue']);
      if (next != null) due.add(r);
    }
    due.sort((a, b) {
      final da = parseDate(a['nextdue'])!;
      final db = parseDate(b['nextdue'])!;
      return da.compareTo(db);
    });

    final year = yearSummary(
      c.records,
      year: clock.now().year,
      dateField: c.spec.record.dateField,
    );

    final latest = values.isEmpty ? 0.0 : values.last;
    final first = values.isEmpty ? 0.0 : values.first;
    final change =
        (first == 0 || values.length < 2) ? 0.0 : ((latest - first) / first) * 100;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RecordEditorPage()),
        ),
        icon: const Icon(Icons.add),
        label: Text(s.t('addRecord')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 160),
        children: [
          PageHeader(kicker: c.spec.name(arabic), title: s.t('healthLine')),
          const SizedBox(height: 6),
          Text(s.t('healthLineBody'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: values.isEmpty
                            ? '—'
                            : '${latest.toStringAsFixed(1)}'
                                '${weightUnit.isEmpty ? '' : ' $weightUnit'}',
                        label: s.t('latestWeight'),
                        size: 26,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: values.length < 2
                            ? '—'
                            // Sign and digits are one left-to-right run:
                            // without the isolate an Arabic paragraph puts the
                            // plus at the right end and "10.3%+" is what the
                            // reader sees. FSI…PDI keeps it as written.
                            : bidiIsolated(
                                '${change >= 0 ? '+' : ''}'
                                '${change.toStringAsFixed(1)}%',
                              ),
                        label: s.t('sinceFirst'),
                        color: change.abs() > 10 ? p.accent : p.primary,
                        size: 26,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (values.length < 2)
                  Text(s.t('needTwoWeights'), style: theme.textTheme.bodyMedium)
                else
                  SizedBox(
                    height: 90,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _WeightCurve(
                        values: values,
                        line: p.primary,
                        fill: p.primarySoft,
                        grid: p.line,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(s.t('dueNext'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (due.isEmpty)
            SectionCard(
              child: EmptyState(
                title: s.t('homeEmptyTitle'),
                body: s.t('dueNextBody'),
                icon: Icons.event_available,
              ),
            )
          else
            SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Column(
                children: [
                  for (final r in due.take(6))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.vaccines_outlined, color: p.primary),
                      title: Text('${r[c.spec.record.titleField] ?? ''}'),
                      subtitle: Text(
                        '${formatDate(parseDate(r['nextdue'])!, arabic)} · '
                        '${dueStateLabel(s, parseDate(r['nextdue'])!, clock.now())}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RecordEditorPage(record: r),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          Text(s.t('theYear'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: formatAmount(year.total, c.currency),
                        label: s.t('spentThisYear'),
                        size: 26,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: '${year.counted}',
                        label: s.t('recordsCounted'),
                        size: 26,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (year.parts.isEmpty)
                  Text(s.t('noCostThisYear'), style: theme.textTheme.bodyMedium)
                else ...[
                  for (final part in year.parts)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _kindLabel(c, part.key),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          Text(formatAmount(part.value, c.currency),
                              style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  const SizedBox(height: 4),
                  // The sum, in words, from the rows directly above it.
                  Text(
                    year.parts.length > 5
                        ? s.t('yearReconcileMany', {
                            'count': '${year.parts.length}',
                            'total': formatAmount(year.total, c.currency),
                          })
                        : s.t('yearReconcile', {
                            'parts': year.parts
                                .map((e) => formatAmount(e.value, c.currency))
                                .join(' + '),
                            'total': formatAmount(year.total, c.currency),
                          }),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (year.withoutCost > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    s.tn('yearNoCost', year.withoutCost),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightCurve extends CustomPainter {
  _WeightCurve({
    required this.values,
    required this.line,
    required this.fill,
    required this.grid,
  });
  final List<double> values;
  final Color line;
  final Color fill;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final minV = values.reduce((a, b) => a < b ? a : b);
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final span = (maxV - minV) == 0 ? 1.0 : (maxV - minV);
    final dx = size.width / (values.length - 1);
    final points = <Offset>[
      for (var i = 0; i < values.length; i++)
        Offset(i * dx, size.height - ((values[i] - minV) / span) * size.height),
    ];

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final area = Path()..moveTo(points.first.dx, size.height);
    for (final point in points) {
      area.lineTo(point.dx, point.dy);
    }
    area.lineTo(points.last.dx, size.height);
    area.close();
    canvas.drawPath(area, Paint()..color = fill);

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    for (final point in points) {
      canvas.drawCircle(point, 3, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightCurve old) =>
      old.values != values || old.line != line;
}
