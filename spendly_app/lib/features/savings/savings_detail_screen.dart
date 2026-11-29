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
      final data = res['data'] ?? {};
      setState(() {
        _goal = data['goal'] ?? {};
        _logs = data['logs'] ?? [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  Future<void> _openActionDialog({required bool isDeposit}) async {
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isDeposit ? 'Setor Tabungan' : 'Tarik Tabungan'),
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
              decoration: InputDecoration(
                hintText: isDeposit
                    ? 'Catatan setoran (opsional)'
                    : 'Alasan penarikan (opsional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDeposit
                  ? AppColors.primaryNavy
                  : AppColors.danger,
            ),
            onPressed: () async {
              final cleanDigits = amtCtrl.text.replaceAll(
                RegExp(r'[^0-9]'),
                '',
              );
              final amount = int.tryParse(cleanDigits) ?? 0;
              if (amount <= 0) return;

              Navigator.pop(ctx);
              try {
                await ApiService.post('savings.php', {
                  'action': isDeposit ? 'deposit' : 'withdraw',
                  'savings_goal_id': widget.goalId,
                  'amount': amount,
                  'note': noteCtrl.text.trim(),
                });
                if (!mounted) return;
                showSpendlySnack(
                  context,
                  isDeposit
                      ? 'Setoran tabungan berhasil ditambahkan'
                      : 'Penarikan tabungan berhasil dicatat',
                );
                _loadDetail();
              } catch (e) {
                if (!mounted) return;
                showSpendlySnack(
                  context,
                  e.toString().replaceFirst('Exception: ', ''),
                  isError: true,
                );
              }
            },
            child: Text(isDeposit ? 'Setor' : 'Tarik'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = num.tryParse('${_goal['current_amount'] ?? 0}') ?? 0;
    final target = num.tryParse('${_goal['target_amount'] ?? 0}') ?? 0;
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    final pct = target > 0 ? ((current / target) * 100).round() : 0;
    final isCompleted = _goal['status'] == 'completed';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(_goal['title'] ?? 'Detail Tabungan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDetail,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SpendlyHeroCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Terkumpul Saat Ini',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: const Color(0xFFB8C7D9),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                isCompleted ? 'Tercapai • $pct%' : '$pct%',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.accentMint,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          Formatters.rupiah(current),
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Dari target ${Formatters.rupiah(target)}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFFB8C7D9),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: progress.toDouble(),
                            minHeight: 8,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.16,
                            ),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.accentMint,
                            ),
                          ),
                        ),
                        if ((_goal['deadline'] ?? '')
                            .toString()
                            .isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Target tanggal: ${Formatters.shortDate(_goal['deadline'])}',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              color: const Color(0xFF9FB3C8),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tombol Setor & Tarik Tabungan
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openActionDialog(isDeposit: true),
                          icon: const Icon(
                            Icons.add_rounded,
                            color: AppColors.accentMint,
                          ),
                          label: const Text('Setor'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: current > 0
                              ? () => _openActionDialog(isDeposit: false)
                              : null,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            foregroundColor: AppColors.danger,
                            side: BorderSide(
                              color: current > 0
                                  ? AppColors.danger
                                  : AppColors.border,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.remove_rounded),
                          label: const Text('Tarik'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  Text(
                    'Riwayat Mutasi Tabungan',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  if (_logs.isEmpty)
                    SpendlyCard(
                      child: Center(
                        child: Text(
                          'Belum ada riwayat setoran atau penarikan.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    )
                  else
                    ..._logs.map((log) {
                      final isDeposit = log['type'] == 'deposit';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SpendlyCard(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isDeposit
                                      ? AppColors.mintTint
                                      : AppColors.dangerTint,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isDeposit
                                      ? Icons.arrow_downward_rounded
                                      : Icons.arrow_upward_rounded,
                                  size: 18,
                                  color: isDeposit
                                      ? AppColors.accentMint
                                      : AppColors.danger,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      log['note'] ??
                                          (isDeposit
                                              ? 'Setoran tabungan'
                                              : 'Penarikan tabungan'),
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      log['created_at'] ?? '',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                Formatters.signedRupiah(
                                  log['amount'] ?? 0,
                                  isDeposit,
                                ),
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isDeposit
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
            ),
    );
  }
}
