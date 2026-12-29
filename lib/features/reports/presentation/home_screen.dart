import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database.dart';
import '../data/report_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ReportRepository(ref.watch(isarProvider));

    return Scaffold(
      appBar: AppBar(title: const Text('Inicio')),
      body: FutureBuilder<_HomeData>(
        future: _load(repository),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                'Resumen de hoy',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${data.report.salesCount} ventas registradas hoy',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 520 ? 4 : 2;
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: columns == 2 ? 1.5 : 1.1,
                    children: [
                      _MetricCard(
                        title: 'Vendido',
                        value: _format(data.report.salesMinor),
                        icon: Icons.shopping_bag_outlined,
                        color: Colors.teal,
                      ),
                      _MetricCard(
                        title: 'Cobrado hoy',
                        value: _format(data.report.paidMinor),
                        icon: Icons.payments_outlined,
                        color: Colors.green,
                      ),
                      _MetricCard(
                        title: 'Fiado hoy',
                        value: _format(data.report.fiadoMinor),
                        icon: Icons.schedule_outlined,
                        color: Colors.orange,
                      ),
                      _MetricCard(
                        title: 'Gastos hoy',
                        value: _format(data.report.expensesMinor),
                        icon: Icons.receipt_long_outlined,
                        color: Colors.deepOrange,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              _SalesExpenseChart(days: data.trend),
              const SizedBox(height: 12),
              _PaymentMixCard(
                paidMinor: data.report.paidMinor,
                creditMinor: data.report.fiadoMinor,
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: const Text('Deuda de todos los clientes'),
                  subtitle: Text(
                    '${data.debtors.length} clientes deben dinero',
                  ),
                  trailing: Text(
                    _format(data.totalDebtMinor),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.trending_up),
                  title: const Text('Resultado aproximado de hoy'),
                  subtitle: const Text('Cobrado menos costo y gastos'),
                  trailing: Text(
                    _format(data.report.netProfitMinor),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              if (data.debtors.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Deudas más altas',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...data.debtors
                    .take(5)
                    .map(
                      (debt) => Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person_outline),
                          ),
                          title: Text(debt.customer.name),
                          subtitle: Text(
                            debt.lastMovement == null
                                ? 'Sin movimientos'
                                : 'Último movimiento: ${_formatDate(debt.lastMovement!)}',
                          ),
                          trailing: Text(_format(debt.balanceMinor)),
                        ),
                      ),
                    ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<_HomeData> _load(ReportRepository repository) async {
    final results = await Future.wait([
      repository.today(),
      repository.debts(),
      repository.lastSevenDays(),
    ]);
    final report = results[0] as DailyReport;
    final debtors = results[1] as List<CustomerDebt>;
    final trend = results[2] as List<DailyTrend>;
    final totalDebtMinor = debtors.fold<int>(
      0,
      (sum, debt) => sum + debt.balanceMinor,
    );
    return _HomeData(
      report: report,
      debtors: debtors,
      totalDebtMinor: totalDebtMinor,
      trend: trend,
    );
  }

  String _format(int minor) =>
      '${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')} CUP';

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}

class _HomeData {
  const _HomeData({
    required this.report,
    required this.debtors,
    required this.totalDebtMinor,
    required this.trend,
  });

  final DailyReport report;
  final List<CustomerDebt> debtors;
  final int totalDebtMinor;
  final List<DailyTrend> trend;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: Theme.of(context).textTheme.titleMedium,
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

class _SalesExpenseChart extends StatelessWidget {
  const _SalesExpenseChart({required this.days});

  final List<DailyTrend> days;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ventas y gastos · últimos 7 días',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const _ChartLegend(),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              width: double.infinity,
              child: CustomPaint(
                painter: _BarChartPainter(
                  days: days,
                  salesColor: Theme.of(context).colorScheme.primary,
                  expensesColor: Colors.deepOrange.shade300,
                  textColor: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend();

  @override
  Widget build(BuildContext context) {
    final salesColor = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        _LegendItem(color: salesColor, label: 'Ventas'),
        const SizedBox(width: 16),
        _LegendItem(color: Colors.deepOrange.shade300, label: 'Gastos'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.days,
    required this.salesColor,
    required this.expensesColor,
    required this.textColor,
  });

  final List<DailyTrend> days;
  final Color salesColor;
  final Color expensesColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty || size.width <= 0 || size.height <= 0) return;

    const labelHeight = 24.0;
    const topPadding = 6.0;
    const horizontalPadding = 6.0;
    final chartHeight = size.height - labelHeight - topPadding;
    final maxValue = days.fold<int>(
      0,
      (maximum, day) =>
          math.max(maximum, math.max(day.salesMinor, day.expensesMinor)),
    );
    final scaleMax = maxValue == 0 ? 1 : maxValue;
    final groupWidth = (size.width - horizontalPadding * 2) / days.length;
    final barWidth = math.min(12.0, groupWidth * 0.28);
    final salesPaint = Paint()..color = salesColor;
    final expensePaint = Paint()..color = expensesColor;
    final baselinePaint = Paint()
      ..color = textColor.withValues(alpha: 0.18)
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(horizontalPadding, chartHeight + topPadding),
      Offset(size.width - horizontalPadding, chartHeight + topPadding),
      baselinePaint,
    );

    for (var index = 0; index < days.length; index++) {
      final day = days[index];
      final centerX = horizontalPadding + groupWidth * (index + 0.5);
      final salesHeight = chartHeight * day.salesMinor / scaleMax;
      final expensesHeight = chartHeight * day.expensesMinor / scaleMax;
      final salesRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth - 1,
          topPadding + chartHeight - salesHeight,
          barWidth,
          math.max(salesHeight, day.salesMinor == 0 ? 0 : 2),
        ),
        const Radius.circular(4),
      );
      final expenseRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX + 1,
          topPadding + chartHeight - expensesHeight,
          barWidth,
          math.max(expensesHeight, day.expensesMinor == 0 ? 0 : 2),
        ),
        const Radius.circular(4),
      );
      if (day.salesMinor > 0) canvas.drawRRect(salesRect, salesPaint);
      if (day.expensesMinor > 0) canvas.drawRRect(expenseRect, expensePaint);

      final label = _weekday(day.date.weekday);
      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(color: textColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(centerX - textPainter.width / 2, chartHeight + topPadding + 7),
      );
    }
  }

  String _weekday(int weekday) => switch (weekday) {
    DateTime.monday => 'Lun',
    DateTime.tuesday => 'Mar',
    DateTime.wednesday => 'Mié',
    DateTime.thursday => 'Jue',
    DateTime.friday => 'Vie',
    DateTime.saturday => 'Sáb',
    _ => 'Dom',
  };

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.days != days ||
        oldDelegate.salesColor != salesColor ||
        oldDelegate.expensesColor != expensesColor ||
        oldDelegate.textColor != textColor;
  }
}

