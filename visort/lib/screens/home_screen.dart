import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import '../theme/app_theme.dart';
import '../models/deck.dart';
import '../state/deck_state.dart';
import 'fullscreen_media_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<bool> _showExitConfirmationDialog(BuildContext context) async {
    final deckState = DeckState();
    if (deckState.pendingActions.isEmpty) {
      deckState.deselectDeck();
      return true;
    }

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.sand, width: 1.5),
          ),
          title: Text(
            'Unsaved Changes',
            style: AppTypography.display(20, weight: FontWeight.bold, color: AppColors.ink),
          ),
          content: Text(
            'You have ${deckState.pendingActions.length} unsaved sorting actions. Would you like to save them before leaving?',
            style: AppTypography.body(14, color: AppColors.ink),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop('cancel'),
              child: Text(
                'CANCEL',
                style: AppTypography.label(12, color: AppColors.textLight, weight: FontWeight.bold),
              ),
            ),
            TextButton(
              onPressed: () {
                deckState.discardPendingActions();
                deckState.deselectDeck();
                Navigator.of(context).pop('discard');
              },
              child: Text(
                'DISCARD',
                style: AppTypography.label(12, color: AppColors.terracotta, weight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.warmWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop('save');
              },
              child: Text(
                'SAVE & EXIT',
                style: AppTypography.label(12, weight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (result == 'save') {
      if (!context.mounted) return false;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const PopScope(
          canPop: false,
          child: Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.terracotta),
            ),
          ),
        ),
      );

      final success = await deckState.commitPendingActions();
      
      if (context.mounted) {
        Navigator.of(context).pop(); // dismiss loading dialog
        if (success) {
          deckState.deselectDeck();
          return true;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Changes were not fully saved. Please check gallery permissions.'),
              backgroundColor: AppColors.terracotta,
            ),
          );
        }
      }
      return false;
    }

    return result == 'discard';
  }

  @override
  Widget build(BuildContext context) {
    final deckState = DeckState();

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        final shouldPop = await _showExitConfirmationDialog(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          title: ListenableBuilder(
            listenable: deckState,
            builder: (context, _) {
              final activeDeck = deckState.selectedDeck;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Visort',
                    style: AppTypography.display(24,
                        color: AppColors.ink, weight: FontWeight.bold, style: FontStyle.italic),
                  ),
                  if (activeDeck != null)
                    Text(
                      activeDeck.name.toUpperCase(),
                      style: AppTypography.label(9, color: AppColors.textLight, weight: FontWeight.bold),
                    ),
                ],
              );
            },
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textLight),
            tooltip: 'Back to Deck Selection',
            onPressed: () async {
              final shouldPop = await _showExitConfirmationDialog(context);
              if (shouldPop && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline, color: AppColors.textLight),
              tooltip: 'Deck Info',
              onPressed: () {
                _showDeckInfoPopup(context);
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: const SortTab(),
      ),
    );
  }

  void _showDeckInfoPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const DeckInfoDialog();
      },
    );
  }
}

// ==========================================
// DECK INFO DIALOG (Calculates storage size)
// ==========================================
class DeckInfoDialog extends StatefulWidget {
  const DeckInfoDialog({super.key});

  @override
  State<DeckInfoDialog> createState() => _DeckInfoDialogState();
}

class _DeckInfoDialogState extends State<DeckInfoDialog> {
  bool _loading = true;
  int _totalBytes = 0;

  @override
  void initState() {
    super.initState();
    _calculateSize();
  }

