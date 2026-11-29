import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../shared/widgets/spendly_widgets.dart';

class AllocationSettingsScreen extends StatefulWidget {
  const AllocationSettingsScreen({super.key});

  @override
  State<AllocationSettingsScreen> createState() =>
      _AllocationSettingsScreenState();
}

class _AllocationSettingsScreenState extends State<AllocationSettingsScreen> {
  String _mode = 'percentage';
  List<Map<String, dynamic>> _pockets = [];
  final Map<int, TextEditingController> _controllers = {};
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final res = await ApiService.get('pockets.php');
      if (!mounted) return;
      final list = List<Map<String, dynamic>>.from(res['data'] ?? []);
      _mode = res['allocation_mode'] ?? 'percentage';
      for (final p in list) {
        final id = int.parse('${p['id']}');
        _controllers[id] = TextEditingController(
          text: _mode == 'percentage'
              ? '${num.tryParse('${p['allocation_percent']}')?.toInt() ?? 0}'
              : '${p['allocation_nominal'] ?? 0}',
        );
      }
      setState(() {
        _pockets = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  int get _totalPercent {
    int sum = 0;
    for (final p in _pockets) {
      final id = int.parse('${p['id']}');
      sum += int.tryParse(_controllers[id]?.text.trim() ?? '0') ?? 0;
    }
    return sum;
  }

  Future<void> _saveSettings() async {
    if (_mode == 'percentage' && _pockets.isNotEmpty && _totalPercent != 100) {
      showSpendlySnack(
        context,
        'Total persentase harus pas 100% (saat ini $_totalPercent%)',
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final payloadPockets = _pockets.map((p) {
        final id = int.parse('${p['id']}');
        final val = int.tryParse(_controllers[id]?.text.trim() ?? '0') ?? 0;
        return {
          'id': id,
          'allocation_percent': _mode == 'percentage' ? val : 0,
          'allocation_nominal': _mode == 'nominal' ? val : 0,
        };
      }).toList();

      await ApiService.post('pockets.php', {
        'action': 'save_allocation',
        'allocation_mode': _mode,
        'pockets': payloadPockets,
      });

      if (!mounted) return;
      showSpendlySnack(context, 'Pengaturan alokasi berhasil disimpan');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSpendlySnack(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final validTotal = _mode != 'percentage' || _totalPercent == 100;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pengaturan Alokasi')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SpendlyCard(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Expanded(child: _modeTab('Otomatis (%)', 'percentage')),
                      const SizedBox(width: 6),
                      Expanded(child: _modeTab('Manual (Rp)', 'nominal')),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                ..._pockets.map((p) {
                  final id = int.parse('${p['id']}');
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SpendlyCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p['name'] ?? '',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Kode: ${p['code']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: TextField(
                              controller: _controllers[id],
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.right,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                suffixText: _mode == 'percentage' ? '%' : null,
                                prefixText: _mode == 'nominal' ? 'Rp ' : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                if (_mode == 'percentage') ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: validTotal
                          ? AppColors.mintTint
                          : AppColors.dangerTint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: validTotal
                            ? AppColors.accentMint
                            : AppColors.danger,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Persentase Alokasi',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '$_totalPercent% / 100%',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: validTotal
                                ? AppColors.accentMint
                                : AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _saving ? null : _saveSettings,
                  child: Text(_saving ? 'Menyimpan...' : 'Simpan Pengaturan'),
                ),
              ],
            ),
    );
  }

  Widget _modeTab(String label, String val) {
    final active = _mode == val;
    return InkWell(
      onTap: () => setState(() => _mode = val),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: active ? AppColors.primaryNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
