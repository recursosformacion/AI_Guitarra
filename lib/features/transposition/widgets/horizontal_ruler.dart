import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:virtuoso_tuner/core/theme.dart';
import 'package:virtuoso_tuner/features/transposition/transposition_provider.dart';

class HorizontalRuler extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onNoteChanged;
  final Color activeColor;

  const HorizontalRuler({
    super.key,
    required this.selectedIndex,
    required this.onNoteChanged,
    required this.activeColor,
  });

  @override
  State<HorizontalRuler> createState() => _HorizontalRulerState();
}

class _HorizontalRulerState extends State<HorizontalRuler> {
  late final ScrollController _scrollController;
  static const double itemWidth = 70.0;
  static const int repeatCount = 5; // Repeat chromatic scale to allow smooth scrolling
  final List<String> _notes = TranspositionNotifier.notes;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    // Start in the middle repetition of the scale
    final initialIndex = (repeatCount ~/ 2) * _notes.length + widget.selectedIndex;
    _scrollController = ScrollController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToIndex(initialIndex, animate: false);
    });
  }

  @override
  void didUpdateWidget(HorizontalRuler oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync external state changes (e.g. initial setup or key cards tap) if not currently scrolling
    final isScrolling = _scrollController.hasClients && _scrollController.position.isScrollingNotifier.value;
    if (oldWidget.selectedIndex != widget.selectedIndex && !isScrolling && !_isAnimating) {
      // Find the currently displayed item index to snap to the closest repetition
      final currentCenterIndex = _getCurrentCenterIndex();
      final targetRepetition = (currentCenterIndex ~/ _notes.length);
      final targetIndex = targetRepetition * _notes.length + widget.selectedIndex;
      _scrollToIndex(targetIndex);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int _getCurrentCenterIndex() {
    if (!_scrollController.hasClients) return 0;
    final screenWidth = MediaQuery.of(context).size.width;
    final offset = _scrollController.offset + (screenWidth / 2) - (itemWidth / 2);
    return (offset / itemWidth).round();
  }

  void _scrollToIndex(int index, {bool animate = true}) {
    if (!_scrollController.hasClients) return;
    final screenWidth = MediaQuery.of(context).size.width;
    final targetOffset = (index * itemWidth) - (screenWidth / 2) + (itemWidth / 2);
    
    if (animate) {
      setState(() => _isAnimating = true);
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      ).then((_) {
        if (mounted) setState(() => _isAnimating = false);
      });
    } else {
      _scrollController.jumpTo(targetOffset);
    }
  }

  void _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification && !_isAnimating) {
      final centerIndex = _getCurrentCenterIndex();
      _scrollToIndex(centerIndex);
      final noteIndex = centerIndex % _notes.length;
      widget.onNoteChanged(noteIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: ObsidianTheme.surfaceContainerLowest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background mask / fade effect at the edges
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              _onScrollNotification(notification);
              return true;
            },
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _notes.length * repeatCount,
              itemBuilder: (context, index) {
                final noteName = _notes[index % _notes.length];
                final isSelected = (index % _notes.length) == widget.selectedIndex;
                
                return GestureDetector(
                  onTap: () {
                    _scrollToIndex(index);
                    widget.onNoteChanged(index % _notes.length);
                  },
                  child: Container(
                    width: itemWidth,
                    alignment: Alignment.bottomCenter,
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          noteName,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: isSelected ? 18 : 14,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? widget.activeColor : ObsidianTheme.outline,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: isSelected ? 2.5 : 1,
                          height: isSelected ? 24 : (index % 2 == 0 ? 16 : 10),
                          color: isSelected ? widget.activeColor : ObsidianTheme.outline.withOpacity(0.5),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Outer fade gradient overlay for premium aesthetics
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      ObsidianTheme.background,
                      Colors.transparent,
                      Colors.transparent,
                      ObsidianTheme.background,
                    ],
                    stops: const [0.0, 0.15, 0.85, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // Central glowing marker
          IgnorePointer(
            child: Container(
              width: 2,
              height: 70,
              decoration: BoxDecoration(
                color: widget.activeColor,
                boxShadow: [
                  BoxShadow(
                    color: widget.activeColor.withOpacity(0.6),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
