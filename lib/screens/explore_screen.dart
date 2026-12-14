import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/explore_category.dart';
import '../providers/taxon_provider.dart';
import '../widgets/error_view.dart';
import '../widgets/taxon_card.dart';
import 'detail_screen.dart';

/// Halaman Jelajah spesies.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaxonProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jelajah Alam',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                'Siapa yang kamu temui hari ini?',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        _buildSearchField(context, scheme),
        const SizedBox(height: 12),
        _buildChips(context, provider, scheme),
        const SizedBox(height: 12),
        Expanded(child: _buildBody(context, provider)),
      ],
    );
  }

  /// Kolom pencarian.
  Widget _buildSearchField(BuildContext context, ColorScheme scheme) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: color),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: context.read<TaxonProvider>().onSearchChanged,
        onSubmitted: context.read<TaxonProvider>().search,
        decoration: InputDecoration(
          hintText: 'Cari burung, bunga, ikan...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Theme.of(context).cardTheme.color,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          enabledBorder: border(scheme.outline),
          focusedBorder: border(scheme.primary),
        ),
      ),
    );
  }

  /// Pilihan kategori.
  Widget _buildChips(
    BuildContext context,
    TaxonProvider provider,
    ColorScheme scheme,
  ) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: kCategories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final selected = provider.categoryIndex == i;
          return ChoiceChip(
            label: Text(kCategories[i].label),
            selected: selected,
            showCheckmark: false,
            shape: const StadiumBorder(),
            side: BorderSide(color: selected ? scheme.primary : scheme.outline),
            backgroundColor: scheme.secondary,
            selectedColor: scheme.primary,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? scheme.onPrimary : scheme.onSecondary,
            ),
            onSelected: (_) {
              FocusScope.of(context).unfocus();
              _controller.clear();
              context.read<TaxonProvider>().selectCategory(i);
            },
          );
        },
      ),
    );
  }

  /// Isi halaman sesuai keadaan data.
  Widget _buildBody(BuildContext context, TaxonProvider provider) {
    switch (provider.status) {
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadStatus.error:
        return ErrorView(
          message: provider.errorMessage,
          onRetry: provider.reload,
        );
      case LoadStatus.empty:
        return Center(
          child: Text(
            provider.searchText.isEmpty
                ? 'Belum ada data.'
                : 'Tidak ada hasil untuk "${provider.searchText}".',
          ),
        );
      case LoadStatus.data:
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.74,
                ),
                itemCount: provider.items.length,
                itemBuilder: (context, index) {
                  final taxon = provider.items[index];
                  return TaxonCard(
                    taxon: taxon,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(taxon: taxon),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (provider.hasMore)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: provider.loadingMore
                      ? const Center(child: CircularProgressIndicator())
                      : OutlinedButton(
                          onPressed: provider.loadMore,
                          child: const Text('Muat lebih banyak'),
                        ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        );
    }
  }
}