  Future<void> _calculateSize() async {
    try {
      final deck = DeckState().selectedDeck;
      if (deck == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }

      int bytes = 0;
      for (var item in deck.items) {
        if (item.asset != null) {
          final file = await item.asset!.file;
          if (file != null) {
            bytes += await file.length();
          }
        } else {
          // Mock item fallback: 3.2MB per photo
          bytes += (3.2 * 1024 * 1024).toInt();
        }
      }

      if (mounted) {
        setState(() {
          _totalBytes = bytes;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    var i = (math.log(bytes) / math.log(1024)).floor();
    return "${(bytes / math.pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}";
  }

  @override
  Widget build(BuildContext context) {
    final deck = DeckState().selectedDeck;
    if (deck == null) return const SizedBox.shrink();

    final sortedCount = deck.items.where((i) => i.isSorted).length;
    final totalCount = deck.items.length;

    return Dialog(
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.sand, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'DECK INFO',
              style: AppTypography.label(10, color: AppColors.terracotta, weight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              deck.name,
              style: AppTypography.display(24, weight: FontWeight.bold, color: AppColors.ink),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.sand, height: 1),
            const SizedBox(height: 16),
            
            _buildStatRow('Total Items', '$totalCount assets'),
            const SizedBox(height: 10),
            _buildStatRow('Sorted Status', '$sortedCount / $totalCount'),
            const SizedBox(height: 10),
            _buildStatRow('Deck Source', deck.source.name.toUpperCase()),
            const SizedBox(height: 10),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Storage Footprint',
                  style: AppTypography.body(14, color: AppColors.textLight),
                ),
                _loading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.terracotta),
                        ),
                      )
                    : Text(
                        _formatBytes(_totalBytes),
                        style: AppTypography.label(13, weight: FontWeight.bold, color: AppColors.ink),
                      ),
              ],
            ),
            
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.warmWhite,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'DISMISS',
                style: AppTypography.label(12, weight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.body(14, color: AppColors.textLight),
        ),
        Text(
          value,
          style: AppTypography.label(13, color: AppColors.ink),
        ),
      ],
    );
  }
}

// ==========================================
// SORT TAB (Gesture Card Swiper)
// ==========================================
class SortTab extends StatefulWidget {
  const SortTab({super.key});

  @override
  State<SortTab> createState() => _SortTabState();
}

