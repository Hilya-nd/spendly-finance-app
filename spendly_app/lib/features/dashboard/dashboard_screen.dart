import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/spendly_widgets.dart';
import '../budgets/budget_list_screen.dart';
import '../emergency_fund/emergency_fund_screen.dart';
import '../savings/savings_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;
  const DashboardScreen({super.key, required this.onNavigateTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _data = {};

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.get('dashboard.php');
      if (!mounted) return;
      setState(() {
        _data = res['data'] ?? {};
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = _data['settings'] ?? {};
    final summary = _data['summary'] ?? {};
    final cashflow = _data['cashflow'] ?? {};
    final List pockets = _data['pockets'] ?? [];
    final List warnings = _data['budget_warnings'] ?? [];
    final List recentTx = _data['recent_transactions'] ?? [];

    final userName = settings['user_name'] ?? 'Pengguna';
    final totalSaldo = summary['total_saldo_aktif'] ?? 0;
    final saldoTabungan = summary['saldo_tabungan'] ?? 0;
    final saldoDarurat = summary['saldo_dana_darurat'] ?? 0;
    final targetDarurat =
        num.tryParse('${summary['target_dana_darurat'] ?? 0}') ?? 0;
    final daruratPct = targetDarurat > 0
        ? ((num.tryParse('$saldoDarurat') ?? 0) / targetDarurat * 100).round()
        : 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboard,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    SpendlyCard(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            size: 40,
                            color: AppColors.danger,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Gagal terhubung ke server PHP',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _loadDashboard,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    // Header Sapaan (tanpa avatar profil)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Halo, $userName!',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                              Text(
                                'Keuanganmu terkendali hari ini',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BudgetListScreen(),
                            ),
                          ).then((_) => _loadDashboard()),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.pie_chart_rounded,
                                  size: 16,
                                  color: AppColors.secondaryBlue,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Anggaran',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryNavy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Kartu Total Saldo Aktif
                    SpendlyHeroCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Saldo Aktif (Semua Kantong)',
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
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  'Sisa Saldo',
                                  style: GoogleFonts.inter(
                                    fontSize: 10.5,
                                    color: AppColors.accentMint,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            Formatters.rupiah(totalSaldo),
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Akumulasi saldo dari seluruh kantong uang aktif',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF9FB3C8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Kartu Terpisah Pemasukan & Pengeluaran Bulan Ini (Jelas & Mudah Dibaca)
                    Row(
                      children: [
                        Expanded(
                          child: SpendlyCard(
                            padding: const EdgeInsets.all(13),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: AppColors.mintTint,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.arrow_downward_rounded,
                                        size: 16,
                                        color: AppColors.accentMint,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Pemasukan',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  Formatters.rupiah(
                                    cashflow['total_pemasukan'] ?? 0,
                                  ),
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accentMint,
                                  ),
                                ),
                                Text(
                                  'Bulan ini',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SpendlyCard(
                            padding: const EdgeInsets.all(13),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: AppColors.dangerTint,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.arrow_upward_rounded,
                                        size: 16,
                                        color: AppColors.danger,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Pengeluaran',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  Formatters.rupiah(
                                    cashflow['total_pengeluaran'] ?? 0,
                                  ),
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.danger,
                                  ),
                                ),
                                Text(
                                  'Bulan ini',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Peringatan Anggaran
                    if (warnings.isNotEmpty) ...[
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BudgetListScreen(),
                          ),
                        ).then((_) => _loadDashboard()),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.warningTint,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                size: 20,
                                color: Color(0xFFD9822B),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${warnings.length} kategori mendekati/melewati batas anggaran bulan ini.',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF7C4A12),
                                  ),
                                ),
                              ),
                              Text(
                                'Cek >',
                                style: GoogleFonts.inter(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFD9822B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Ringkasan Tabungan & Dana Darurat
                    Row(
                      children: [
                        Expanded(
                          child: SpendlyCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SavingsListScreen(),
                              ),
                            ).then((_) => _loadDashboard()),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: AppColors.mintTint,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.savings_rounded,
                                        size: 16,
                                        color: AppColors.accentMint,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.mintTint,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        'Target',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.accentMint,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tabungan',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  Formatters.rupiah(saldoTabungan),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryNavy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SpendlyCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const EmergencyFundScreen(),
                              ),
                            ).then((_) => _loadDashboard()),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: AppColors.blueTint,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.verified_user_rounded,
                                        size: 16,
                                        color: AppColors.secondaryBlue,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.blueTint,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        '$daruratPct%',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.secondaryBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Dana Darurat',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  Formatters.rupiah(saldoDarurat),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryNavy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Ringkasan Alokasi Uang
                    SpendlyCard(
                      onTap: () => widget.onNavigateTab(2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Ringkasan Alokasi Uang',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                '${pockets.length} Kantong >',
                                style: GoogleFonts.inter(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondaryBlue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (pockets.isEmpty)
                            Text(
                              'Belum ada kantong uang. Ketuk untuk membuat kantong alokasi.',
                              style: Theme.of(context).textTheme.bodySmall,
                            )
                          else
                            Wrap(
                              spacing: 12,
                              runSpacing: 6,
                              children: pockets.map((p) {
                                final color = AppColors.fromHex(
                                  p['color_hex'] ?? '#5B8DEF',
                                );
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${p['name']} (${p['allocation_percent']}%)',
                                      style: GoogleFonts.inter(
                                        fontSize: 11.5,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Transaksi Terbaru
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Transaksi Terbaru',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        InkWell(
                          onTap: () => widget.onNavigateTab(1),
                          child: Text(
                            'Lihat Semua',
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
                    if (recentTx.isEmpty)
                      SpendlyCard(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Text(
                              'Belum ada transaksi tercatat.\nBuka tab Transaksi untuk menambah catatan baru.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ),
                      )
                    else
                      SpendlyCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: List.generate(recentTx.length, (i) {
                            final tx = recentTx[i];
                            final isIncome = tx['type'] == 'income';
                            final color = AppColors.fromHex(
                              tx['color_hex'] ?? '#5B8DEF',
                            );
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: i == recentTx.length - 1
                                    ? null
                                    : const Border(
                                        bottom: BorderSide(
                                          color: AppColors.border,
                                        ),
                                      ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      SpendlyIcons.byName(
                                        tx['icon_name'] ?? 'wallet',
                                      ),
                                      size: 18,
                                      color: color,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tx['title'] ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '${tx['category_name']} • ${Formatters.shortDate(tx['transaction_date'] ?? '')}',
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    Formatters.signedRupiah(
                                      tx['amount'] ?? 0,
                                      isIncome,
                                    ),
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isIncome
                                          ? AppColors.accentMint
                                          : AppColors.danger,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
