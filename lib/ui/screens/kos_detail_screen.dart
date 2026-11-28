
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/view_state.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/kos_provider.dart';
import '../widgets/error_state_widget.dart';

class KosDetailScreen extends StatefulWidget {
  const KosDetailScreen({
    super.key,
    required this.kosId,
  });

  final String kosId;

  @override
  State<KosDetailScreen> createState() => _KosDetailScreenState();
}

class _KosDetailScreenState extends State<KosDetailScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<KosProvider>().loadKosDetail(widget.kosId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kos'),
      ),
      body: Consumer<KosProvider>(
        builder: (context, provider, child) {
          switch (provider.detailState) {
            case ViewState.initial:
            case ViewState.loading:
              return const Center(
                child: CircularProgressIndicator(),
              );

            case ViewState.loaded:
              final kos = provider.selectedKos;

              if (kos == null) {
                return ErrorStateWidget(
                  message: 'Data detail kos tidak tersedia.',
                  onRetry: () => provider.loadKosDetail(widget.kosId),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kos.nama,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('${kos.alamat}, ${kos.area}'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      CurrencyFormatter.formatMonthlyRupiah(
                        kos.hargaBulanan,
                      ),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.teal,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Divider(height: 32),
                    Text(
                      'Fasilitas',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (kos.fasilitas.isEmpty)
                      const Text('Belum ada informasi fasilitas.')
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: kos.fasilitas
                            .map(
                              (facility) => Chip(
                                label: Text(facility),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 24),
                    Text(
                      'Deskripsi',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(kos.deskripsi),
                    const SizedBox(height: 24),
                    Text(
                      'Kamar tersedia',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('${kos.jumlahKamarTersedia} kamar'),
                  ],
                ),
              );

            case ViewState.empty:
              return const Center(
                child: Text('Data kos tidak ditemukan.'),
              );

            case ViewState.error:
              return ErrorStateWidget(
                message: provider.detailErrorMessage ??
                    'Terjadi kesalahan saat memuat detail kos.',
                onRetry: () => provider.loadKosDetail(widget.kosId),
              );
          }
        },
      ),
    );
  }
}
