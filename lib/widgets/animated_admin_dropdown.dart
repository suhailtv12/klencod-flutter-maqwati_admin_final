import 'package:flutter/material.dart';
import '../theme/admin_theme.dart';

/// قائمة منسدلة احترافية بأنميشن انسيابي للوحة تحكم الويب
class AnimatedAdminDropdown<T> extends StatefulWidget {
  final String label;
  final String hint;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onChanged;

  const AnimatedAdminDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  @override
  State<AnimatedAdminDropdown<T>> createState() =>
      _AnimatedAdminDropdownState<T>();
}

class _AnimatedAdminDropdownState<T> extends State<AnimatedAdminDropdown<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _open = !_open;
      if (_open) {
        _ctrl.forward();
      } else {
        _ctrl.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(widget.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AdminColors.deepForest)),
          const SizedBox(height: 5),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _open ? AdminColors.emerald : AdminColors.border,
              width: _open ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: _toggle,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.value != null ? widget.itemLabel(widget.value as T) : widget.hint,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: widget.value != null ? AdminColors.deepForest : AdminColors.textSecondary,
                          ),
                        ),
                      ),
                      RotationTransition(
                        turns: Tween<double>(begin: 0, end: 0.5).animate(_anim),
                        child: const Icon(Icons.keyboard_arrow_down_rounded, color: AdminColors.emerald, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
              SizeTransition(
                sizeFactor: _anim,
                axisAlignment: -1,
                child: FadeTransition(
                  opacity: _anim,
                  child: Container(
                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: AdminColors.border))),
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: widget.items.length,
                      itemBuilder: (_, i) {
                        final item = widget.items[i];
                        final selected = widget.value == item;
                        return InkWell(
                          onTap: () {
                            widget.onChanged(item);
                            _toggle();
                          },
                          child: Container(
                            color: selected ? AdminColors.softMint : Colors.transparent,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.itemLabel(item),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                                      color: selected ? AdminColors.emerald : AdminColors.deepForest,
                                    ),
                                  ),
                                ),
                                if (selected) const Icon(Icons.check_rounded, size: 16, color: AdminColors.emerald),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
