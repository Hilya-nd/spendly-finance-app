import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../shared/widgets/spendly_widgets.dart';
import '../categories/category_list_screen.dart';

class BudgetFormScreen extends StatefulWidget {
  final int month;
  final int year;
  final int? initialCategoryId;
  final int? initialLimit;

  const BudgetFormScreen({
    super.key,
    required this.month,
    required this.year,
    this.initialCategoryId,
    this.initialLimit,
  });

  @override
  State<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends State<BudgetFormScreen> {
  List _expenseCategories = [];
  int? _selectedCategoryId;
  late TextEditingController _limitCtrl;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
    _limitCtrl = TextEditingController(
      text: widget.initialLimit != null ? '${widget.initialLimit}' : '',
    );
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('categories.php', {'type': 'expense'});
      if (!mounted) return;
      final list = res['data'] as List? ?? [];
      setState(() {
        _expenseCategories = list;
        _selectedCategoryId ??= list.isNotEmpty
            ? int.parse('${list.first['id']}')
            : null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _save() async {
    final limit = int.tryParse(_limitCtrl.text.replaceAll('.', '').trim()) ?? 0;
    if (_selectedCategoryId == null || limit <= 0) {
      showSpendlySnack(
        context,
        'Pilih kategori dan isi batas nominal valid',
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ApiService.post('budgets.php', {
        'category_id': _selectedCategoryId,
        'limit_amount': limit,
        'month': widget.month,
        'year': widget.year,
      });
      if (!mounted) return;
      showSpendlySnack(context, 'Anggaran bulanan disimpan');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Atur Anggaran')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SpendlyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kategori Pengeluaran',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      if (_expenseCategories.isEmpty)
                        OutlinedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CategoryListScreen(),
                            ),
                          ).then((_) => _loadCategories()),
                          child: const Text('Buat Kategori Pengeluaran Dulu'),
                        )
                      else
                        DropdownButtonFormField<int>(
                          value: _selectedCategoryId,
                          items: _expenseCategories
                              .map(
                                (c) => DropdownMenuItem<int>(
                                  value: int.parse('${c['id']}'),
                                  child: Text(c['name']),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedCategoryId = v),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        'Batas Anggaran Bulanan (Rp)',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _limitCtrl,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryNavy,
                        ),
                        decoration: const InputDecoration(
                          prefixText: 'Rp ',
                          hintText: '500000',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Menyimpan...' : 'Simpan Anggaran'),
                ),
              ],
            ),
    );
  }
}
