import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/notebook_model.dart';
import 'package:memory_app/data/repositories/notebook_repository.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';
import 'package:memory_app/presentation/widgets/notebook/force_directed_graph.dart';

/// 知识图谱页面（Obsidian风格）
/// 使用力导向图布局，支持拖拽和缩放
class KnowledgeGraphScreen extends StatefulWidget {
  final String? notebookId;

  const KnowledgeGraphScreen({
    super.key,
    this.notebookId,
  });

  @override
  State<KnowledgeGraphScreen> createState() => _KnowledgeGraphScreenState();
}

class _KnowledgeGraphScreenState extends State<KnowledgeGraphScreen>
    with TickerProviderStateMixin {
  final NotebookRepository _repository = NotebookRepository();
  GraphData _graphData = GraphData(nodes: [], edges: []);
  bool _isLoading = true;
  
  // 力导向图引擎
  ForceDirectedGraph? _graphEngine;
  
  // 视图控制
  double _scale = 1.0;
  Offset _offset = Offset.zero;
  
  // 拖拽状态
  String? _draggedNodeId;
  Offset? _dragStartPosition;
  
  // 动画
  late AnimationController _simulationController;
  
  @override
  void initState() {
    super.initState();
    _simulationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_onSimulationTick);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _graphData = await _repository.getGraphData(notebookId: widget.notebookId);
    
    if (_graphData.nodes.isNotEmpty) {
      // 初始化力导向图
      _graphEngine = ForceDirectedGraph(
        nodes: _graphData.nodes,
        edges: _graphData.edges,
        repulsionForce: 8000.0,
        attractionForce: 0.03,
        centerForce: 0.005,
        damping: 0.92,
      );
      
      // 延迟初始化位置，等待布局
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final size = MediaQuery.of(context).size;
          _graphEngine!.initializePositions(Size(size.width, size.height - 200));
          _graphEngine!.simulate(maxIterations: 200);
          setState(() {});
        }
      });
    }
    
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _simulationController.dispose();
    super.dispose();
  }

  void _onSimulationTick() {
    if (_graphEngine != null && _draggedNodeId == null) {
      _graphEngine!.iterate();
      setState(() {});
    }
  }

  void _startSimulation() {
    _simulationController.repeat();
  }

  void _stopSimulation() {
    _simulationController.stop();
  }

  void _resetView() {
    setState(() {
      _scale = 1.0;
      _offset = Offset.zero;
      if (_graphEngine != null) {
        final size = MediaQuery.of(context).size;
        _graphEngine!.initializePositions(Size(size.width, size.height - 200));
        _graphEngine!.simulate(maxIterations: 100);
      }
    });
  }

  void _zoomIn() {
    setState(() {
      _scale = (_scale * 1.2).clamp(0.5, 3.0);
    });
  }

  void _zoomOut() {
    setState(() {
      _scale = (_scale / 1.2).clamp(0.5, 3.0);
    });
  }

  void _onNodeTap(String nodeId) {
    context.push('/note/$nodeId');
  }

  void _onNodeDragStart(String nodeId, Offset position) {
    setState(() {
      _draggedNodeId = nodeId;
      _dragStartPosition = position;
    });
    _startSimulation();
  }

  void _onNodeDragUpdate(Offset delta) {
    if (_draggedNodeId != null && _graphEngine != null) {
      final currentPos = _graphEngine!.getPosition(_draggedNodeId!);
      if (currentPos != null) {
        _graphEngine!.moveNode(_draggedNodeId!, currentPos + delta / _scale);
      }
    }
  }

  void _onNodeDragEnd() {
    setState(() {
      _draggedNodeId = null;
      _dragStartPosition = null;
    });
    // 继续模拟一段时间让系统稳定
    Future.delayed(const Duration(seconds: 2), () {
      if (_draggedNodeId == null && mounted) {
        _stopSimulation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarBackground(
        starCount: 30,
        child: SafeArea(
          child: Column(
            children: [
              // 顶部导航
              _buildAppBar(),

              // 图谱区域
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.amberWarmth,
                        ),
                      )
                    : _graphData.nodes.isEmpty
                        ? _buildEmptyState()
                        : _buildGraph(),
              ),

              // 底部控制栏
              if (_graphData.nodes.isNotEmpty) _buildControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '知识图谱',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${_graphData.nodes.length} 个节点 · ${_graphData.edges.length} 个连接',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _resetView,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppColors.oceanGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.center_focus_strong,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_tree,
            size: 80,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: 24),
          Text(
            '知识图谱为空',
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '创建笔记并添加链接来构建知识网络',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGraph() {
    return GestureDetector(
      onPanUpdate: (details) {
        if (_draggedNodeId == null) {
          // 平移整个图谱
          setState(() {
            _offset += details.delta;
          });
        } else {
          // 拖拽节点
          _onNodeDragUpdate(details.delta);
        }
      },
      onPanEnd: (_) {
        if (_draggedNodeId != null) {
          _onNodeDragEnd();
        }
      },
      child: Container(
        color: Colors.transparent,
        child: CustomPaint(
          size: Size.infinite,
          painter: _GraphPainter(
            graphEngine: _graphEngine!,
            graphData: _graphData,
            scale: _scale,
            offset: _offset,
            draggedNodeId: _draggedNodeId,
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.darkSurface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // 缩小
          _buildControlButton(
            icon: Icons.remove,
            onTap: _zoomOut,
          ),
          
          // 缩放比例
          Text(
            '${(_scale * 100).toInt()}%',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          
          // 放大
          _buildControlButton(
            icon: Icons.add,
            onTap: _zoomIn,
          ),
          
          // 分隔线
          Container(
            width: 1,
            height: 24,
            color: AppColors.glassBorder,
          ),
          
          // 播放/暂停模拟
          _buildControlButton(
            icon: _simulationController.isAnimating
                ? Icons.pause
                : Icons.play_arrow,
            onTap: () {
              if (_simulationController.isAnimating) {
                _stopSimulation();
              } else {
                _startSimulation();
              }
            },
          ),
          
          // 重置
          _buildControlButton(
            icon: Icons.refresh,
            onTap: _resetView,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }
}

/// 知识图谱绘制器
class _GraphPainter extends CustomPainter {
  final ForceDirectedGraph graphEngine;
  final GraphData graphData;
  final double scale;
  final Offset offset;
  final String? draggedNodeId;

  _GraphPainter({
    required this.graphEngine,
    required this.graphData,
    required this.scale,
    required this.offset,
    this.draggedNodeId,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    
    // 应用缩放和平移
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);
    
    // 绘制连线
    for (final edge in graphData.edges) {
      _drawEdge(canvas, edge);
    }
    
    // 绘制节点
    for (final node in graphData.nodes) {
      _drawNode(canvas, node);
    }
    
    canvas.restore();
  }

  void _drawEdge(Canvas canvas, GraphEdge edge) {
    final sourcePos = graphEngine.getPosition(edge.sourceId);
    final targetPos = graphEngine.getPosition(edge.targetId);
    if (sourcePos == null || targetPos == null) return;
    
    // 绘制连线
    final paint = Paint()
      ..color = AppColors.textTertiary.withValues(alpha: 0.4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(sourcePos, targetPos, paint);
    
    // 绘制方向箭头
    final angle = (targetPos - sourcePos).direction;
    final arrowLength = 12.0;
    const arrowAngle = pi / 6;
    
    // 计算箭头起点（距离目标节点边缘）
    final nodeRadius = 24.0;
    final arrowStart = targetPos - Offset(
      cos(angle) * nodeRadius,
      sin(angle) * nodeRadius,
    );
    
    final arrowPoint1 = arrowStart - Offset(
      arrowLength * cos(angle - arrowAngle),
      arrowLength * sin(angle - arrowAngle),
    );
    final arrowPoint2 = arrowStart - Offset(
      arrowLength * cos(angle + arrowAngle),
      arrowLength * sin(angle + arrowAngle),
    );
    
    final arrowPath = Path()
      ..moveTo(arrowStart.dx, arrowStart.dy)
      ..lineTo(arrowPoint1.dx, arrowPoint1.dy)
      ..moveTo(arrowStart.dx, arrowStart.dy)
      ..lineTo(arrowPoint2.dx, arrowPoint2.dy);
    
    canvas.drawPath(arrowPath, paint);
  }

  void _drawNode(Canvas canvas, GraphNode node) {
    final position = graphEngine.getPosition(node.id);
    if (position == null) return;
    
    final isDragging = node.id == draggedNodeId;
    final colors = [
      AppColors.starryPurple,
      AppColors.amberWarmth,
      AppColors.deepOcean,
      AppColors.forestGreen,
      AppColors.rosePink,
    ];
    final color = colors[node.colorIndex % colors.length];
    final nodeRadius = isDragging ? 28.0 : 24.0;
    
    // 绘制发光效果
    final glowPaint = Paint()
      ..color = color.withValues(alpha: isDragging ? 0.5 : 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(position, nodeRadius + 8, glowPaint);
    
    // 绘制节点圆形
    final nodePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(position, nodeRadius, nodePaint);
    
    // 绘制边框
    final borderPaint = Paint()
      ..color = isDragging ? Colors.white : Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = isDragging ? 3 : 2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(position, nodeRadius, borderPaint);
    
    // 绘制标题（限制长度）
    final displayTitle = node.title.length > 8
        ? '${node.title.substring(0, 8)}...'
        : node.title;
    
    final textPainter = TextPainter(
      text: TextSpan(
        text: displayTitle,
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 2,
              offset: const Offset(1, 1),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      position - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) {
    return oldDelegate.scale != scale ||
        oldDelegate.offset != offset ||
        oldDelegate.draggedNodeId != draggedNodeId;
  }
}
