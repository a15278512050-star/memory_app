import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/collection_model.dart';
import 'package:memory_app/data/repositories/collection_repository.dart';
import 'package:memory_app/presentation/widgets/collection/background_color_picker.dart';
import 'package:memory_app/presentation/widgets/collection/thought_input.dart';
import 'package:memory_app/presentation/widgets/collection/page_thumbnail_bar.dart';

/// 收藏项目详情页
/// 多页内容管理，支持背景色切换
class CollectionItemDetailScreen extends StatefulWidget {
  final String itemId;

  const CollectionItemDetailScreen({
    super.key,
    required this.itemId,
  });

  @override
  State<CollectionItemDetailScreen> createState() =>
      _CollectionItemDetailScreenState();
}

class _CollectionItemDetailScreenState
    extends State<CollectionItemDetailScreen> {
  final CollectionRepository _repository = CollectionRepository();
  final ImagePicker _picker = ImagePicker();

  CollectionItem? _item;
  List<CollectionItemPage> _pages = [];
  int _currentPageIndex = 0;
  bool _isLoading = true;
  bool _isSaving = false;

  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    _item = await _repository.getItemById(widget.itemId);
    if (_item != null) {
      _pages = await _repository.getItemPages(widget.itemId);
      if (_pages.isEmpty) {
        // 如果没有页面，创建一个默认页面并保存
        final initialPage = CollectionItemPage.create(
          itemId: widget.itemId,
          pageIndex: 0,
        );
        await _repository.addPage(initialPage);
        _pages = [initialPage];
      }
    }

    setState(() => _isLoading = false);
  }

  Future<void> _savePage() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final currentPage = _pages[_currentPageIndex];
    await _repository.updatePage(currentPage);

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已保存'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPageIndex = index;
    });
  }

  void _onColorSelected(int colorIndex) {
    setState(() {
      _pages[_currentPageIndex] = _pages[_currentPageIndex].copyWith(
        backgroundColorIndex: colorIndex,
      );
    });
    _savePage();
  }

  void _onThoughtChanged(String thought) {
    setState(() {
      _pages[_currentPageIndex] = _pages[_currentPageIndex].copyWith(
        thought: thought,
      );
    });
  }

  void _addPage() {
    final newPage = CollectionItemPage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      itemId: widget.itemId,
      pageIndex: _pages.length,
      backgroundColorIndex: 0,
    );

    setState(() {
      _pages.add(newPage);
    });

    _repository.addPage(newPage);

    // 跳转到新页面
    Future.delayed(const Duration(milliseconds: 100), () {
      _pageController.animateToPage(
        _pages.length - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  void _deletePage() {
    if (_pages.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('至少保留一页')),
      );
      return;
    }

    final pageToDelete = _pages[_currentPageIndex];
    _repository.deletePage(pageToDelete.id);

    setState(() {
      _pages.removeAt(_currentPageIndex);
      // 重新排序页码
      for (int i = 0; i < _pages.length; i++) {
        _pages[i] = _pages[i].copyWith(pageIndex: i);
      }
    });

    // 调整当前页索引
    if (_currentPageIndex >= _pages.length) {
      _currentPageIndex = _pages.length - 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.deepOcean),
            )
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        // 顶部导航栏
        _buildAppBar(),

        // 页面内容区域
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return _buildPageContent(_pages[index]);
            },
          ),
        ),

        // 背景色选择器
        BackgroundColorPicker(
          selectedIndex: _pages[_currentPageIndex].backgroundColorIndex,
          onColorSelected: _onColorSelected,
        ),

        // 想法输入
        ThoughtInput(
          initialThought: _pages[_currentPageIndex].thought,
          onThoughtChanged: _onThoughtChanged,
          onSave: _savePage,
        ),

        // 页面缩略图导航
        PageThumbnailBar(
          pages: _pages,
          currentIndex: _currentPageIndex,
          onPageSelected: (index) {
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          onAddPage: _addPage,
          onDeletePage: _deletePage,
        ),
      ],
    );
  }

  Widget _buildAppBar() {
    return SafeArea(
      child: Container(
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
            // 返回按钮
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

            // 标题和页码
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _item?.title ?? '收藏详情',
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '第 ${_currentPageIndex + 1} / ${_pages.length} 页',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // 保存按钮
            if (_isSaving)
              const SizedBox(
                width: 40,
                height: 40,
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.deepOcean,
                    ),
                  ),
                ),
              )
            else
              IconButton(
                onPressed: _savePage,
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.deepOcean.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.save,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(CollectionItemPage page) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: BackgroundColorPicker.getBackgroundGradient(
          page.backgroundColorIndex,
        ),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // 背景装饰
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // 内容区域
            Center(
              child: _buildContentByType(page),
            ),

            // 编辑按钮
            Positioned(
              top: 16,
              right: 16,
              child: _buildEditButton(),
            ),

            // 想法提示
            if (page.thought != null && page.thought!.isNotEmpty)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    page.thought!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white70,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditButton() {
    return GestureDetector(
      onTap: _showEditMenu,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.deepOcean.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepOcean.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.edit,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              '编辑',
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.darkSurface.withValues(alpha: 0.95),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
          border: const Border(
            top: BorderSide(
              color: AppColors.glassBorder,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 拖动指示器
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.glassWhite.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // 标题
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '编辑内容',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              // 编辑文字
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.starryPurple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.text_fields,
                    color: AppColors.starryPurple,
                  ),
                ),
                title: Text(
                  '编辑文字',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '添加或修改页面文字内容',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showTextEditor();
                },
              ),

              // 添加图片
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.deepOcean.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.image,
                    color: AppColors.deepOcean,
                  ),
                ),
                title: Text(
                  '添加图片',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '从相册选择图片',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _addImage();
                },
              ),

              // 添加视频
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.forestGreen.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.videocam,
                    color: AppColors.forestGreen,
                  ),
                ),
                title: Text(
                  '添加视频',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '从相册选择视频',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _addVideo();
                },
              ),

              // 清除内容
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
                title: Text(
                  '清除内容',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: Colors.red,
                  ),
                ),
                subtitle: Text(
                  '删除当前页面的所有内容',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _clearContent();
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showTextEditor() {
    final currentPage = _pages[_currentPageIndex];
    final textController = TextEditingController(text: currentPage.content);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '编辑文字',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        content: TextField(
          controller: textController,
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textPrimary,
          ),
          maxLines: 5,
          decoration: InputDecoration(
            hintText: '输入文字内容...',
            hintStyle: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textDisabled,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.glassBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.glassBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.deepOcean),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '取消',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _pages[_currentPageIndex] = _pages[_currentPageIndex].copyWith(
                  content: textController.text,
                  imagePath: null,
                  videoPath: null,
                );
              });
              Navigator.pop(context);
              _savePage();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepOcean,
              foregroundColor: Colors.white,
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  Future<void> _addImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 1200,
        imageQuality: 70,
      );

      if (image != null) {
        String imagePath = image.path;
        
        // Web平台：将图片转换为base64
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          final base64String = base64Encode(bytes);
          imagePath = 'data:image/jpeg;base64,$base64String';
        }
        
        setState(() {
          _pages[_currentPageIndex] = _pages[_currentPageIndex].copyWith(
            imagePath: imagePath,
            videoPath: null,
            content: null,
          );
        });
        _savePage();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('图片已添加')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('添加图片失败: $e')),
        );
      }
    }
  }

  Future<void> _addVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
      );

      if (video != null) {
        setState(() {
          _pages[_currentPageIndex] = _pages[_currentPageIndex].copyWith(
            videoPath: video.path,
            imagePath: null,
            content: null,
          );
        });
        _savePage();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('视频已添加')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('添加视频失败: $e')),
        );
      }
    }
  }

  void _clearContent() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '确认清除',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          '确定要清除当前页面的所有内容吗？',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '取消',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _pages[_currentPageIndex] = _pages[_currentPageIndex].copyWith(
                  content: null,
                  imagePath: null,
                  videoPath: null,
                );
              });
              Navigator.pop(context);
              _savePage();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('清除'),
          ),
        ],
      ),
    );
  }

  Widget _buildContentByType(CollectionItemPage page) {
    // 图片内容
    if (page.imagePath != null && page.imagePath!.isNotEmpty) {
      // Base64图片
      if (page.imagePath!.startsWith('data:image')) {
        return Image.memory(
          base64Decode(page.imagePath!.split(',')[1]),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildEmptyState('图片加载失败'),
        );
      }
      // 网络图片或blob URL
      else if (page.imagePath!.startsWith('http') || page.imagePath!.startsWith('blob:')) {
        return Image.network(
          page.imagePath!,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('Image load error: $error');
            debugPrint('Image path: ${page.imagePath}');
            return _buildEmptyState('图片加载失败');
          },
        );
      } else {
        // 移动端本地文件
        return Image.file(
          File(page.imagePath!),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildEmptyState('图片加载失败'),
        );
      }
    }

    // 视频内容
    if (page.videoPath != null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.videocam,
            size: 64,
            color: Colors.white54,
          ),
          const SizedBox(height: 16),
          Text(
            '视频内容',
            style: AppTextStyles.bodyLarge.copyWith(
              color: Colors.white54,
            ),
          ),
        ],
      );
    }

    // 文字内容
    if (page.content != null && page.content!.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          page.content!,
          style: AppTextStyles.headlineMedium.copyWith(
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    // 空状态
    return _buildEmptyState('点击编辑添加内容');
  }

  Widget _buildEmptyState(String message) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.edit_note,
          size: 64,
          color: Colors.white.withValues(alpha: 0.3),
        ),
        const SizedBox(height: 16),
        Text(
          message,
          style: AppTextStyles.bodyLarge.copyWith(
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}
