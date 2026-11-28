import 'package:flutter/material.dart';

import '../../core/utils/currency_formatter.dart';
import '../../models/kos_model.dart';

class KosCardWidget extends StatelessWidget {
  const KosCardWidget({
    super.key,
    required this.kos,
  });

  final KosModel kos;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              kos.nama,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text('${kos.area} • ${kos.alamat}'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              CurrencyFormatter.formatMonthlyRupiah(kos.hargaBulanan),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (kos.fasilitas.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: kos.fasilitas
                    .map(
                      (facility) => Chip(
                        label: Text(facility),
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 8),
            Text('Kamar tersedia: ${kos.jumlahKamarTersedia}'),
          ],
        ),
      ),
    );
  }
}