class _SortTabState extends State<SortTab> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.addListener(() {
      setState(() {
        _dragOffset = Offset.lerp(
          _dragOffset,
          Offset.zero,
          _animationController.value,
        )!;
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta;
    });
  }

  SwipeDirection _getSwipeDirection(Offset offset) {
    final double angle = math.atan2(offset.dy, offset.dx);
    double degrees = angle * 180 / math.pi;
    if (degrees < 0) degrees += 360;
    
    if (degrees >= 22.5 && degrees < 67.5) {
      return SwipeDirection.downRight;
    } else if (degrees >= 67.5 && degrees < 112.5) {
      return SwipeDirection.down;
    } else if (degrees >= 112.5 && degrees < 157.5) {
      return SwipeDirection.downLeft;
    } else if (degrees >= 157.5 && degrees < 202.5) {
      return SwipeDirection.left;
    } else if (degrees >= 202.5 && degrees < 247.5) {
      return SwipeDirection.upLeft;
    } else if (degrees >= 247.5 && degrees < 292.5) {
      return SwipeDirection.up;
    } else if (degrees >= 292.5 && degrees < 337.5) {
      return SwipeDirection.upRight;
    } else {
      return SwipeDirection.right;
    }
  }

  void _onPanEnd(List<MediaItem> unsortedItems, MediaItem currentItem, DragEndDetails details) {
    final double distance = _dragOffset.distance;
    if (distance > 120) {
      final SwipeDirection direction = _getSwipeDirection(_dragOffset);
      final deckState = DeckState();

      // Perform best-effort move operation
      deckState.moveAsset(currentItem, direction);

      setState(() {
        _dragOffset = Offset.zero;
      });
    } else {
      _animationController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deckState = DeckState();

    return ListenableBuilder(
      listenable: deckState,
      builder: (context, _) {
        final deck = deckState.selectedDeck;
        if (deck == null) {
          return Center(
            child: Text(
              'No active deck selected.',
              style: AppTypography.body(14, color: AppColors.textLight),
            ),
          );
        }

        final unsortedItems = deck.items.where((item) => !item.isSorted).toList();
        final sortedItems = deck.items.where((item) => item.isSorted).toList();

        if (unsortedItems.isEmpty) {
          final pendingCount = deckState.pendingActions.length;
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    pendingCount > 0 ? 'Stack Sorted!' : 'All Sorted',
                    style: AppTypography.display(28, style: FontStyle.italic),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    pendingCount > 0
                        ? 'You have $pendingCount sorting decisions ready to apply.'
                        : 'Your "${deck.name}" stack is perfectly organized.',
                    style: AppTypography.body(14, color: AppColors.textLight),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  if (pendingCount > 0) ...[
                    ElevatedButton(
                      onPressed: () async {
                        _showCommitLoadingOverlay(context, deckState);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: AppColors.warmWhite,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'SAVE & APPLY CHANGES',
                        style: AppTypography.label(12, weight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {
                        deckState.undoLastAction();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textLight,
                        side: const BorderSide(color: AppColors.sand, width: 1.2),
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'UNDO LAST SWIPE',
                        style: AppTypography.label(10, weight: FontWeight.bold),
                      ),
                    ),
                  ] else ...[
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.terracotta,
                        side: const BorderSide(color: AppColors.terracotta, width: 1.2),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'ORGANISE NEXT STACK',
                        style: AppTypography.label(10, weight: FontWeight.bold, color: AppColors.terracotta),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        final currentItem = unsortedItems[0];
        final nextItem = unsortedItems.length > 1 ? unsortedItems[1] : null;

        final double currentAspect = (currentItem.width != null && currentItem.height != null && currentItem.height! > 0)
            ? (currentItem.width! / currentItem.height!).clamp(0.6, 1.6)
            : 0.75;

        final double nextAspect = (nextItem != null && nextItem.width != null && nextItem.height != null && nextItem.height! > 0)
            ? (nextItem.width! / nextItem.height!).clamp(0.6, 1.6)
            : 0.75;

        // Physics calculations for card rotation and position
        final double rotation = (_dragOffset.dx / 300) * 0.15; // Limit rotation
        final double scale = math.min(1.0, 0.95 + (_dragOffset.distance / 1000));

        // Directional active hint logic
        String directionText = '';
        Color directionColor = Colors.transparent;
        if (_dragOffset.distance > 20) {
          final direction = _getSwipeDirection(_dragOffset);
          directionText = (deckState.directionMappings[direction] ?? '').toUpperCase();
          
          if (direction == SwipeDirection.right || direction == SwipeDirection.upRight) {
            directionColor = AppColors.terracotta.withValues(alpha: 0.85);
          } else if (direction == SwipeDirection.left || direction == SwipeDirection.downLeft) {
            directionColor = AppColors.brown.withValues(alpha: 0.85);
          } else if (direction == SwipeDirection.down || direction == SwipeDirection.downRight) {
            directionColor = AppColors.rust.withValues(alpha: 0.85);
          } else {
            directionColor = AppColors.dark.withValues(alpha: 0.85);
          }
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 36.0),
          child: Column(
            children: [
              // Heading / Instructions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SWIPE TO ORGANIZE',
                    style: AppTypography.label(12, weight: FontWeight.bold),
                  ),
                  Text(
                    '${deck.totalCount - unsortedItems.length + 1}/${deck.totalCount}',
                    style: AppTypography.label(12),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Card Stack Area (Slightly smaller size constraints for a more elegant composition)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                    // Background Card (Preview of next card)
                    if (nextItem != null)
                      Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: math.min(1.0, 0.6 + (_dragOffset.distance / 300)),
                          child: AspectRatio(
                            aspectRatio: nextAspect,
                            child: _buildGalleryCard(nextItem, isInteractive: false),
                          ),
                        ),
                      )
                    else
                      Opacity(
                        opacity: 0.25,
                        child: AspectRatio(
                          aspectRatio: 0.75,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.warmWhite,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.sand, width: 1.5),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle_outline, color: AppColors.tan, size: 48),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Last Card in Stack',
                                    style: AppTypography.display(18, style: FontStyle.italic),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Foreground Card (Draggable card)
                    Transform.translate(
                      offset: _dragOffset,
                      child: Transform.rotate(
                        angle: rotation,
                        child: GestureDetector(
                          onPanUpdate: _onPanUpdate,
                          onPanEnd: (details) => _onPanEnd(unsortedItems, currentItem, details),
                          child: AspectRatio(
                            aspectRatio: currentAspect,
                            child: Stack(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => FullscreenMediaScreen(item: currentItem),
                                      ),
                                    );
                                  },
                                  child: _buildGalleryCard(currentItem, isInteractive: true),
                                ),
                                
                                // Swipe Action Overlay Indicator
                                if (directionText.isNotEmpty)
                                  Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: directionColor,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 24, vertical: 12),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: AppColors.cream, width: 2),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            directionText,
                                            style: AppTypography.label(16,
                                                color: AppColors.cream, weight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Visual Card Timeline Preview Queue (Replaces the Legend)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.warmWhite,
                border: Border.all(color: AppColors.sand, width: 1.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TIMELINE QUEUE',
                    style: AppTypography.label(8, color: AppColors.terracotta, weight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Next Card 2 (Upcoming)
                      GestureDetector(
                        onTap: () {
                          if (unsortedItems.length > 2) {
                            deckState.fastForwardToItem(unsortedItems[2].id);
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPreviewThumbnail(
                              unsortedItems.length > 2 ? unsortedItems[2] : null,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'NEXT 2',
                              style: AppTypography.label(7, color: AppColors.textLight),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_rounded, size: 12, color: AppColors.sand),
                      // Next Card 1 (Upcoming)
                      GestureDetector(
                        onTap: () {
                          if (unsortedItems.length > 1) {
                            deckState.fastForwardToItem(unsortedItems[1].id);
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPreviewThumbnail(
                              unsortedItems.length > 1 ? unsortedItems[1] : null,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'NEXT 1',
                              style: AppTypography.label(7, color: AppColors.textLight),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_rounded, size: 12, color: AppColors.sand),
                      // Current Card (Active/Center)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildPreviewThumbnail(
                            currentItem,
                            isCurrent: true,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ACTIVE',
                            style: AppTypography.label(8, color: AppColors.terracotta, weight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Icon(Icons.arrow_forward_rounded, size: 12, color: AppColors.sand),
                      // Sorted Card 1 (Recently Sorted)
                      GestureDetector(
                        onTap: () {
                          if (sortedItems.isNotEmpty) {
                            deckState.rewindToItem(sortedItems.last.id);
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPreviewThumbnail(
                              sortedItems.isNotEmpty ? sortedItems.last : null,
                              sortedToLabel: sortedItems.isNotEmpty ? sortedItems.last.sortedTo : null,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'SORTED 1',
                              style: AppTypography.label(7, color: AppColors.textLight),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_rounded, size: 12, color: AppColors.sand),
                      // Sorted Card 2 (Older Sorted)
                      GestureDetector(
                        onTap: () {
                          if (sortedItems.length > 1) {
                            deckState.rewindToItem(sortedItems[sortedItems.length - 2].id);
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPreviewThumbnail(
                              sortedItems.length > 1 ? sortedItems[sortedItems.length - 2] : null,
                              sortedToLabel: sortedItems.length > 1 ? sortedItems[sortedItems.length - 2].sortedTo : null,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'SORTED 2',
                              style: AppTypography.label(7, color: AppColors.textLight),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (deckState.pendingActions.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildFloatingControlBar(context, deckState),
            ],
          ],
        ),
      );
    },
  );
}

  Widget _buildFloatingControlBar(BuildContext context, DeckState deckState) {
    final pendingCount = deckState.pendingActions.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.undo, color: AppColors.warmWhite, size: 18),
            tooltip: 'Undo Last Swipe',
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
            onPressed: () {
              deckState.undoLastAction();
            },
          ),
          const SizedBox(width: 6),
          Container(
            height: 16,
            width: 1,
            color: AppColors.warmWhite.withValues(alpha: 0.2),
          ),
          const SizedBox(width: 12),
          Text(
            '$pendingCount file${pendingCount > 1 ? "s" : ""} sorted',
            style: AppTypography.label(9.5, color: AppColors.warmWhite, weight: FontWeight.bold),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () async {
              _showCommitLoadingOverlay(context, deckState);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.terracotta,
              foregroundColor: AppColors.warmWhite,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: Text(
              'SAVE & APPLY',
              style: AppTypography.label(9, weight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCommitLoadingOverlay(BuildContext context, DeckState deckState) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PopScope(
        canPop: false,
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.terracotta),
          ),
        ),
      ),
    );

    final success = await deckState.commitPendingActions();
    
    if (context.mounted) {
      Navigator.of(context).pop(); // dismiss loading dialog
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Changes were not fully saved. Please check gallery permissions.'),
            backgroundColor: AppColors.terracotta,
          ),
        );
      }
    }
  }

  Widget _buildPreviewThumbnail(MediaItem? item, {bool isCurrent = false, String? sortedToLabel}) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: animation,
            child: child,
          ),
        );
      },
      child: item == null
          ? Container(
              key: const ValueKey('empty'),
              width: isCurrent ? 50 : 36,
              height: isCurrent ? 50 : 36,
              decoration: BoxDecoration(
                color: AppColors.sand.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.sand, width: 1),
              ),
              child: const Icon(Icons.remove, size: 14, color: AppColors.textLight),
            )
          : Container(
              key: ValueKey(item.id),
              width: isCurrent ? 60 : 42,
              height: isCurrent ? 60 : 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isCurrent ? AppColors.terracotta : AppColors.sand,
                  width: isCurrent ? 2 : 1.2,
                ),
                boxShadow: [
                  if (isCurrent)
                    BoxShadow(
                      color: AppColors.terracotta.withValues(alpha: 0.15),
                      blurRadius: 8,
                      spreadRadius: 1,
                    )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.5),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.asset != null)
                      AssetEntityImage(
                        item.asset!,
                        fit: BoxFit.cover,
                        isOriginal: false,
                        thumbnailSize: const ThumbnailSize.square(150),
                      )
                    else
                      Image.network(
                        item.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    if (item.asset?.type == AssetType.video)
                      const Positioned(
                        top: 4,
                        right: 4,
                        child: Icon(
                          Icons.play_circle_fill,
                          color: AppColors.warmWhite,
                          size: 14,
                        ),
                      ),
                    if (sortedToLabel != null)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          color: AppColors.dark.withValues(alpha: 0.65),
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            sortedToLabel.toUpperCase(),
                            style: AppTypography.label(6, color: AppColors.warmWhite, weight: FontWeight.bold),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGalleryCard(MediaItem item, {required bool isInteractive}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sand, width: 1.5),
        boxShadow: [
          if (isInteractive)
            BoxShadow(
              color: AppColors.dark.withValues(alpha: 0.06),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.5),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item.asset != null)
              AssetEntityImage(
                item.asset!,
                fit: BoxFit.cover,
                isOriginal: false,
                thumbnailSize: const ThumbnailSize.square(500),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: item.color2.withValues(alpha: 0.15),
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.tan),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  color: item.color2.withValues(alpha: 0.15),
                  child: const Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.tan,
                    size: 48,
                  ),
                ),
              )
            else
              Image.network(
                item.imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: item.color2.withValues(alpha: 0.15),
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.tan),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: item.color2.withValues(alpha: 0.15),
                    child: const Icon(
                      Icons.image_outlined,
                      color: AppColors.tan,
                      size: 48,
                    ),
                  );
                },
              ),
            
            // Brand Fine-line overlay details
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.warmWhite.withValues(alpha: 0.25), width: 1),
                ),
              ),
            ),

            if (item.asset?.type == AssetType.video)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.dark.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.warmWhite.withValues(alpha: 0.8), width: 1.5),
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: AppColors.warmWhite,
                    size: 28,
                  ),
                ),
              ),

            Positioned(
              top: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                color: AppColors.dark.withValues(alpha: 0.65),
                child: Text(
                  'V I S O R T  S T U D Y',
                  style: AppTypography.label(8, color: AppColors.warmWhite, weight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
