import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';
import 'allocation_settings_screen.dart';
import 'pocket_detail_screen.dart';

class AllocationScreen extends StatefulWidget {
  const AllocationScreen({super.key});

  @override
  State<AllocationScreen> createState() => _AllocationScreenState();
}

class _AllocationScreenState extends State<AllocationScreen> {
  bool _loading = true;
  String _mode = 'percentage';
  List _pockets = [];

  @override
  void initState() {
    super.initState();
    _loadPockets();
  }

  Future<void> _loadPockets() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('pockets.php');
      if (!mounted) return;
      setState(() {
        _mode = res['allocation_mode'] ?? 'percentage';
        _pockets = res['data'] ?? [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSpendlySnack(context, e.toString(), isError: true);
    }
  }

  Future<void> _showCreatePocketDialog() async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedCode = 'kebutuhan';
    String selectedColor = '#5B8DEF';
    String selectedIcon = 'wallet';

    final presets = [
      {
        'code': 'kebutuhan',
        'label': 'Kebutuhan',
        'color': '#5B8DEF',
        'icon': 'wallet',
      },
      {
        'code': 'keinginan',
        'label': 'Keinginan',
        'color': '#F4B860',
        'icon': 'coffee',
      },
      {
        'code': 'tabungan',
        'label': 'Tabungan',
        'color': '#65C9A5',
        'icon': 'piggy_bank',
      },
      {
        'code': 'darurat',
        'label': 'Dana Darurat',
        'color': '#243B53',
        'icon': 'shield',
      },
    ];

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
                'Buat Kantong Uang',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Text(
                'Pilih Template Cepat:',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: presets.map((p) {
                  final active = selectedCode == p['code'];
                  return ChoiceChip(
                    label: Text(p['label']!),
                    selected: active,
                    onSelected: (_) {
                      setModalState(() {
                        selectedCode = p['code']!;
                        nameCtrl.text = p['label']!;
                        selectedColor = p['color']!;
                        selectedIcon = p['icon']!;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  hintText: 'Nama Kantong Uang',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  hintText: 'Deskripsi singkat (opsional)',
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  Navigator.pop(ctx);
                  try {
                    await ApiService.post('pockets.php', {
                      'action': 'create',
                      'code': selectedCode,
                      'name': nameCtrl.text.trim(),
                      'description': descCtrl.text.trim(),
                      'color_hex': selectedColor,
                      'icon_name': selectedIcon,
                    });
                    _loadPockets();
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
                child: const Text('Simpan Kantong'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalBalance = _pockets.fold<num>(
      0,
      (sum, item) => sum + (num.tryParse('${item['balance']}') ?? 0),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadPockets,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Alokasi Uang',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _showCreatePocketDialog,
                              icon: const Icon(
                                Icons.add_circle_outline_rounded,
                                color: AppColors.primaryNavy,
                              ),
                              tooltip: 'Tambah Kantong',
                            ),
                            InkWell(
                              onTap: () async {
                                final ok = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const AllocationSettingsScreen(),
                                  ),
                                );
                                if (ok == true) _loadPockets();
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryNavy,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.tune_rounded,
                                      size: 14,
                                      color: AppColors.accentMint,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Atur',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    SpendlyHeroCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Dana Teralokasi',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFFB8C7D9),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.rupiah(totalBalance),
                            style: GoogleFonts.poppins(
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _mode == 'percentage'
                                ? 'Mode Aktif: Alokasi Otomatis (%)'
                                : 'Mode Aktif: Alokasi Manual (Nominal Rp)',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              color: AppColors.accentMint,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (_pockets.isEmpty)
                      SpendlyCard(
                        child: Column(
                          children: [
                            Text(
                              'Belum ada kantong uang.\nBuat 4 kantong utama (Kebutuhan, Keinginan, Tabungan, Dana Darurat).',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _showCreatePocketDialog,
                              child: const Text('+ Buat Kantong Pertama'),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._pockets.map((p) {
                        final color = AppColors.fromHex(
                          p['color_hex'] ?? '#5B8DEF',
                        );
                        final pct =
                            num.tryParse('${p['allocation_percent'] ?? 0}') ??
                            0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SpendlyCard(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PocketDetailScreen(
                                    pocketId: int.parse('${p['id']}'),
                                  ),
                                ),
                              );
                              _loadPockets();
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
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        SpendlyIcons.byName(
                                          p['icon_name'] ?? 'wallet',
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
                                            p['name'] ?? '',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            p['description']
                                                        ?.toString()
                                                        .isNotEmpty ==
                                                    true
                                                ? p['description']
                                                : 'Kode: ${p['code']}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        _mode == 'percentage'
                                            ? '$pct%'
                                            : Formatters.rupiah(
                                                p['allocation_nominal'],
                                              ),
                                        style: GoogleFonts.poppins(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Saldo Kantong',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    Text(
                                      Formatters.rupiah(p['balance'] ?? 0),
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryNavy,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: (pct / 100).clamp(0.0, 1.0),
                                    minHeight: 6,
                                    backgroundColor: AppColors.background,
                                    valueColor: AlwaysStoppedAnimation(color),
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
      ),
    );
  }
}