class _PaymentMixCard extends StatelessWidget {
  const _PaymentMixCard({required this.paidMinor, required this.creditMinor});

  final int paidMinor;
  final int creditMinor;

  @override
  Widget build(BuildContext context) {
    final total = paidMinor + creditMinor;
    final paidFraction = total == 0 ? 0.0 : paidMinor / total;
    final paidColor = Theme.of(context).colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Cómo se pagaron las ventas de hoy?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(
                  width: 86,
                  height: 86,
                  child: CustomPaint(
                    painter: _DonutPainter(
                      paidFraction: paidFraction,
                      paidColor: paidColor,
                      creditColor: Colors.orange.shade300,
                      trackColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                    ),
                    child: Center(
                      child: Text(
                        total == 0 ? '—' : '${(paidFraction * 100).round()}%',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PaymentSummaryLine(
                        color: paidColor,
                        label: 'Cobrado',
                        amountMinor: paidMinor,
                      ),
                      const SizedBox(height: 10),
                      _PaymentSummaryLine(
                        color: Colors.orange.shade300,
                        label: 'Fiado',
                        amountMinor: creditMinor,
                      ),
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

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.paidFraction,
    required this.paidColor,
    required this.creditColor,
    required this.trackColor,
  });

  final double paidFraction;
  final Color paidColor;
  final Color creditColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = math.min(size.width, size.height) * 0.16;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      -math.pi / 2,
      math.pi * 2,
      false,
      paint..color = trackColor,
    );
    if (paidFraction > 0) {
      canvas.drawArc(
        rect.deflate(strokeWidth / 2),
        -math.pi / 2,
        math.pi * 2 * paidFraction,
        false,
        paint..color = paidColor,
      );
    }
    if (paidFraction < 1) {
      canvas.drawArc(
        rect.deflate(strokeWidth / 2),
        -math.pi / 2 + math.pi * 2 * paidFraction,
        math.pi * 2 * (1 - paidFraction),
        false,
        paint..color = creditColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.paidFraction != paidFraction ||
      oldDelegate.paidColor != paidColor ||
      oldDelegate.creditColor != creditColor ||
      oldDelegate.trackColor != trackColor;
}

class _PaymentSummaryLine extends StatelessWidget {
  const _PaymentSummaryLine({
    required this.color,
    required this.label,
    required this.amountMinor,
  });

  final Color color;
  final String label;
  final int amountMinor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _LegendItem(color: color, label: label),
        const Spacer(),
        Text(
          '${amountMinor ~/ 100}.${(amountMinor % 100).toString().padLeft(2, '0')} CUP',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ],
    );
  }
}
