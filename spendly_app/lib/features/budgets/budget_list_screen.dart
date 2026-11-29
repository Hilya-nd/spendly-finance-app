import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';
import 'budget_form_screen.dart';

class BudgetListScreen extends StatefulWidget {
  const BudgetListScreen({super.key});

  @override
  State<BudgetListScreen> createState() => _BudgetListScreenState();
}

class _BudgetListScreenState extends State<BudgetListScreen> {
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;
  bool _loading = true;
  Map<String, dynamic> _summary = {};
  List _budgets = [];

  final List<String> _monthNames = const [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    _loadBudgets();
  }

  Future<void> _loadBudgets() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('budgets.php', {
        'month': '$_month',
        'year': '$_year',
      });
      if (!mounted) return;
      setState(() {
        _summary = res['summary'] ?? {};
        _budgets = res['data'] ?? [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _month += delta;
      if (_month > 12) {
        _month = 1;
        _year++;
      } else if (_month < 1) {
        _month = 12;
        _year--;
      }
    });
    _loadBudgets();
  }

  Color _statusColor(String level) {
    switch (level) {
      case 'danger':
        return AppColors.danger;
      case 'warning':
        return AppColors.warning;
      default:
        return AppColors.accentMint;
    }
  }

  String _statusLabel(String level) {
    switch (level) {
      case 'danger':
        return 'Melebihi Batas';
      case 'warning':
        return 'Hampir Penuh';
      default:
        return 'Aman';
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalLimit = _summary['total_limit'] ?? 0;
    final totalSpent = _summary['total_spent'] ?? 0;
    final totalRemaining = _summary['total_remaining'] ?? 0;
    final overallPct = num.tryParse('${_summary['overall_percent'] ?? 0}') ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Anggaran Bulanan')),
      body: Column(
        children: [
          // Pemilih Periode Bulan
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SpendlyCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => _changeMonth(-1),
                  ),
                  Text(
                    '${_monthNames[_month - 1]}$_year',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => _changeMonth(1),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    children: [
                      // Hero Card Total Anggaran
                      SpendlyHeroCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Anggaran Bulan Ini',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: const Color(0xFFB8C7D9),
                                  ),
                                ),
                                Text(
                                  '$overallPct% Terpakai',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.accentMint,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Formatters.rupiah(totalLimit),
                              style: GoogleFonts.poppins(
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: (overallPct / 100).clamp(0.0, 1.0),
                                minHeight: 8,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.14,
                                ),
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.accentMint,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Terpakai: ${Formatters.rupiah(totalSpent)}',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    color: const Color(0xFFD5E1EE),
                                  ),
                                ),
                                Text(
                                  'Sisa: ${Formatters.rupiah(totalRemaining)}',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.accentMint,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (_budgets.isEmpty)
                        SpendlyCard(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            child: Text(
                              'Belum ada anggaran untuk bulan ini.\nKetuk tombol di bawah untuk mengatur batas anggaran.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        )
                      else
                        ..._budgets.map((b) {
                          final level = b['status_level'] ?? 'safe';
                          final sColor = _statusColor(level);
                          final pct =
                              num.tryParse('${b['usage_percent'] ?? 0}') ?? 0;
                          final catColor = AppColors.fromHex(
                            b['color_hex'] ?? '#5B8DEF',
                          );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SpendlyCard(
                              onTap: () async {
                                final ok = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BudgetFormScreen(
                                      month: _month,
                                      year: _year,
                                      initialCategoryId: int.parse(
                                        '${b['category_id']}',
                                      ),
                                      initialLimit: int.parse(
                                        '${b['limit_amount']}',
                                      ),
                                    ),
                                  ),
                                );
                                if (ok == true) _loadBudgets();
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: catColor.withValues(
                                            alpha: 0.14,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Icon(
                                          SpendlyIcons.byName(
                                            b['icon_name'] ?? 'wallet',
                                          ),
                                          size: 18,
                                          color: catColor,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              b['category_name'] ?? '',
                                              style: GoogleFonts.inter(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              '${Formatters.rupiah(b['spent_amount'])} /${Formatters.rupiah(b['limit_amount'])}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: sColor.withValues(alpha: 0.16),
                                          borderRadius: BorderRadius.circular(
                                            99,
                                          ),
                                        ),
                                        child: Text(
                                          '${_statusLabel(level)} ($pct%)',
                                          style: GoogleFonts.inter(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: sColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(99),
                                    child: LinearProgressIndicator(
                                      value: (pct / 100).clamp(0.0, 1.0),
                                      minHeight: 7,
                                      backgroundColor: AppColors.background,
                                      valueColor: AlwaysStoppedAnimation(
                                        sColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: ElevatedButton.icon(
              onPressed: () async {
                final ok = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        BudgetFormScreen(month: _month, year: _year),
                  ),
                );
                if (ok == true) _loadBudgets();
              },
              icon: const Icon(Icons.add_rounded, color: AppColors.accentMint),
              label: const Text('Atur Anggaran Kategori'),
            ),
          ),
        ],
      ),
    );
  }
}
