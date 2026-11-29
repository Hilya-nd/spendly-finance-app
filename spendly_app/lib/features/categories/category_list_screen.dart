import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../shared/widgets/spendly_widgets.dart';

class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  String _selectedType = 'expense';
  bool _loading = true;
  List _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('categories.php', {
        'type': _selectedType,
      });
      if (!mounted) return;
      setState(() {
        _categories = res['data'] ?? [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _openFormDialog({Map<String, dynamic>? existing}) async {
    final nameCtrl = TextEditingController(text: existing?['name'] ?? '');
    String selectedIcon = existing?['icon_name'] ?? 'utensils';
    String selectedColor = existing?['color_hex'] ?? '#5B8DEF';

    final icons = [
      'utensils',
      'coffee',
      'car',
      'wifi',
      'book',
      'briefcase',
      'award',
      'wallet',
    ];
    final colors = ['#5B8DEF', '#65C9A5', '#F4B860', '#E57373', '#243B53'];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                existing == null ? 'Tambah Kategori' : 'Edit Kategori',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: 'Nama kategori'),
              ),
              const SizedBox(height: 14),
              Text('Pilih Ikon', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: icons.map((ic) {
                  final active = selectedIcon == ic;
                  return InkWell(
                    onTap: () => setModalState(() => selectedIcon = ic),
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
                        color: active ? Colors.white : AppColors.primaryNavy,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(
                'Pilih Warna',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Row(
                children: colors.map((hex) {
                  final active = selectedColor == hex;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () => setModalState(() => selectedColor = hex),
                      child: Container(
                        width: 32,
                        height: 32,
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
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  Navigator.pop(ctx);
                  try {
                    if (existing == null) {
                      await ApiService.post('categories.php', {
                        'name': nameCtrl.text.trim(),
                        'type': _selectedType,
                        'icon_name': selectedIcon,
                        'color_hex': selectedColor,
                      });
                    } else {
                      await ApiService.put('categories.php', {
                        'id': int.parse('${existing['id']}'),
                        'name': nameCtrl.text.trim(),
                        'icon_name': selectedIcon,
                        'color_hex': selectedColor,
                      });
                    }
                    _loadCategories();
                  } catch (e) {
                    if (mounted) {
                      showSpendlySnack(context, e.toString(), isError: true);
                    }
                  }
                },
                child: const Text('Simpan Kategori'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteCategory(int id) async {
    try {
      await ApiService.delete('categories.php', id);
      _loadCategories();
    } catch (e) {
      if (!mounted) return;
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
      appBar: AppBar(title: const Text('Kategori')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SpendlyCard(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(child: _tab('Pengeluaran', 'expense')),
                  const SizedBox(width: 6),
                  Expanded(child: _tab('Pemasukan', 'income')),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _categories.isEmpty
                ? Center(
                    child: Text(
                      'Belum ada kategori. Tekan tombol di bawah.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final cat = _categories[i];
                      final color = AppColors.fromHex(
                        cat['color_hex'] ?? '#5B8DEF',
                      );
                      return SpendlyCard(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                SpendlyIcons.byName(
                                  cat['icon_name'] ?? 'wallet',
                                ),
                                size: 19,
                                color: color,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat['name'] ?? '',
                                    style: GoogleFonts.inter(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${cat['transaction_count'] ?? 0} transaksi',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: AppColors.secondaryBlue,
                              ),
                              onPressed: () => _openFormDialog(existing: cat),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: AppColors.danger,
                              ),
                              onPressed: () =>
                                  _deleteCategory(int.parse('${cat['id']}')),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: ElevatedButton.icon(
              onPressed: () => _openFormDialog(),
              icon: const Icon(Icons.add_rounded, color: AppColors.accentMint),
              label: const Text('Tambah Kategori'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(String label, String value) {
    final active = _selectedType == value;
    return InkWell(
      onTap: () {
        setState(() => _selectedType = value);
        _loadCategories();
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 38,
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
