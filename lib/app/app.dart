import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/injection.dart';
import '../features/products/presentation/bloc/product_bloc.dart';
import 'routes/app_routes.dart';

class App extends StatelessWidget {
  App({super.key});

  final _appRoutes = AppRoutes();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductBloc>(
          create: (context) => getIt<ProductBloc>(),
        ),
      ],
      child: MaterialApp.router(
        title: 'My Flutter App',
        theme: ThemeData(primarySwatch: Colors.blue),
        routerConfig: _appRoutes.router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
