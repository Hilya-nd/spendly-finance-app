import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';

class SavingsDetailScreen extends StatefulWidget {
  final int goalId;
  const SavingsDetailScreen({super.key, required this.goalId});

  @override
  State<SavingsDetailScreen> createState() => _SavingsDetailScreenState();
}

class _SavingsDetailScreenState extends State<SavingsDetailScreen> {
  bool _loading = true;
  Map<String, dynamic> _goal = {};
  List _logs = [];

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('savings.php', {
        'id': '${widget.goalId}',
      });
      if (!mounted) return;
      setState(() {
        _goal = res['goal'] ?? {};
        _logs = res['logs'] ?? [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _openActionDialog(String action) async {
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(action == 'deposit' ? 'Setor Tabungan' : 'Tarik Tabungan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amtCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                hintText: 'Nominal',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(hintText: 'Catatan (opsional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amt = int.tryParse(amtCtrl.text.trim()) ?? 0;
              if (amt <= 0) return;
              Navigator.pop(ctx);
              try {
                await ApiService.post('savings.php', {
                  'action': action,
                  'goal_id': widget.goalId,
                  'amount': amt,
                  'note': noteCtrl.text.trim(),
                });
                _loadDetail();
              } catch (e) {
                if (mounted) {
                  showSpendlySnack(
                    context,
                    e.toString().replaceFirst('Exception: ', ''),
                    isError: true,
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final col = num.tryParse('${_goal['collected_amount'] ?? 0}') ?? 0;
    final tar = num.tryParse('${_goal['target_amount'] ?? 1}') ?? 1;
    final pct = (col / tar * 100).clamp(0, 100).round();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(_goal['title'] ?? 'Detail Tabungan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SpendlyHeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Terkumpul ($pct%)',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFFB8C7D9),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.rupiah(col),
                        style: GoogleFonts.poppins(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: (col / tar).clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.accentMint,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Target: ${Formatters.rupiah(tar)} • Tenggat ${Formatters.shortDate(_goal['target_date'] ?? '')}',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          color: const Color(0xFFD5E1EE),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _openActionDialog('deposit'),
                        icon: const Icon(
                          Icons.add_rounded,
                          color: AppColors.accentMint,
                        ),
                        label: const Text('Setor Tabungan'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _openActionDialog('withdraw'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Tarik'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Riwayat Setoran',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                if (_logs.isEmpty)
                  SpendlyCard(
                    child: Center(
                      child: Text(
                        'Belum ada riwayat setoran.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  )
                else
                  ..._logs.map((l) {
                    final isDep = l['type'] == 'deposit';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SpendlyCard(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l['note'] ?? '',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    l['created_at'] ?? '',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              Formatters.signedRupiah(l['amount'] ?? 0, isDep),
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isDep
                                    ? AppColors.accentMint
                                    : AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
