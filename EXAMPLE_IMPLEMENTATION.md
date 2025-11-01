# Example Feature Implementation Guide

This guide demonstrates how to implement a complete feature using the template.

## Example: Products Feature

Let's implement a products feature with API calls and local caching.

### 1. Define the Model

**File:** `lib/common/data/models/product_model.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

@JsonSerializable()
class ProductModel extends Equatable {
  final int id;
  final String title;
  final String description;
  final double price;
  final String thumbnail;
  final String category;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnail,
    required this.category,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);

  @override
  List<Object?> get props => [id, title, description, price, thumbnail, category];
}
```

### 2. Add API Endpoints

**File:** `lib/common/data/data_sources/remote/api_service.dart`

```dart
@RestApi()
@injectable
abstract class ApiService {
  @factoryMethod
  factory ApiService(Dio dio) = _ApiService;

  @GET('/products')
  Future<PaginatedResponse<ProductModel>> getProducts(
    @Query('limit') int limit,
    @Query('skip') int skip,
  );

  @GET('/products/{id}')
  Future<ProductModel> getProductById(@Path('id') int id);

  @GET('/products/search')
  Future<PaginatedResponse<ProductModel>> searchProducts(
    @Query('q') String query,
  );
}
```

### 3. Define Database Table

**File:** `lib/core/database/tables/products_table.dart`

```dart
import 'package:drift/drift.dart';

class Products extends Table {
  @override
  String get tableName => 'products';

  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  RealColumn get price => real()();
  TextColumn get thumbnail => text()();
  TextColumn get category => text()();
  DateTimeColumn get cachedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
```

Then add to `app_database.dart`:

```dart
@DriftDatabase(
  tables: [
    Products,
  ],
)
```

### 4. Implement Local Data Source

**File:** `lib/common/data/data_sources/local/product_local_data_source.dart`

```dart
import 'package:injectable/injectable.dart';
import '../../../../core/database/app_database.dart';

@injectable
class ProductLocalDataSource {
  final AppDatabase _database;

  ProductLocalDataSource(this._database);

  Future<List<Product>> getAllProducts() async {
    return await _database.select(_database.products).get();
  }

  Future<Product?> getProductById(int id) async {
    return await (_database.select(_database.products)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertProduct(ProductsCompanion product) async {
    return await _database.into(_database.products).insert(
          product,
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> insertProducts(List<ProductsCompanion> products) async {
    await _database.batch((batch) {
      batch.insertAll(
        _database.products,
        products,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<int> deleteAllProducts() async {
    return await _database.delete(_database.products).go();
  }

  Stream<List<Product>> watchProducts() {
    return _database.select(_database.products).watch();
  }
}
```

### 5. Define Repository Interface

**File:** `lib/common/domain/repositories/product_repository.dart`

```dart
import '../../../core/network/api_result.dart';
import '../../data/models/product_model.dart';

abstract class ProductRepository {
  Future<ApiResult<List<ProductModel>>> getProducts({
    int limit = 20,
    int skip = 0,
  });

  Future<ApiResult<ProductModel>> getProductById(int id);

  Future<ApiResult<List<ProductModel>>> searchProducts(String query);

  Stream<List<ProductModel>> watchCachedProducts();
}
```

### 6. Implement Repository

**File:** `lib/common/data/repositories/product_repository_impl.dart`

```dart
import 'package:injectable/injectable.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/network_exception_handler.dart';
import '../../domain/repositories/product_repository.dart';
import '../data_sources/local/product_local_data_source.dart';
import '../data_sources/remote/api_service.dart';
import '../models/product_model.dart';

@Injectable(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  final ApiService _apiService;
  final ProductLocalDataSource _localDataSource;

  ProductRepositoryImpl(
    this._apiService,
    this._localDataSource,
  );

  @override
  Future<ApiResult<List<ProductModel>>> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      final response = await _apiService.getProducts(limit, skip);
      
      // Cache the products locally
      final productsCompanion = response.data.map((product) =>
        ProductsCompanion.insert(
          id: Value(product.id),
          title: product.title,
          description: product.description,
          price: product.price,
          thumbnail: product.thumbnail,
          category: product.category,
        ),
      ).toList();
      
      await _localDataSource.insertProducts(productsCompanion);
      
      return Success(response.data);
    } catch (e) {
      // Return cached data if available
      try {
        final cachedProducts = await _localDataSource.getAllProducts();
        if (cachedProducts.isNotEmpty) {
          return Success(cachedProducts.map(_mapToProductModel).toList());
        }
      } catch (_) {}
      
      return NetworkExceptionHandler.handleException(e);
    }
  }

  @override
  Future<ApiResult<ProductModel>> getProductById(int id) async {
    try {
      // Try cache first
      final cached = await _localDataSource.getProductById(id);
      if (cached != null) {
        return Success(_mapToProductModel(cached));
      }

      // Fetch from API
      final product = await _apiService.getProductById(id);
      
      // Cache it
      await _localDataSource.insertProduct(
        ProductsCompanion.insert(
          id: Value(product.id),
          title: product.title,
          description: product.description,
          price: product.price,
          thumbnail: product.thumbnail,
          category: product.category,
        ),
      );
      
      return Success(product);
    } catch (e) {
      return NetworkExceptionHandler.handleException(e);
    }
  }

  @override
  Future<ApiResult<List<ProductModel>>> searchProducts(String query) async {
    try {
      final response = await _apiService.searchProducts(query);
      return Success(response.data);
    } catch (e) {
      return NetworkExceptionHandler.handleException(e);
    }
  }

  @override
  Stream<List<ProductModel>> watchCachedProducts() {
    return _localDataSource.watchProducts().map(
      (products) => products.map(_mapToProductModel).toList(),
    );
  }

  ProductModel _mapToProductModel(Product product) {
    return ProductModel(
      id: product.id,
      title: product.title,
      description: product.description,
      price: product.price,
      thumbnail: product.thumbnail,
      category: product.category,
    );
  }
}
```

