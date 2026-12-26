import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductDetailsPage extends StatelessWidget {
  const ProductDetailsPage({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('details'))),
      body: SafeArea(
        child: ChangeNotifierProvider(
          create: (_) => ProductProvider()..load(id: id),
          child: Consumer<ProductProvider>(
            builder: (context, state, child) {
              if (state.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              final product = state.selected;
              if (state.failed || product == null) {
                return Center(
                  child: TextButton(
                    onPressed: () => state.load(id: id),
                    child: Text(context.tr('retry')),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Container(
                    height: 300,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Image.network(
                      product.image,
                      errorBuilder: (_, error, stack) =>
                          const Icon(Icons.broken_image_outlined),
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    product.title,
                    style: text.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.tr(
                      'price',
                      namedArgs: {'value': product.price.toStringAsFixed(2)},
                    ),
                    style: text.headlineSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    context.tr('description'),
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    product.description,
                    style: text.bodyLarge?.copyWith(height: 1.6),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    context.tr('catalogue_notice'),
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
