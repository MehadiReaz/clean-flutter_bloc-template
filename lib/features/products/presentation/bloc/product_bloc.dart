import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/api_result.dart';
import '../../domain/usecases/get_products_usecases.dart';
import 'product_event.dart';
import 'product_state.dart';

@injectable
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProductsUseCase _getProductsUseCase;

  ProductBloc(this._getProductsUseCase) : super(const ProductInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<RefreshProducts>(_onRefreshProducts);
    on<LoadMoreProducts>(_onLoadMoreProducts);
  }

  /// Handle initial load of products
  /// Emits [ProductLoading] while fetching, then [ProductLoaded] or [ProductError]
  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());

    final result = await _getProductsUseCase();

    result.when(
      success: (products) {
        emit(
          ProductLoaded(
            products: products,
            hasReachedMax: products.length < event.limit,
            currentOffset: event.limit,
          ),
        );
      },
      failure: (message, statusCode) {
        emit(
          ProductError(
            message: (message).isNotEmpty ? message : 'Failed to load products',
            statusCode: statusCode,
          ),
        );
      },
    );
  }

  /// Handle refresh of products (pull-to-refresh)
  /// Resets pagination and fetches fresh data
  /// Preserves current data if refresh fails
  Future<void> _onRefreshProducts(
    RefreshProducts event,
    Emitter<ProductState> emit,
  ) async {
    final result = await _getProductsUseCase();

    result.when(
      success: (products) {
        emit(
          ProductLoaded(
            products: products,
            hasReachedMax: products.length < event.limit,
            currentOffset: event.limit,
          ),
        );
      },
      failure: (message, statusCode) {
        // Preserve current state on refresh failure to avoid jarring UX
        if (state is ProductLoaded) {
          // Keep existing state but could show a snackbar in UI
          return;
        } else {
          emit(
            ProductError(
              message: (message).isNotEmpty ? message : 'Failed to refresh products',
              statusCode: statusCode,
            ),
          );
        }
      },
    );
  }

  /// Handle loading more products (pagination)
  /// Only executes if current state is [ProductLoaded] and hasn't reached max
  /// Appends new products to existing list
  Future<void> _onLoadMoreProducts(
    LoadMoreProducts event,
    Emitter<ProductState> emit,
  ) async {
    final currentState = state;
    
    // Only load more if we're in a loaded state
    if (currentState is! ProductLoaded) return;

    // Don't load more if already at max
    if (currentState.hasReachedMax) return;

    // Emit loading state for pagination indicator
    emit(currentState.copyWith());

    final result = await _getProductsUseCase();

    result.when(
      success: (newProducts) {
        // Check if we've reached the end
        final hasReachedMax = newProducts.isEmpty || 
            newProducts.length < event.limit;

        emit(
          currentState.copyWith(
            products: [...currentState.products, ...newProducts],
            hasReachedMax: hasReachedMax,
            currentOffset: currentState.currentOffset + newProducts.length,
          ),
        );
      },
      failure: (message, statusCode) {
        // Keep showing current data on pagination error
        // UI can show error snackbar/toast
        emit(currentState);
      },
    );
  }
}