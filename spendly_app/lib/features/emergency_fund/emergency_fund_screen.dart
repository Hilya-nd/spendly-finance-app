import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';

class EmergencyFundScreen extends StatefulWidget {
  const EmergencyFundScreen({super.key});

  @override
  State<EmergencyFundScreen> createState() => _EmergencyFundScreenState();
}

class _EmergencyFundScreenState extends State<EmergencyFundScreen> {
  bool _loading = true;
  Map<String, dynamic> _summary = {};
  List _logs = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('emergency.php');
      if (!mounted) return;
      setState(() {
        _summary = res['summary'] ?? {};
        _logs = res['logs'] ?? [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _openTargetDialog() async {
    final ctrl = TextEditingController(
      text: '${_summary['target_amount'] ?? 0}',
    );
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Target Dana Darurat'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixText: 'Rp ',
            hintText: 'Target',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final target = int.tryParse(ctrl.text.trim()) ?? 0;
              Navigator.pop(ctx);
              await ApiService.post('emergency.php', {
                'action': 'set_target',
                'target_amount': target,
              });
              _loadData();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _openMutationDialog(String action) async {
    final amtCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          action == 'deposit' ? 'Tambah Dana Darurat' : 'Tarik Dana Darurat',
        ),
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
              controller: reasonCtrl,
              decoration: InputDecoration(
                hintText: action == 'withdraw'
                    ? 'Alasan penarikan darurat (Wajib)'
                    : 'Keterangan setoran',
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
            onPressed: () async {
              final amt = int.tryParse(amtCtrl.text.trim()) ?? 0;
              final reason = reasonCtrl.text.trim();
              if (amt <= 0 || reason.isEmpty) {
                showSpendlySnack(
                  context,
                  'Nominal dan alasan wajib diisi',
                  isError: true,
                );
                return;
              }
              Navigator.pop(ctx);
              try {
                await ApiService.post('emergency.php', {
                  'action': action,
                  'amount': amt,
                  'reason': reason,
                });
                _loadData();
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
            child: const Text('Konfirmasi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _summary['current_balance'] ?? 0;
    final target = _summary['target_amount'] ?? 0;
    final pct = num.tryParse('${_summary['progress_percent'] ?? 0}') ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Dana Darurat'),
        actions: [
          IconButton(
            onPressed: _openTargetDialog,
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'Atur Target',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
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
                            'Dana Darurat Terkumpul',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFFB8C7D9),
                            ),
                          ),
                          Text(
                            '$pct%',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentMint,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.rupiah(current),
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
                          value: (pct / 100).clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.accentMint,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Target Ideal: ${Formatters.rupiah(target)}',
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
                        onPressed: () => _openMutationDialog('deposit'),
                        icon: const Icon(
                          Icons.add_rounded,
                          color: AppColors.accentMint,
                        ),
                        label: const Text('Tambah Dana'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openMutationDialog('withdraw'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: AppColors.danger),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.remove_circle_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('Tarik Darurat'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  'Riwayat Mutasi Dana Darurat',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                if (_logs.isEmpty)
                  SpendlyCard(
                    child: Center(
                      child: Text(
                        'Pastikan kantong dengan kode "darurat" sudah dibuat di menu Alokasi.',
                        textAlign: TextAlign.center,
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
                                    l['reason'] ?? '',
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