### 7. Create Use Case

**File:** `lib/common/domain/use_cases/get_products_use_case.dart`

```dart
import 'package:injectable/injectable.dart';
import '../../../core/network/api_result.dart';
import '../../data/models/product_model.dart';
import '../repositories/product_repository.dart';

@injectable
class GetProductsUseCase {
  final ProductRepository _repository;

  GetProductsUseCase(this._repository);

  Future<ApiResult<List<ProductModel>>> call({
    int limit = 20,
    int skip = 0,
  }) async {
    return await _repository.getProducts(limit: limit, skip: skip);
  }
}
```

### 8. Create BLoC

**File:** `lib/features/products/presentation/bloc/products_bloc.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../common/data/models/product_model.dart';
import '../../../../common/domain/use_cases/get_products_use_case.dart';
import '../../../../core/network/api_result.dart';

// Events
abstract class ProductsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductsEvent {}

class RefreshProducts extends ProductsEvent {}

// States
abstract class ProductsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProductsInitial extends ProductsState {}

class ProductsLoading extends ProductsState {}

class ProductsLoaded extends ProductsState {
  final List<ProductModel> products;

  ProductsLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

class ProductsError extends ProductsState {
  final String message;

  ProductsError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
@injectable
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final GetProductsUseCase _getProductsUseCase;

  ProductsBloc(this._getProductsUseCase) : super(ProductsInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<RefreshProducts>(_onRefreshProducts);
  }

  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductsState> emit,
  ) async {
    emit(ProductsLoading());
    
    final result = await _getProductsUseCase();
    
    result.when(
      success: (products) => emit(ProductsLoaded(products)),
      failure: (message, _) => emit(ProductsError(message)),
    );
  }

  Future<void> _onRefreshProducts(
    RefreshProducts event,
    Emitter<ProductsState> emit,
  ) async {
    // Keep showing current data while refreshing
    final currentState = state;
    
    final result = await _getProductsUseCase();
    
    result.when(
      success: (products) => emit(ProductsLoaded(products)),
      failure: (message, _) {
        // Keep old data if refresh fails
        if (currentState is ProductsLoaded) {
          emit(currentState);
        } else {
          emit(ProductsError(message));
        }
      },
    );
  }
}
```

### 9. Create UI Screen

**File:** `lib/features/products/presentation/screens/products_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../bloc/products_bloc.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductsBloc>()..add(LoadProducts()),
      child: const ProductsView(),
    );
  }
}

class ProductsView extends StatelessWidget {
  const ProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ProductsBloc>().add(RefreshProducts());
            },
          ),
        ],
      ),
      body: BlocBuilder<ProductsBloc, ProductsState>(
        builder: (context, state) {
          if (state is ProductsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProductsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProductsBloc>().add(LoadProducts());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is ProductsLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<ProductsBloc>().add(RefreshProducts());
              },
              child: ListView.builder(
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ListTile(
                    leading: Image.network(
                      product.thumbnail,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                    title: Text(product.title),
                    subtitle: Text('\$${product.price}'),
                    onTap: () {
                      // Navigate to product details
                    },
                  );
                },
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}
```

## Summary

After implementing the above:

1. Run code generation:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

2. The dependency injection will automatically wire everything together

3. You can use `getIt<ProductsBloc>()` to get instances anywhere in your app

4. The flow is:
   - UI (BLoC) → Use Case → Repository → Data Sources (API + Local DB)
   - Data flows back with proper error handling via `ApiResult`

## Testing

You can easily test each layer:

```dart
// Test repository
final mockApiService = MockApiService();
final mockLocalDataSource = MockProductLocalDataSource();
final repository = ProductRepositoryImpl(mockApiService, mockLocalDataSource);

// Test use case
final mockRepository = MockProductRepository();
final useCase = GetProductsUseCase(mockRepository);

// Test BLoC
final mockUseCase = MockGetProductsUseCase();
final bloc = ProductsBloc(mockUseCase);
```
