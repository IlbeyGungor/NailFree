import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => const CupertinoPage<void>(
          child: CupertinoPageScaffold(
            navigationBar: CupertinoNavigationBar(
              middle: Text('Starter'),
            ),
            child: Center(
              child: CupertinoActivityIndicator(),
            ),
          ),
        ),
      ),
    ],
  );
});
