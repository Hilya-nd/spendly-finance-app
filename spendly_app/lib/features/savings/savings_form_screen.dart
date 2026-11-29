import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';

class SavingsFormScreen extends StatefulWidget {
  const SavingsFormScreen({super.key});

  @override
  State<SavingsFormScreen> createState() => _SavingsFormScreenState();
}

class _SavingsFormScreenState extends State<SavingsFormScreen> {
  final _titleCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  String _targetDate = Formatters.isoToday();
  String _icon = 'laptop';
  String _color = '#5B8DEF';
  bool _saving = false;

  Future<void> _submit() async {
    final target = int.tryParse(_targetCtrl.text.trim()) ?? 0;
    if (_titleCtrl.text.trim().isEmpty || target <= 0) {
      showSpendlySnack(
        context,
        'Isi nama tujuan dan nominal target',
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ApiService.post('savings.php', {
        'action': 'create',
        'title': _titleCtrl.text.trim(),
        'target_amount': target,
        'target_date': _targetDate,
        'icon_name': _icon,
        'color_hex': _color,
      });
      if (!mounted) return;
      showSpendlySnack(context, 'Target tabungan berhasil dibuat');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final icons = ['laptop', 'graduation_cap', 'piggy_bank', 'car'];
    final colors = ['#5B8DEF', '#65C9A5', '#F4B860', '#243B53'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Target Tabungan Baru')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SpendlyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nama Tujuan',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Laptop Baru / Wisuda',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Nominal Target (Rp)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _targetCtrl,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    prefixText: 'Rp ',
                    hintText: '0',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Tanggal Target',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 90)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2035),
                    );
                    if (d != null) {
                      setState(() {
                        _targetDate =
                            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(Formatters.shortDate(_targetDate)),
                        const Icon(Icons.calendar_today_rounded, size: 17),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Ikon & Warna',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: icons.map((ic) {
                    final active = _icon == ic;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => setState(() => _icon = ic),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primaryNavy
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            SpendlyIcons.byName(ic),
                            size: 18,
                            color: active
                                ? Colors.white
                                : AppColors.primaryNavy,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: colors.map((hex) {
                    final active = _color == hex;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: InkWell(
                        onTap: () => setState(() => _color = hex),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.fromHex(hex),
                            shape: BoxShape.circle,
                            border: active
                                ? Border.all(
                                    color: AppColors.primaryNavy,
                                    width: 3,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saving ? null : _submit,
            child: Text(_saving ? 'Menyimpan...' : 'Simpan Target Tabungan'),
          ),
        ],
      ),
    );
  }
}
