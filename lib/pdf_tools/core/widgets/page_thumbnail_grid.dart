import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

typedef OnPageRotate = void Function(int pageIndex);
typedef OnPageReorder = void Function(int oldIndex, int newIndex);

/// Reusable widget that renders PDF pages as thumbnails.
/// - [allowMultiSelect] = true → selectable grid (for Remove/Extract pages)
/// - [allowReorder] = true   → draggable list (for Reorder/Rotate pages)
class PageThumbnailGrid extends StatefulWidget {
  final String pdfPath;
  final bool allowReorder;
  final bool allowMultiSelect;
  final OnPageRotate? onRotate;
  final OnPageReorder? onReorder;
  final ValueChanged<Set<int>>? onSelectionChanged;

  const PageThumbnailGrid({
    super.key,
    required this.pdfPath,
    this.allowReorder = false,
    this.allowMultiSelect = false,
    this.onRotate,
    this.onReorder,
    this.onSelectionChanged,
  });

  @override
  State<PageThumbnailGrid> createState() => _PageThumbnailGridState();
}

class _PageThumbnailGridState extends State<PageThumbnailGrid> {
  PdfDocument? _doc;
  bool _loaded = false;
  int _pageCount = 0;
  final Set<int> _selected = {};

  @override
  void initState() {
    super.initState();
    _loadDocument();
  }

  Future<void> _loadDocument() async {
    try {
      final doc = await PdfDocument.openFile(widget.pdfPath);
      if (mounted) {
        setState(() {
          _doc = doc;
          _pageCount = doc.pages.length;
          _loaded = true;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loaded = true); // Show error state
    }
  }

  @override
  void dispose() {
    _doc?.dispose();
    super.dispose();
  }

  void _toggleSelect(int index) {
    setState(() {
      if (_selected.contains(index)) {
        _selected.remove(index);
      } else {
        _selected.add(index);
      }
      widget.onSelectionChanged?.call(Set.from(_selected));
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_doc == null) {
      return const Center(child: Text('Could not load PDF preview.'));
    }

    if (widget.allowReorder) {
      // List style (drag-to-reorder) — clear UX on mobile
      return ReorderableListView.builder(
        itemCount: _pageCount,
        onReorder: (oldIndex, newIndex) => widget.onReorder?.call(oldIndex, newIndex),
        itemBuilder: (context, i) {
          return ListTile(
            key: ValueKey(i),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                width: 44,
                height: 62,
                child: PdfPageView(
                  document: _doc!,
                  pageNumber: i + 1,
                  alignment: Alignment.center,
                ),
              ),
            ),
            title: Text('Page ${i + 1}',
                style: const TextStyle(fontWeight: FontWeight.w500)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.onRotate != null)
                  IconButton(
                    icon: const Icon(Icons.rotate_right, size: 20),
                    tooltip: 'Rotate 90°',
                    onPressed: () => widget.onRotate?.call(i),
                  ),
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.drag_handle, color: Colors.grey),
                ),
              ],
            ),
          );
        },
      );
    }

    // Grid style (multi-select for Remove/Extract)
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.707,
      ),
      itemCount: _pageCount,
      itemBuilder: (_, i) {
        final isSelected = _selected.contains(i);
        return GestureDetector(
          onTap: widget.allowMultiSelect ? () => _toggleSelect(i) : null,
          child: Card(
            elevation: isSelected ? 6 : 2,
            color: isSelected
                ? Theme.of(context).colorScheme.primaryContainer
                : null,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Stack(
              children: [
                Positioned.fill(
                  child: PdfPageView(
                    document: _doc!,
                    pageNumber: i + 1,
                    alignment: Alignment.center,
                  ),
                ),
                // Page number badge
                Positioned(
                  bottom: 4,
                  left: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('${i + 1}',
                        style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ),
                // Selection checkmark
                if (isSelected)
                  const Positioned(
                    top: 4,
                    right: 4,
                    child: Icon(Icons.check_circle, color: Colors.blue, size: 22),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Convenience subclass for multi-select (Remove/Extract tool).
class SelectablePageThumbnailGrid extends PageThumbnailGrid {
  const SelectablePageThumbnailGrid({
    super.key,
    required super.pdfPath,
    super.onSelectionChanged,
  }) : super(allowMultiSelect: true, allowReorder: false);
}

/// Convenience subclass for drag-to-reorder + rotate (Reorder/Rotate tool).
class ReorderRotatePageThumbnailGrid extends PageThumbnailGrid {
  const ReorderRotatePageThumbnailGrid({
    super.key,
    required super.pdfPath,
    super.onReorder,
    super.onRotate,
  }) : super(allowMultiSelect: false, allowReorder: true);
}
