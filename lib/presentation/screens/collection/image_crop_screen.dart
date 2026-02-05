import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';

/// 图片裁剪页面
/// 支持非标准比例图片的裁剪选区
class ImageCropScreen extends StatefulWidget {
  final Uint8List imageBytes;
  final double aspectRatio;

  const ImageCropScreen({
    super.key,
    required this.imageBytes,
    this.aspectRatio = 9 / 16, // 默认手机壁纸比例
  });

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  final TransformationController _transformationController =
      TransformationController();
  double _scale = 1.0;
  bool _isProcessing = false;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _resetTransform() {
    _transformationController.value = Matrix4.identity();
    setState(() => _scale = 1.0);
  }

  void _zoomIn() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final newScale = (currentScale * 1.2).clamp(0.5, 4.0);
    _updateScale(newScale);
  }

  void _zoomOut() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final newScale = (currentScale / 1.2).clamp(0.5, 4.0);
    _updateScale(newScale);
  }

  void _updateScale(double newScale) {
    final current = _transformationController.value;
    final centerX = current.getTranslation().x;
    final centerY = current.getTranslation().y;

    // ignore: deprecated_member_use
    _transformationController.value = Matrix4.identity()
      // ignore: deprecated_member_use
      ..translate(centerX, centerY)
      // ignore: deprecated_member_use
      ..scale(newScale);

    setState(() => _scale = newScale);
  }

  Future<void> _confirmCrop() async {
    setState(() => _isProcessing = true);

    // 模拟裁剪处理
    await Future.delayed(const Duration(milliseconds: 500));

    // 返回裁剪后的图片数据（实际实现需要真正的裁剪逻辑）
    if (mounted) {
      Navigator.pop(context, widget.imageBytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // 顶部工具栏
            _buildAppBar(),

            // 裁剪区域
            Expanded(
              child: _buildCropArea(),
            ),

            // 底部控制栏
            _buildControlBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.8),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          // 取消按钮
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '取消',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),

          const Spacer(),

          // 标题
          Text(
            '裁剪图片',
            style: AppTextStyles.headlineSmall.copyWith(
              color: Colors.white,
            ),
          ),

          const Spacer(),

          // 确认按钮
          _isProcessing
              ? const SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.deepOcean,
                      ),
                    ),
                  ),
                )
              : TextButton(
                  onPressed: _confirmCrop,
                  child: Text(
                    '完成',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.deepOcean,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildCropArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        // 计算裁剪框尺寸
        double cropWidth, cropHeight;
        if (screenWidth / screenHeight > widget.aspectRatio) {
          cropHeight = screenHeight * 0.8;
          cropWidth = cropHeight * widget.aspectRatio;
        } else {
          cropWidth = screenWidth * 0.9;
          cropHeight = cropWidth / widget.aspectRatio;
        }

        return Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 暗色遮罩层
              Container(
                width: screenWidth,
                height: screenHeight,
                color: Colors.black.withValues(alpha: 0.7),
              ),

              // 裁剪框（透明区域）
              ClipPath(
                clipper: _CropClipper(
                  cropWidth: cropWidth,
                  cropHeight: cropHeight,
                ),
                child: Container(
                  width: screenWidth,
                  height: screenHeight,
                  color: Colors.transparent,
                ),
              ),

              // 可交互的图片层
              SizedBox(
                width: cropWidth,
                height: cropHeight,
                child: ClipRect(
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    minScale: 0.5,
                    maxScale: 4.0,
                    boundaryMargin: const EdgeInsets.all(100),
                    child: Image.memory(
                      widget.imageBytes,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              // 裁剪框边框
              Container(
                width: cropWidth,
                height: cropHeight,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: Stack(
                  children: [
                    // 网格线
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                right: BorderSide(
                                  color: Colors.white54,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                right: BorderSide(
                                  color: Colors.white54,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Expanded(child: SizedBox()),
                      ],
                    ),
                    Column(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.white54,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.white54,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Expanded(child: SizedBox()),
                      ],
                    ),
                  ],
                ),
              ),

              // 角落标记
              _buildCornerMarkers(cropWidth, cropHeight),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCornerMarkers(double width, double height) {
    const cornerSize = 20.0;
    const cornerThickness = 3.0;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          // 左上角
          Positioned(
            left: 0,
            top: 0,
            child: _buildCorner(
              isTop: true,
              isLeft: true,
              size: cornerSize,
              thickness: cornerThickness,
            ),
          ),
          // 右上角
          Positioned(
            right: 0,
            top: 0,
            child: _buildCorner(
              isTop: true,
              isLeft: false,
              size: cornerSize,
              thickness: cornerThickness,
            ),
          ),
          // 左下角
          Positioned(
            left: 0,
            bottom: 0,
            child: _buildCorner(
              isTop: false,
              isLeft: true,
              size: cornerSize,
              thickness: cornerThickness,
            ),
          ),
          // 右下角
          Positioned(
            right: 0,
            bottom: 0,
            child: _buildCorner(
              isTop: false,
              isLeft: false,
              size: cornerSize,
              thickness: cornerThickness,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner({
    required bool isTop,
    required bool isLeft,
    required double size,
    required double thickness,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: Column(
        mainAxisAlignment:
            isTop ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          Container(
            width: isLeft ? size : thickness,
            height: thickness,
            color: AppColors.deepOcean,
          ),
          Container(
            width: thickness,
            height: size - thickness,
            color: AppColors.deepOcean,
          ),
        ],
      ),
    );
  }

  Widget _buildControlBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withValues(alpha: 0.8),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // 重置按钮
            _buildControlButton(
              icon: Icons.refresh,
              label: '重置',
              onTap: _resetTransform,
            ),

            // 缩小按钮
            _buildControlButton(
              icon: Icons.zoom_out,
              label: '缩小',
              onTap: _zoomOut,
            ),

            // 缩放比例显示
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${(_scale * 100).toInt()}%',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                ),
              ),
            ),

            // 放大按钮
            _buildControlButton(
              icon: Icons.zoom_in,
              label: '放大',
              onTap: _zoomIn,
            ),

            // 旋转按钮
            _buildControlButton(
              icon: Icons.rotate_right,
              label: '旋转',
              onTap: () {
                // TODO: 实现旋转功能
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

/// 裁剪区域裁剪器
class _CropClipper extends CustomClipper<Path> {
  final double cropWidth;
  final double cropHeight;

  _CropClipper({
    required this.cropWidth,
    required this.cropHeight,
  });

  @override
  Path getClip(Size size) {
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    path.addRect(
      Rect.fromCenter(
        center: Offset(centerX, centerY),
        width: cropWidth,
        height: cropHeight,
      ),
    );

    return path..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => true;
}
