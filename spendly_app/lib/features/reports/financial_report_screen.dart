import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';

class FinancialReportScreen extends StatefulWidget {
  const FinancialReportScreen({super.key});

  @override
  State<FinancialReportScreen> createState() => _FinancialReportScreenState();
}

class _FinancialReportScreenState extends State<FinancialReportScreen> {
  bool _loading = true;
  List _categoryBreakdown = [];
  List _monthlyTrend = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _loading = true);
    try {
      final now = DateTime.now();
      final ym = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      final res = await ApiService.get('reports.php', {'period': ym});
      if (!mounted) return;
      setState(() {
        _categoryBreakdown = res['category_breakdown'] ?? [];
        _monthlyTrend = res['monthly_trend'] ?? [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadReports,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    Text(
                      'Laporan Keuangan',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      'Analisis arus kas & pengeluaran kategori',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),

                    // Grafik Pemasukan vs Pengeluaran
                    SpendlyCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pemasukan vs Pengeluaran Bulanan',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 14),
                          if (_monthlyTrend.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Center(
                                child: Text(
                                  'Belum ada data transaksi untuk grafik.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            )
                          else
                            SizedBox(
                              height: 180,
                              child: BarChart(
                                BarChartData(
                                  borderData: FlBorderData(show: false),
                                  gridData: const FlGridData(show: false),
                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    leftTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (val, _) {
                                          final idx = val.toInt();
                                          if (idx < 0 ||
                                              idx >= _monthlyTrend.length) {
                                            return const SizedBox.shrink();
                                          }
                                          return Text(
                                            _monthlyTrend[idx]['period_ym']
                                                .toString()
                                                .substring(5),
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  barGroups: List.generate(
                                    _monthlyTrend.length,
                                    (i) {
                                      final item = _monthlyTrend[i];
                                      final inc =
                                          double.tryParse(
                                            '${item['total_income']}',
                                          ) ??
                                          0;
                                      final exp =
                                          double.tryParse(
                                            '${item['total_expense']}',
                                          ) ??
                                          0;
                                      return BarChartGroupData(
                                        x: i,
                                        barRods: [
                                          BarChartRodData(
                                            toY: inc,
                                            color: AppColors.accentMint,
                                            width: 12,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          BarChartRodData(
                                            toY: exp,
                                            color: AppColors.danger,
                                            width: 12,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Diagram Pengeluaran per Kategori
                    SpendlyCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pengeluaran per Kategori Bulan Ini',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 12),
                          if (_categoryBreakdown.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'Belum ada pengeluaran pada bulan ini.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            )
                          else ...[
                            SizedBox(
                              height: 170,
                              child: PieChart(
                                PieChartData(
                                  centerSpaceRadius: 42,
                                  sectionsSpace: 2,
                                  sections: _categoryBreakdown.map((c) {
                                    final val =
                                        double.tryParse(
                                          '${c['total_expense']}',
                                        ) ??
                                        0;
                                    final color = AppColors.fromHex(
                                      c['color_hex'] ?? '#5B8DEF',
                                    );
                                    return PieChartSectionData(
                                      value: val,
                                      color: color,
                                      radius: 26,
                                      showTitle: false,
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ..._categoryBreakdown.map((c) {
                              final color = AppColors.fromHex(
                                c['color_hex'] ?? '#5B8DEF',
                              );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        c['category_name'] ?? '',
                                        style: GoogleFonts.inter(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${c['share_percent']}%  •  ',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    Text(
                                      Formatters.rupiah(c['total_expense']),
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
