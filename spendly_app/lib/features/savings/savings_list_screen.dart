import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';
import 'savings_detail_screen.dart';
import 'savings_form_screen.dart';

class SavingsListScreen extends StatefulWidget {
  const SavingsListScreen({super.key});

  @override
  State<SavingsListScreen> createState() => _SavingsListScreenState();
}

class _SavingsListScreenState extends State<SavingsListScreen> {
  bool _loading = true;
  num _totalCollected = 0;
  List _goals = [];

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('savings.php');
      if (!mounted) return;
      setState(() {
        _totalCollected = res['total_collected'] ?? 0;
        _goals = res['data'] ?? [];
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
      appBar: AppBar(title: const Text('Target Tabungan')),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      SpendlyHeroCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Tabungan Terkumpul',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: const Color(0xFFB8C7D9),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Formatters.rupiah(_totalCollected),
                              style: GoogleFonts.poppins(
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_goals.length} tujuan tabungan aktif',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                color: AppColors.accentMint,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_goals.isEmpty)
                        SpendlyCard(
                          child: Center(
                            child: Text(
                              'Belum ada target tabungan.\nBuat target seperti Laptop Baru atau Biaya Wisuda.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        )
                      else
                        ..._goals.map((g) {
                          final col =
                              num.tryParse('${g['collected_amount'] ?? 0}') ??
                              0;
                          final tar =
                              num.tryParse('${g['target_amount'] ?? 1}') ?? 1;
                          final pct = (col / tar * 100).clamp(0, 100).round();
                          final color = AppColors.fromHex(
                            g['color_hex'] ?? '#5B8DEF',
                          );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SpendlyCard(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SavingsDetailScreen(
                                      goalId: int.parse('${g['id']}'),
                                    ),
                                  ),
                                );
                                _loadGoals();
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: color.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          SpendlyIcons.byName(
                                            g['icon_name'] ?? 'piggy_bank',
                                          ),
                                          size: 20,
                                          color: color,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              g['title'] ?? '',
                                              style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              'Target: ${Formatters.shortDate(g['target_date'] ?? '')}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '$pct%',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: color,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(99),
                                    child: LinearProgressIndicator(
                                      value: (col / tar).clamp(0.0, 1.0),
                                      minHeight: 7,
                                      backgroundColor: AppColors.background,
                                      valueColor: AlwaysStoppedAnimation(color),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        Formatters.rupiah(col),
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryNavy,
                                        ),
                                      ),
                                      Text(
                                        'dari ${Formatters.rupiah(tar)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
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
                  MaterialPageRoute(builder: (_) => const SavingsFormScreen()),
                );
                if (ok == true) _loadGoals();
              },
              icon: const Icon(Icons.add_rounded, color: AppColors.accentMint),
              label: const Text('Tambah Target Tabungan'),
            ),
          ),
        ],
      ),
    );
  }
}
