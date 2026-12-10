import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/view_state.dart';
import '../../models/kos_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/owner_kos_provider.dart';
import '../widgets/kos_card_widget.dart';
import 'kos_list_screen.dart';
import 'owner_kos_form_screen.dart';

class OwnerKosListScreen extends StatefulWidget {
  const OwnerKosListScreen({super.key});

  @override
  State<OwnerKosListScreen> createState() => _OwnerKosListScreenState();
}

class _OwnerKosListScreenState extends State<OwnerKosListScreen> {
  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar dari akun pemilik?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const ValueKey('owner-logout-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await context.read<AuthProvider>().logout();
    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const KosListScreen()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<AuthProvider>().errorMessage ?? 'Logout gagal.',
          ),
        ),
      );
    }
  }

  Future<void> _deleteKos(String id, String nama) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kos'),
        content: Text(
          'Yakin ingin menghapus "$nama"? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-kos'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await context.read<OwnerKosProvider>().deleteKos(id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Kos berhasil dihapus.'
              : context.read<OwnerKosProvider>().errorMessage ??
                    'Gagal menghapus kos.',
        ),
      ),
    );
  }

  Future<void> _openKosForm({KosModel? kos}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => OwnerKosFormScreen(kos: kos)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kos Saya'),
        actions: [
          IconButton(
            key: const ValueKey('owner-logout-button'),
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('owner-add-kos-button'),
        onPressed: () => _openKosForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kos'),
      ),
      body: Consumer<OwnerKosProvider>(
        builder: (context, provider, child) {
          switch (provider.state) {
            case ViewState.initial:
            case ViewState.loading:
              return const Center(child: CircularProgressIndicator());

            case ViewState.empty:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.home_work_outlined,
                        size: 72,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada kos yang ditambahkan.',
                        key: ValueKey('owner-empty-message'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _openKosForm(),
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Kos'),
                      ),
                    ],
                  ),
                ),
              );

            case ViewState.error:
              final message = provider.errorMessage ?? 'Terjadi kesalahan.';
              final denied = message.toLowerCase().contains('akses ditolak');
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        denied ? Icons.lock_outline : Icons.cloud_off_outlined,
                        size: 56,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        message,
                        key: const ValueKey('owner-error-message'),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        key: const ValueKey('owner-retry-button'),
                        onPressed: provider.loadKos,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );

            case ViewState.loaded:
              return RefreshIndicator(
                onRefresh: provider.loadKos,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    Text(
                      'Daftar kos milik Anda (${provider.kosList.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    ...provider.kosList.map(
                      (kos) => Column(
                        children: [
                          KosCardWidget(kos: kos),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                key: ValueKey('edit-kos-${kos.id}'),
                                onPressed: () => _openKosForm(kos: kos),
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Ubah'),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                key: ValueKey('delete-kos-${kos.id}'),
                                style: TextButton.styleFrom(
                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.error,
                                ),
                                onPressed: () => _deleteKos(kos.id, kos.nama),
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Hapus'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              );
          }
        },
      ),
    );
  }
}
