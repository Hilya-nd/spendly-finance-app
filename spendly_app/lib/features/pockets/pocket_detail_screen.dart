import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';

class PocketDetailScreen extends StatefulWidget {
  final int pocketId;
  const PocketDetailScreen({super.key, required this.pocketId});

  @override
  State<PocketDetailScreen> createState() => _PocketDetailScreenState();
}

class _PocketDetailScreenState extends State<PocketDetailScreen> {
  bool _loading = true;
  Map<String, dynamic> _pocket = {};
  Map<String, dynamic> _summary = {};
  List _mutations = [];

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('pockets.php', {
        'id': '${widget.pocketId}',
      });
      if (!mounted) return;
      final data = res['data'] ?? {};
      setState(() {
        _pocket = data['pocket'] ?? {};
        _summary = data['summary'] ?? {};
        _mutations = data['mutations'] ?? [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _openTopupDialog() async {
    final amtCtrl = TextEditingController();
    final descCtrl = TextEditingController(text: 'Penambahan saldo kantong');
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Dana ke Kantong'),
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
              controller: descCtrl,
              decoration: const InputDecoration(hintText: 'Keterangan'),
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
                await ApiService.post('pockets.php', {
                  'action': 'topup',
                  'pocket_id': widget.pocketId,
                  'amount': amt,
                  'description': descCtrl.text.trim(),
                });
                _loadDetail();
              } catch (e) {
                if (mounted) {
                  showSpendlySnack(context, e.toString(), isError: true);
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(_pocket['name'] ?? 'Detail Kantong')),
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
                        'Saldo Kantong Saat Ini',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFFB8C7D9),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.rupiah(_pocket['balance'] ?? 0),
                        style: GoogleFonts.poppins(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Masuk: ${Formatters.rupiah(_summary['total_inflow'] ?? 0)}',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                color: AppColors.accentMint,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Keluar: ${Formatters.rupiah(_summary['total_outflow'] ?? 0)}',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                color: const Color(0xFFFF9E9E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _openTopupDialog,
                  icon: const Icon(
                    Icons.add_rounded,
                    color: AppColors.accentMint,
                  ),
                  label: const Text('Tambah Dana ke Kantong'),
                ),
                const SizedBox(height: 16),
                Text(
                  'Riwayat Mutasi Kantong',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                if (_mutations.isEmpty)
                  SpendlyCard(
                    child: Center(
                      child: Text(
                        'Belum ada mutasi pada kantong ini.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  )
                else
                  ..._mutations.map((m) {
                    final isIn =
                        m['mutation_type'] == 'inflow' ||
                        m['mutation_type'] == 'transfer_in';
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
                                    m['description'] ?? '',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    m['created_at'] ?? '',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              Formatters.signedRupiah(m['amount'] ?? 0, isIn),
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isIn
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
