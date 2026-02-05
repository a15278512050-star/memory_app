import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/presentation/screens/home/home_screen.dart';
import 'package:memory_app/presentation/screens/timeline/timeline_screen.dart';
import 'package:memory_app/presentation/screens/timeline/memory_detail_screen.dart';
import 'package:memory_app/presentation/screens/timeline/memory_edit_screen.dart';
import 'package:memory_app/presentation/screens/collection/collection_screen.dart';
import 'package:memory_app/presentation/screens/collection/collection_detail_screen.dart';
import 'package:memory_app/presentation/screens/collection/collection_item_detail_screen.dart';
import 'package:memory_app/presentation/screens/collection/collection_item_new_screen.dart';
import 'package:memory_app/presentation/screens/notebook/notebook_screen.dart';
import 'package:memory_app/presentation/screens/notebook/notebook_detail_screen.dart';
import 'package:memory_app/presentation/screens/notebook/note_edit_screen.dart';
import 'package:memory_app/presentation/screens/notebook/knowledge_graph_screen.dart';

/// App路由配置
class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  /// 路由配置
  static GoRouter get router {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      debugLogDiagnostics: true,
      routes: [
        // 首页
        GoRoute(
          path: '/',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),

        // 前尘拾忆 - 时间线
        GoRoute(
          path: '/timeline',
          name: 'timeline',
          builder: (context, state) => const TimelineScreen(),
        ),

        // 编辑回忆 - 必须放在详情路由之前，避免被/:id匹配
        GoRoute(
          path: '/memory/edit',
          name: 'memory_edit',
          builder: (context, state) {
            final id = state.uri.queryParameters['id'];
            return MemoryEditScreen(memoryId: id);
          },
        ),

        // 回忆详情
        GoRoute(
          path: '/memory/:id',
          name: 'memory_detail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return MemoryDetailScreen(memoryId: id);
          },
        ),

        // 镜花缘忆 - 收藏
        GoRoute(
          path: '/collections',
          name: 'collections',
          builder: (context, state) => const CollectionScreen(),
        ),

        // 新建收藏项目 - 必须放在 /collection/item/:itemId 之前
        GoRoute(
          path: '/collection/item/new',
          name: 'collection_item_new',
          builder: (context, state) {
            final collectionId = state.uri.queryParameters['collectionId'];
            return CollectionItemNewScreen(collectionId: collectionId);
          },
        ),

        // 收藏项目详情（多页内容）- 必须放在 /collection/:id 之前
        GoRoute(
          path: '/collection/item/:itemId',
          name: 'collection_item_detail',
          builder: (context, state) {
            final itemId = state.pathParameters['itemId']!;
            return CollectionItemDetailScreen(itemId: itemId);
          },
        ),

        // 收藏详情
        GoRoute(
          path: '/collection/:id',
          name: 'collection_detail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return CollectionDetailScreen(collectionId: id);
          },
        ),

        // 悟道随笔 - 笔记本
        GoRoute(
          path: '/notebooks',
          name: 'notebooks',
          builder: (context, state) => const NotebookScreen(),
        ),

        // 知识图谱（必须在 /notebook/:id 之前定义）
        GoRoute(
          path: '/notebook/graph',
          name: 'knowledge_graph',
          builder: (context, state) {
            final notebookId = state.uri.queryParameters['notebookId'];
            return KnowledgeGraphScreen(notebookId: notebookId);
          },
        ),

        // 笔记本详情
        GoRoute(
          path: '/notebook/:id',
          name: 'notebook_detail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return NotebookDetailScreen(notebookId: id);
          },
        ),

        // 编辑笔记
        GoRoute(
          path: '/note/edit',
          name: 'note_edit',
          builder: (context, state) {
            final noteId = state.uri.queryParameters['noteId'];
            final notebookId = state.uri.queryParameters['notebookId'];
            return NoteEditScreen(
              noteId: noteId,
              notebookId: notebookId,
            );
          },
        ),

        // 笔记详情/编辑（通过路径参数）
        GoRoute(
          path: '/note/:id',
          name: 'note_detail',
          builder: (context, state) {
            final noteId = state.pathParameters['id']!;
            return NoteEditScreen(noteId: noteId);
          },
        ),
      ],

      // 错误页面
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                '页面未找到',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                state.error?.toString() ?? '未知错误',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('返回首页'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 路由路径常量
class RoutePaths {
  RoutePaths._();

  static const String home = '/';
  static const String timeline = '/timeline';
  static const String memoryDetail = '/memory/:id';
  static const String memoryEdit = '/memory/edit';
  static const String collections = '/collections';
  static const String collectionDetail = '/collection/:id';
  static const String notebooks = '/notebooks';
  static const String notebookDetail = '/notebook/:id';
  static const String noteEdit = '/note/edit';
}
