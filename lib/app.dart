import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_boilerplate/core/di/injection.dart';
import 'package:flutter_boilerplate/core/network/auth_event_bus.dart';
import 'package:flutter_boilerplate/core/network/token_storage.dart';
import 'package:flutter_boilerplate/core/theme/app_theme.dart';
import 'package:flutter_boilerplate/core/utils/constants.dart';
import 'package:flutter_boilerplate/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_boilerplate/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_boilerplate/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_boilerplate/features/home/presentation/pages/home_page.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          return BlocProvider(
            create: (_) => locator<AuthBloc>(),
            child: const LoginPage(),
          );
        },
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) {
          return BlocProvider(
            create: (_) => locator<HomeBloc>(),
            child: const HomePage(),
          );
        },
      ),
    ],
  );

  StreamSubscription<AuthEvent>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = locator<AuthEventBus>().stream.listen((event) async {
      if (event is UnauthorizedEvent) {
        await _handleUnauthorized();
      }
    });
  }

  Future<void> _handleUnauthorized() async {
    await locator<TokenStorage>().clear();
    if (!mounted) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _router.go('/');
      _scaffoldMessengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Session expired. Please sign in again.')),
      );
    });
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      scaffoldMessengerKey: _scaffoldMessengerKey,
      title: AppConstants.appName,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
