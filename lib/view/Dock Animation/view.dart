
import 'package:flutter/material.dart';

class Dock<T extends Object> extends StatefulWidget {
  const Dock({
    super.key,
    required this.items,
    required this.builder,
  });

  final List<T> items;
  final Widget Function(T) builder;

  @override
  State<Dock<T>> createState() => _DockState<T>();
}

class _DockState<T extends Object> extends State<Dock<T>> {
  late final List<T> _items = widget.items.toList();
  T? _draggingItem;
  Offset? _pointerPosition;
  int? _hoveredIndex;
  int? _scaledIndex;
  int? _dragStartIndex;

  // Track the current drag position relative to items
  double? _dragRelativePosition;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) {
        final dx = event.localPosition.dx;
        final iconWidth = 64.0;
        final newScaledIndex = (dx / iconWidth).floor();

        setState(() {
          _pointerPosition = event.localPosition;
          if (newScaledIndex != _scaledIndex) {
            _scaledIndex = newScaledIndex.clamp(0, _items.length - 1);
          }
        });
      },
      onExit: (_) => setState(() {
        _pointerPosition = null;
        _hoveredIndex = null;
        _scaledIndex = null;
      }),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...List.generate(_items.length, (index) {
              final item = _items[index];
              final isDragging = _draggingItem == item;
              final isHovered = _hoveredIndex == index &&
                  _draggingItem != null &&
                  _draggingItem != item;
              final shouldScale = _scaledIndex == index;

              // Calculate offset for items when dragging
              double offset = 0;
              if (_draggingItem != null && _dragStartIndex != null && _dragRelativePosition != null) {
                if (index == _dragStartIndex) {
                  offset = _dragRelativePosition! - index.toDouble();
                } else if (_dragRelativePosition! > index && index >= _dragStartIndex!) {
                  offset = -1; // Move left
                } else if (_dragRelativePosition! < index && index <= _dragStartIndex!) {
                  offset = 1; // Move right
                }
              }

              return Transform.translate(
                offset: Offset(offset * 56, 0),
                child: DragTarget<T>(
                  onWillAccept: (data) {
                    setState(() {
                      _hoveredIndex = index;
                      _dragRelativePosition = index + 0.5; // Center of the item
                    });
                    return true;
                  },
                  onAccept: (data) {
                    setState(() {
                      final oldIndex = _items.indexOf(data);
                      _items.removeAt(oldIndex);
                      _items.insert(index, data);
                      _hoveredIndex = null;
                      _dragRelativePosition = null;
                      _dragStartIndex = null;
                    });
                  },
                  onLeave: (_) {
                    setState(() {
                      _hoveredIndex = null;
                    });
                  },
                  builder: (context, candidateData, rejectedData) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: isHovered
                          ? EdgeInsets.only(
                        left: index == 0 ? 24 : 12,
                        right: index == _items.length - 1 ? 24 : 12,
                      )
                          : const EdgeInsets.all(8),
                      child: Draggable<T>(
                        data: item,
                        feedback: Transform.scale(
                          scale: 1.2,
                          child: Opacity(
                            opacity: 0.75,
                            child: widget.builder(item),
                          ),
                        ),
                        childWhenDragging: Opacity(
                          opacity: isHovered ? 0.5 : 0.0,
                          child: widget.builder(item),
                        ),
                        onDragStarted: () => setState(() {
                          _draggingItem = item;
                          _dragStartIndex = _items.indexOf(item);
                        }),
                        onDragUpdate: (details) {
                          final dx = details.localPosition.dx;
                          final iconWidth = 64.0;
                          setState(() {
                            _dragRelativePosition = dx / iconWidth;
                          });
                        },
                        onDragEnd: (_) => setState(() {
                          _draggingItem = null;
                          _hoveredIndex = null;
                          _dragRelativePosition = null;
                          _dragStartIndex = null;
                        }),
                        child: TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 200),
                          tween: Tween(begin: 1.0, end: isDragging ? 1.0 : shouldScale ? 1.5 : 1.0),
                          builder: (context, value, child) => Transform.scale(
                            scale: value,
                            child: child,
                          ),
                          child: widget.builder(item),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
            // if (_draggingItem != null)
            //   DragTarget<T>(
            //     onWillAccept: (data) => true,
            //     onAccept: (data) {
            //       setState(() {
            //         final oldIndex = _items.indexOf(data);
            //         _items.removeAt(oldIndex);
            //         _items.add(data);
            //         _hoveredIndex = null;
            //       });
            //     },
            //     builder: (context, candidateData, rejectedData) {
            //       return Container(
            //         width: 48,
            //         height: 48,
            //         margin: const EdgeInsets.all(8),
            //         decoration: BoxDecoration(
            //           borderRadius: BorderRadius.circular(8),
            //         ),
            //       );
            //     },
            //   ),
          ],
        ),
      ),
    );
  }
}