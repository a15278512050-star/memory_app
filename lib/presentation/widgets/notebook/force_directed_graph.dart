import 'dart:math';
import 'package:flutter/material.dart';
import 'package:memory_app/data/models/notebook_model.dart';

/// 力导向图布局算法
/// 模拟物理引力和斥力，实现自然的图谱布局
class ForceDirectedGraph {
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  
  // 物理参数
  final double repulsionForce;      // 斥力系数
  final double attractionForce;     // 引力系数
  final double centerForce;         // 中心引力系数
  final double damping;             // 阻尼系数（摩擦力）
  final double minDistance;         // 最小距离（防止除零）
  final double maxDistance;         // 最大距离（引力作用范围）
  final double nodeRadius;          // 节点半径
  
  // 节点位置和速度
  final Map<String, Offset> positions = {};
  final Map<String, Offset> velocities = {};
  
  ForceDirectedGraph({
    required this.nodes,
    required this.edges,
    this.repulsionForce = 5000.0,
    this.attractionForce = 0.05,
    this.centerForce = 0.01,
    this.damping = 0.9,
    this.minDistance = 30.0,
    this.maxDistance = 300.0,
    this.nodeRadius = 30.0,
  });
  
  /// 初始化节点位置（圆形分布）
  void initializePositions(Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = min(size.width, size.height) * 0.3;
    final angleStep = 2 * pi / max(nodes.length, 1);
    
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      final angle = i * angleStep - pi / 2;
      positions[node.id] = Offset(
        centerX + radius * cos(angle),
        centerY + radius * sin(angle),
      );
      velocities[node.id] = Offset.zero;
    }
  }
  
  /// 执行一次迭代计算
  void iterate() {
    // 计算斥力（节点间相互排斥）
    _calculateRepulsion();
    
    // 计算引力（连线节点相互吸引）
    _calculateAttraction();
    
    // 计算中心引力（防止节点飘出视野）
    _calculateCenterForce();
    
    // 更新位置和速度
    _updatePositions();
  }
  
  /// 计算节点间斥力
  void _calculateRepulsion() {
    for (var i = 0; i < nodes.length; i++) {
      for (var j = i + 1; j < nodes.length; j++) {
        final nodeA = nodes[i];
        final nodeB = nodes[j];
        final posA = positions[nodeA.id]!;
        final posB = positions[nodeB.id]!;
        
        final delta = posA - posB;
        final distance = max(delta.distance, minDistance);
        
        // 斥力与距离平方成反比
        final force = repulsionForce / (distance * distance);
        final direction = delta / distance;
        
        final forceVector = direction * force;
        velocities[nodeA.id] = velocities[nodeA.id]! + forceVector;
        velocities[nodeB.id] = velocities[nodeB.id]! - forceVector;
      }
    }
  }
  
  /// 计算连线引力
  void _calculateAttraction() {
    for (final edge in edges) {
      final sourcePos = positions[edge.sourceId];
      final targetPos = positions[edge.targetId];
      if (sourcePos == null || targetPos == null) continue;
      
      final delta = targetPos - sourcePos;
      final distance = delta.distance;
      
      // 引力与距离成正比（弹簧模型）
      final force = attractionForce * (distance - nodeRadius * 3);
      final direction = delta / max(distance, minDistance);
      
      final forceVector = direction * force;
      velocities[edge.sourceId] = velocities[edge.sourceId]! + forceVector;
      velocities[edge.targetId] = velocities[edge.targetId]! - forceVector;
    }
  }
  
  /// 计算中心引力
  void _calculateCenterForce() {
    // 计算当前中心点
    if (positions.isEmpty) return;
    
    double sumX = 0, sumY = 0;
    for (final pos in positions.values) {
      sumX += pos.dx;
      sumY += pos.dy;
    }
    final centerX = sumX / positions.length;
    final centerY = sumY / positions.length;
    
    for (final node in nodes) {
      final pos = positions[node.id]!;
      final delta = Offset(centerX - pos.dx, centerY - pos.dy);
      final force = delta * centerForce;
      velocities[node.id] = velocities[node.id]! + force;
    }
  }
  
  /// 更新节点位置
  void _updatePositions() {
    for (final node in nodes) {
      // 应用阻尼
      velocities[node.id] = velocities[node.id]! * damping;
      
      // 限制最大速度
      final velocity = velocities[node.id]!;
      final speed = velocity.distance;
      if (speed > 10.0) {
        velocities[node.id] = velocity / speed * 10.0;
      }
      
      // 更新位置
      positions[node.id] = positions[node.id]! + velocities[node.id]!;
    }
  }
  
  /// 运行模拟直到稳定
  void simulate({int maxIterations = 300, double threshold = 0.1}) {
    for (var i = 0; i < maxIterations; i++) {
      iterate();
      
      // 检查是否稳定
      double totalVelocity = 0;
      for (final velocity in velocities.values) {
        totalVelocity += velocity.distance;
      }
      if (totalVelocity / nodes.length < threshold) {
        break;
      }
    }
  }
  
  /// 移动节点到指定位置（用户拖拽）
  void moveNode(String nodeId, Offset newPosition) {
    positions[nodeId] = newPosition;
    velocities[nodeId] = Offset.zero;
  }
  
  /// 获取节点的当前位置
  Offset? getPosition(String nodeId) {
    return positions[nodeId];
  }
  
  /// 检查系统是否稳定
  bool isStable({double threshold = 0.5}) {
    double totalVelocity = 0;
    for (final velocity in velocities.values) {
      totalVelocity += velocity.distance;
    }
    return totalVelocity / nodes.length < threshold;
  }
}

/// 可交互的节点信息
class InteractiveNode {
  final GraphNode node;
  Offset position;
  bool isDragging;
  bool isHovered;
  
  InteractiveNode({
    required this.node,
    required this.position,
    this.isDragging = false,
    this.isHovered = false,
  });
}
