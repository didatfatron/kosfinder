import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/view_state.dart';
import '../../models/kos_filter_model.dart';
import '../../providers/kos_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/kos_card_widget.dart';
import '../widgets/kos_filter_widget.dart';
import 'kos_detail_screen.dart';
import 'owner_auth_screen.dart';

class KosListScreen extends StatefulWidget {
  const KosListScreen({super.key});

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final provider = context.read<KosProvider>();

    if (_searchController.text.isEmpty && provider.searchQuery.isNotEmpty) {
      _searchController.text = provider.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search(KosProvider provider) async {
    final currentFilter = provider.activeFilter;
    final keyword = _searchController.text.trim();

    await provider.applyFilters(
      KosFilterModel(
        keyword: keyword.isEmpty ? null : keyword,
        minPrice: currentFilter.minPrice,
        maxPrice: currentFilter.maxPrice,
        facilities: currentFilter.facilities,
      ),
    );
  }

  Future<void> _applyPriceAndFacilities(
    KosProvider provider,
    KosFilterModel filter,
  ) async {
    await provider.applyFilters(
      KosFilterModel(
        keyword: provider.searchQuery.isEmpty ? null : provider.searchQuery,
        minPrice: filter.minPrice,
        maxPrice: filter.maxPrice,
        facilities: filter.facilities,
      ),
    );
  }

  Future<void> _resetFilters(KosProvider provider) async {
    _searchController.clear();
    await provider.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'KosFinder',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            key: const ValueKey('owner-account-button'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const OwnerAuthScreen(),
                ),
              );
            },
            icon: const Icon(Icons.person_outline),
            label: const Text('Pemilik'),
          ),
        ],
      ),
      body: Consumer<KosProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  key: const ValueKey('kos-search-field'),
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(provider),
                  decoration: InputDecoration(
                    hintText: 'Cari area atau alamat kos...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      key: const ValueKey('search-submit-button'),
                      tooltip: 'Cari',
                      onPressed: () => _search(provider),
                      icon: const Icon(Icons.arrow_forward),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: provider.loadKos,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 16),
                    children: [
                      KosFilterWidget(
                        initialFilter: provider.activeFilter,
                        onApply: (filter) =>
                            _applyPriceAndFacilities(provider, filter),
                        onReset: () => _resetFilters(provider),
                      ),
                      _buildContent(provider),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(KosProvider provider) {
    switch (provider.listState) {
      case ViewState.initial:
      case ViewState.loading:
        return const SizedBox(
          height: 200,
          child: Center(child: CircularProgressIndicator()),
        );

      case ViewState.loaded:
        return Column(
          children: provider.kosList.map((kos) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => KosDetailScreen(kosId: kos.id),
                    ),
                  );
                },
                child: KosCardWidget(kos: kos),
              ),
            );
          }).toList(),
        );

      case ViewState.empty:
        if (provider.hasActiveFilters) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.search_off, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  provider.emptyMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _resetFilters(provider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset Filter'),
                ),
              ],
            ),
          );
        }

        return const SizedBox(height: 250, child: EmptyStateWidget());

      case ViewState.error:
        return SizedBox(
          height: 300,
          child: ErrorStateWidget(
            message: provider.errorMessage ?? 'Terjadi kesalahan.',
            onRetry: provider.loadKos,
          ),
        );
    }
  }
}
