import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// 场景分类 - 带图标的 Pill 按钮
class CategoryPills extends StatefulWidget {
  final bool isDarkMode;
  final int initialSelected;
  final Function(int)? onSelect;
  final List<Map<String, dynamic>> customPresets;
  final Function(int)? onSelectCustom;
  final VoidCallback? onSavePreset;
  final Function(int)? onDeleteCustom;
  
  const CategoryPills({
    super.key, 
    required this.isDarkMode,
    this.initialSelected = 0,
    this.onSelect,
    this.customPresets = const [],
    this.onSelectCustom,
    this.onSavePreset,
    this.onDeleteCustom,
  });

  @override
  State<CategoryPills> createState() => _CategoryPillsState();
}

class _CategoryPillsState extends State<CategoryPills> {
  late int _selected;
  bool _isCustomSelected = false;
  int _selectedCustomIndex = -1;
  
  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelected;
  }
  
  static const _items = [
    (Icons.self_improvement, '放松'),
    (Icons.spa_outlined, '冥想'),
    (Icons.bedtime_outlined, '助眠'),
    (Icons.center_focus_strong_outlined, '专注模式'),
    (Icons.menu_book_outlined, '学习'),
    (Icons.waves, '海洋'),
    (Icons.local_cafe_outlined, '咖啡馆'),
    (Icons.work_outline, '工作'),
  ];

  @override
  Widget build(BuildContext context) {
    final d = widget.isDarkMode;
    
    return Center(
      child: Wrap(
        spacing: AppTheme.s8,
        runSpacing: AppTheme.s8,
        alignment: WrapAlignment.center,
        children: [
          // 内置分类
          ...List.generate(_items.length, (i) {
            final item = _items[i];
            return _Pill(
              icon: item.$1,
              label: item.$2,
              selected: !_isCustomSelected && i == _selected,
              d: d,
              onTap: () {
                setState(() {
                  _selected = i;
                  _isCustomSelected = false;
                  _selectedCustomIndex = -1;
                });
                widget.onSelect?.call(i);
              },
            );
          }),
          
          // 自定义预设
          ...List.generate(widget.customPresets.length, (i) {
            final preset = widget.customPresets[i];
            final name = preset['name'] ?? '未命名';
            final isSelected = _isCustomSelected && i == _selectedCustomIndex;
            
            return _CustomPill(
              label: name,
              selected: isSelected,
              d: d,
              onTap: () {
                setState(() {
                  _isCustomSelected = true;
                  _selectedCustomIndex = i;
                  _selected = -1;
                });
                widget.onSelectCustom?.call(i);
              },
              onDelete: () => widget.onDeleteCustom?.call(i),
            );
          }),
          
          // 添加收藏按钮
          if (widget.onSavePreset != null)
            _AddButton(
              d: d,
              onTap: widget.onSavePreset!,
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool d;
  final VoidCallback onTap;
  const _Pill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.d,
    required this.onTap,
  });

  @override
  State<_Pill> createState() => _PillState();
}

class _PillState extends State<_Pill> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    final d = widget.d;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: sel 
              ? AppTheme.pillSelected(d) 
              : AppTheme.pillOutline(d).copyWith(
                  border: Border.all(
                    color: _hover 
                        ? AppTheme.text3(d) 
                        : AppTheme.cardBorder(d),
                    width: 1,
                  ),
                ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                size: 14,
                color: sel ? AppTheme.accent : AppTheme.icon(d),
              ),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12,
                  color: sel ? AppTheme.accent : AppTheme.text2(d),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 自定义预设标签
class _CustomPill extends StatefulWidget {
  final String label;
  final bool selected;
  final bool d;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  
  const _CustomPill({
    required this.label,
    required this.selected,
    required this.d,
    required this.onTap,
    this.onDelete,
  });

  @override
  State<_CustomPill> createState() => _CustomPillState();
}

class _CustomPillState extends State<_CustomPill> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    final d = widget.d;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: sel 
                  ? BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.red.shade200),
                    )
                  : BoxDecoration(
                      color: AppTheme.card(d),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _hover ? AppTheme.text3(d) : AppTheme.cardBorder(d),
                      ),
                    ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite,
                    size: 12,
                    color: sel ? Colors.red : Colors.red.shade300,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 12,
                      color: sel ? Colors.red.shade700 : AppTheme.text2(d),
                    ),
                  ),
                ],
              ),
            ),
            
            // 删除按钮（悬停时显示）
            if (_hover && widget.onDelete != null)
              Positioned(
                top: -6,
                right: -6,
                child: GestureDetector(
                  onTap: () {
                    widget.onDelete?.call();
                  },
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 添加收藏按钮
class _AddButton extends StatefulWidget {
  final bool d;
  final VoidCallback onTap;
  
  const _AddButton({required this.d, required this.onTap});

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _hover ? AppTheme.accent.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _hover ? AppTheme.accent : AppTheme.cardBorder(widget.d),
              style: BorderStyle.solid,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add,
                size: 14,
                color: _hover ? AppTheme.accent : AppTheme.icon(widget.d),
              ),
              const SizedBox(width: 4),
              Text(
                '收藏',
                style: TextStyle(
                  fontSize: 12,
                  color: _hover ? AppTheme.accent : AppTheme.text3(widget.d),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
