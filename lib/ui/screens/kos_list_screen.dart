
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/view_state.dart';
import '../../providers/kos_provider.dart';
import 'kos_detail_screen.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/kos_card_widget.dart';

class KosListScreen extends StatelessWidget {
  const KosListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'KosFinder',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<KosProvider>(
        builder: (context, provider, child) {
          switch (provider.listState) {
            case ViewState.initial:
            case ViewState.loading:
              return const Center(
                child: CircularProgressIndicator(),
              );

            case ViewState.loaded:
              return RefreshIndicator(
                onRefresh: provider.loadKos,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.kosList.length,
                  itemBuilder: (context, index) {
                    final kos = provider.kosList[index];

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => KosDetailScreen(
                              kosId: kos.id,
                            ),
                          ),
                        );
                      },
                      child: KosCardWidget(kos: kos),
                    );
                  },
                ),
              );

            case ViewState.empty:
              return const EmptyStateWidget();

            case ViewState.error:
              return ErrorStateWidget(
                message: provider.errorMessage ?? 'Terjadi kesalahan.',
                onRetry: provider.loadKos,
              );
          }
        },
      ),
    );
  }
}
