import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/bloc.dart';
import '../widgets/widgets.dart';
class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        elevation: 0,
      ),
      body: const ProductsView(),
    );
  }
}
class ProductsView extends StatefulWidget {
  const ProductsView({super.key});
  @override
  State<ProductsView> createState() => _ProductsViewState();
}
class _ProductsViewState extends State<ProductsView> {
  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(const LoadProducts(limit: 20, offset: 0));
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductInitial || state is ProductLoading) {
          return const ProductLoadingView();
        }
        if (state is ProductLoaded) {
          return RefreshIndicator(
            onRefresh: () async {
              context.read<ProductBloc>().add(const RefreshProducts(limit: 20));
            },
            child: state.products.isEmpty
                ? _buildEmptyView()
                : ListView.builder(
                    itemCount: state.products.length,
                    itemBuilder: (context, index) {
                      final product = state.products[index];
                      return ProductListItem(product: product);
                    },
                  ),
          );
        }
        if (state is ProductError) {
          return ProductErrorView(
            message: state.message,
            statusCode: state.statusCode,
            onRetry: () {
              context.read<ProductBloc>().add(const LoadProducts(limit: 20, offset: 0));
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
  Widget _buildEmptyView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 72),
          SizedBox(height: 16),
          Text('No products found'),
        ],
      ),
    );
  }
}
