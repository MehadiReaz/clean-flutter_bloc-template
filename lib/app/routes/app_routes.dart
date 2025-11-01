import 'package:go_router/go_router.dart';

import '../../features/products/presentation/pages/products_page.dart';
import 'route_path.dart';

class AppRoutes {
  final GoRouter router = GoRouter(
    initialLocation: RoutePath.products,
    routes: [
      GoRoute(
        path: RoutePath.products,
        builder: (context, state) => const ProductsPage(),
      ),
    ],
  );
}