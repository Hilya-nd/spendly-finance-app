import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';
import '../categories/category_list_screen.dart';
import '../pockets/allocation_screen.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  String _type = 'expense'; // 'expense' | 'income'
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _selectedDate = Formatters.isoToday();

  List _categories = [];
  List _pockets = [];
  int? _selectedCategoryId;
  int? _selectedPocketId;
  bool _loadingData = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    setState(() => _loadingData = true);
    try {
      final catRes = await ApiService.get('categories.php', {'type': _type});
      final pocketRes = await ApiService.get('pockets.php');
      if (!mounted) return;
      final cats = catRes['data'] as List? ?? [];
      final pocks = pocketRes['data'] as List? ?? [];
      setState(() {
        _categories = cats;
        _pockets = pocks;
        _selectedCategoryId = cats.isNotEmpty
            ? int.parse('${cats.first['id']}')
            : null;
        _selectedPocketId = (_type == 'expense' && pocks.isNotEmpty)
            ? int.parse('${pocks.first['id']}')
            : null;
        _loadingData = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingData = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_selectedDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _selectedDate =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _submit() async {
    final cleanDigits = _amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = int.tryParse(cleanDigits) ?? 0;

    if (_titleCtrl.text.trim().isEmpty ||
        amount <= 0 ||
        _selectedCategoryId == null) {
      showSpendlySnack(
        context,
        'Lengkapi judul, nominal, dan kategori transaksi',
        isError: true,
      );
      return;
    }
    if (_type == 'expense' && _selectedPocketId == null) {
      showSpendlySnack(
        context,
        'Pilih sumber kantong uang terlebih dahulu',
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ApiService.post('transactions.php', {
        'title': _titleCtrl.text.trim(),
        'amount': amount,
        'type': _type,
        'category_id': _selectedCategoryId,
        'pocket_id': _selectedPocketId,
        'transaction_date': _selectedDate,
        'note': _noteCtrl.text.trim(),
      });
      if (!mounted) return;
      showSpendlySnack(context, 'Transaksi berhasil disimpan');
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: _loadingData
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Toggle Pengeluaran / Pemasukan
                SpendlyCard(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Expanded(
                        child: _typeTab(
                          'Pengeluaran',
                          'expense',
                          AppColors.danger,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _typeTab(
                          'Pemasukan',
                          'income',
                          AppColors.accentMint,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Judul & Nominal
                SpendlyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Judul Transaksi',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Makan Siang / Uang Saku',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Nominal (Rp)',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _amountCtrl,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryNavy,
                        ),
                        decoration: const InputDecoration(
                          prefixText: 'Rp ',
                          hintText: '0',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Kategori
                SpendlyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kategori',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CategoryListScreen(),
                              ),
                            ).then((_) => _loadOptions()),
                            child: Text(
                              '+ Kelola',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_categories.isEmpty)
                        OutlinedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CategoryListScreen(),
                            ),
                          ).then((_) => _loadOptions()),
                          child: const Text('Buat Kategori Terlebih Dahulu'),
                        )
                      else
                        DropdownButtonFormField<int>(
                          value: _selectedCategoryId,
                          items: _categories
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
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Sumber Kantong Uang
                SpendlyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _type == 'expense'
                            ? 'Sumber Kantong Uang (Wajib)'
                            : 'Tujuan Kantong Uang',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      if (_pockets.isEmpty && _type == 'expense')
                        OutlinedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AllocationScreen(),
                            ),
                          ).then((_) => _loadOptions()),
                          child: const Text('Buat Kantong Uang Dulu'),
                        )
                      else
                        DropdownButtonFormField<int?>(
                          value: _selectedPocketId,
                          items: [
                            if (_type == 'income')
                              const DropdownMenuItem<int?>(
                                value: null,
                                child: Text('Otomatis Bagi ke Semua Kantong'),
                              ),
                            ..._pockets.map(
                              (p) => DropdownMenuItem<int?>(
                                value: int.parse('${p['id']}'),
                                child: Text(
                                  '${p['name']} (${Formatters.rupiah(p['balance'])})',
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _selectedPocketId = v),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Tanggal & Catatan
                SpendlyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tanggal',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(12),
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
                              Text(
                                Formatters.shortDate(_selectedDate),
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 17,
                                color: AppColors.secondaryBlue,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Catatan (Opsional)',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _noteCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Tambahkan keterangan transaksi...',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(_saving ? 'Menyimpan...' : 'Simpan Transaksi'),
                ),
              ],
            ),
    );
  }

  Widget _typeTab(String label, String value, Color activeColor) {
    final active = _type == value;
    return InkWell(
      onTap: () {
        if (_type == value) return;
        setState(() => _type = value);
        _loadOptions();
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
