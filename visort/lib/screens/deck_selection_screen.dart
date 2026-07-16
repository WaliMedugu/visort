import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import '../models/deck.dart';
import '../state/deck_state.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class DeckSelectionScreen extends StatefulWidget {
  const DeckSelectionScreen({super.key});

  @override
  State<DeckSelectionScreen> createState() => _DeckSelectionScreenState();
}

class _DeckSelectionScreenState extends State<DeckSelectionScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  final DeckState _deckState = DeckState();
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 2, vsync: this);
    _deckState.addListener(_onStateChanged);

    // Auto-sync on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scanGallery(showToast: false);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _deckState.removeListener(_onStateChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scanGallery(showToast: false);
    }
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _scanGallery({bool showToast = false}) async {
    setState(() {
      _isScanning = true;
    });

    final success = await _deckState.scanLocalStorage();

    if (!mounted) return;
    setState(() {
      _isScanning = false;
    });

    if (showToast) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Successfully synced gallery folders and month categories.',
              style: AppTypography.label(12, color: AppColors.warmWhite),
            ),
            backgroundColor: AppColors.terracotta,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Permission denied or failed to access photo gallery.',
              style: AppTypography.label(12, color: AppColors.warmWhite),
            ),
            backgroundColor: AppColors.rust,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }


  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.sand, width: 1.5),
          ),
          title: Column(
            children: [
              Text(
                'ABOUT',
                style: AppTypography.label(10, color: AppColors.terracotta, weight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Visort',
                style: AppTypography.display(28, color: AppColors.ink, weight: FontWeight.bold, style: FontStyle.italic),
              ),
              Text(
                'v1.0.0',
                style: AppTypography.label(10, color: AppColors.textLight),
              ),
              const SizedBox(height: 12),
              Container(
                width: 30,
                height: 1,
                color: AppColors.sand,
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'A clean, editorial-style gallery organizer designed to sort your media files with simple gestures, keeping all your data local and private.',
                textAlign: TextAlign.center,
                style: AppTypography.body(13, color: AppColors.text),
              ),
              const SizedBox(height: 16),
              Text(
                'Developed by Blue Particle',
                style: AppTypography.label(10, color: AppColors.textLight, weight: FontWeight.bold),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _showPrivacyPolicyDialog(context);
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text('PRIVACY POLICY'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.warmWhite,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text('CLOSE'),
            ),
          ],
        );
      },
    );
  }

  void _showPrivacyPolicyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.sand, width: 1.5),
          ),
          title: Column(
            children: [
              Text(
                'PRIVACY POLICY',
                style: AppTypography.label(10, color: AppColors.terracotta, weight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Visort App',
                style: AppTypography.display(22, color: AppColors.ink, weight: FontWeight.bold, style: FontStyle.italic),
              ),
              const SizedBox(height: 8),
              Container(
                width: 30,
                height: 1,
                color: AppColors.sand,
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: Text(
                    'Last Updated: June 23, 2026\n\n'
                    'Blue Particle operates the Visort mobile application. We are committed to protecting and respecting your privacy.\n\n'
                    '1. Information We Collect and Process\n'
                    '• Local Media Access: The App requests permission to access your device\'s photo gallery/local storage. This permission is used exclusively to allow you to sort, categorise, view, and move your local files into different folders on your device.\n'
                    '• No Server Uploads: None of your photos, videos, folders, or metadata are ever uploaded to our servers, shared with third parties, or collected by us. All data processing occurs entirely offline and locally on your device.\n'
                    '• No Personal Data Collection: We do not collect, store, or transmit any personally identifiable information (PII) such as your name, email address, phone number, or location data.\n\n'
                    '2. Third-Party Services\n'
                    'The App does not integrate with any third-party analytics SDKs, advertising networks, or remote tracking services. Your usage remains completely private.\n\n'
                    '3. Data Security\n'
                    'Because all operations and files remain on your physical device, the security of your data relies on your device\'s operating system security. We recommend keeping your device updated and secured with a PIN, password, or biometric lock.\n\n'
                    '4. Children\'s Privacy\n'
                    'Our App does not collect any personal data from anyone, including children. Visort is safe for users of all ages.\n\n'
                    '5. Changes to This Privacy Policy\n'
                    'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy within the App.\n\n'
                    '6. Contact Us\n'
                    'If you have any questions or suggestions about our Privacy Policy, contact us at support@blueparticle.com.',
                    style: AppTypography.body(12, color: AppColors.text),
                  ),
                ),
              ),
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.warmWhite,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              // Collapsible top section: Title, instruction, and Sync banner
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 24),
                      // Brand Heading Block
                      Center(
                        child: Column(
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Align(
                                  alignment: Alignment.center,
                                  child: Text(
                                    'V I S O R T',
                                    style: AppTypography.display(38,
                                        color: AppColors.ink,
                                        weight: FontWeight.bold,
                                        style: FontStyle.italic),
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  child: IconButton(
                                    icon: const Icon(Icons.info_outline, color: AppColors.textLight, size: 22),
                                    onPressed: () => _showAboutDialog(context),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 40,
                              height: 1.5,
                              color: AppColors.terracotta,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Select a visual deck to begin sorting.',
                              textAlign: TextAlign.center,
                              style: AppTypography.body(14, color: AppColors.textLight),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Storage Sync Quick Banner
                      _buildScanBanner(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Pinned Segmented Category Tabs (sticky bar)
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                sliver: SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverTabBarDelegate(
                    child: Container(
                      color: AppColors.cream,
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.warmWhite,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppColors.sand, width: 1.2),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: TabBar(
                          controller: _tabController,
                          indicatorColor: Colors.transparent,
                          dividerColor: Colors.transparent,
                          labelColor: AppColors.warmWhite,
                          unselectedLabelColor: AppColors.textLight,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(
                            color: AppColors.terracotta,
                            borderRadius: BorderRadius.circular(26),
                          ),
                          labelStyle: AppTypography.label(11, weight: FontWeight.bold),
                          unselectedLabelStyle: AppTypography.label(11),
                          tabs: const [
                            Tab(text: 'FOLDERS'),
                            Tab(text: 'MONTHS'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ];
          },
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDeckGrid(_deckState.folders, 'folders'),
                _buildDeckGrid(_deckState.months, 'months'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScanBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sand, width: 1.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LOCAL STORAGE DECK',
                  style: AppTypography.label(9, weight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  _isScanning 
                      ? 'Analyzing local storage...' 
                      : 'Source directly from your gallery folders or months.',
                  style: AppTypography.body(13, color: AppColors.text),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _isScanning
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.terracotta),
                  ),
                )
              : OutlinedButton(
                  onPressed: () => _scanGallery(showToast: true),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('SYNC'),
                ),
        ],
      ),
    );
  }

  Widget _buildDeckGrid(List<Deck> decks, String category) {
    if (decks.isEmpty) {
      return Builder(
        builder: (context) {
          return CustomScrollView(
            key: PageStorageKey<String>('empty_$category'),
            slivers: [
              SliverOverlapInjector(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
              ),
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.folder_open_outlined, size: 48, color: AppColors.tan),
                      const SizedBox(height: 16),
                      Text(
                        'No Decks Found',
                        style: AppTypography.display(20, style: FontStyle.italic),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Run a local sync to search your gallery.',
                        style: AppTypography.body(13, color: AppColors.textLight),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
      );
    }

    return Builder(
      builder: (context) {
        return CustomScrollView(
          key: PageStorageKey<String>(category),
          slivers: [
            SliverOverlapInjector(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            ),
            SliverPadding(
              padding: const EdgeInsets.only(top: 16, bottom: 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.76,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final deck = decks[index];
                    return _buildDeckCard(context, deck);
                  },
                  childCount: decks.length,
                ),
              ),
            ),
          ],
        );
      }
    );
  }

  Widget _buildDeckCard(BuildContext context, Deck deck) {
    final hasRealAsset = deck.items.isNotEmpty && deck.items.first.asset != null;

    return GestureDetector(
      onTap: () async {
        final result = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return SwipeConfigDialog(deck: deck);
          },
        );
        if (result == true && context.mounted) {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
          if (context.mounted) {
            _scanGallery(showToast: false);
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.warmWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.sand, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.dark.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cover Image Thumbnail
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: hasRealAsset
                    ? AssetEntityImage(
                        deck.items.first.asset!,
                        fit: BoxFit.cover,
                        isOriginal: false,
                        thumbnailSize: const ThumbnailSize.square(250),
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: AppColors.sand.withValues(alpha: 0.3),
                            child: const Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.tan),
                                ),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppColors.sand.withValues(alpha: 0.4),
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.tan,
                            size: 32,
                          ),
                        ),
                      )
                    : Image.network(
                        deck.coverImageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: AppColors.sand.withValues(alpha: 0.3),
                            child: const Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.tan),
                                ),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppColors.sand.withValues(alpha: 0.4),
                            child: const Icon(
                              Icons.image_outlined,
                              color: AppColors.tan,
                              size: 32,
                            ),
                          );
                        },
                      ),
              ),
            ),

            // Metadata Detail
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getSourceLabel(deck.source),
                    style: AppTypography.label(8, color: AppColors.textLight, weight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    deck.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.display(16, weight: FontWeight.bold, color: AppColors.ink),
                  ),
                  const SizedBox(height: 6),
                  const Divider(color: AppColors.sand, height: 1),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${deck.totalCount} items',
                        style: AppTypography.label(9, color: AppColors.textLight),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 10,
                        color: AppColors.terracotta,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSourceLabel(DeckSource source) {
    switch (source) {
      case DeckSource.folder:
        return 'GALLERY FOLDER';
      case DeckSource.month:
        return 'MONTHLY COHORT';
      case DeckSource.curated:
        return 'EDITORIAL DECK';
    }
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverTabBarDelegate({required this.child});

  @override
  double get minExtent => 64.0;

  @override
  double get maxExtent => 64.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) {
    return child != oldDelegate.child;
  }
}

// ==========================================
// SWIPE CONFIGURATION DIALOG
// ==========================================
class SwipeConfigDialog extends StatefulWidget {
  final Deck deck;
  const SwipeConfigDialog({super.key, required this.deck});

  @override
  State<SwipeConfigDialog> createState() => _SwipeConfigDialogState();
}

class _SwipeConfigDialogState extends State<SwipeConfigDialog> {
  final DeckState _deckState = DeckState();
  
  late String _leftFolder;
  late String _rightFolder;
  late String _upFolder;
  late String _downFolder;
  late String _upLeftFolder;
  late String _upRightFolder;
  late String _downLeftFolder;
  late String _downRightFolder;

  @override
  void initState() {
    super.initState();
    // Get actual folders if available, otherwise default to Trash
    final actualFolders = _deckState.folders.map((f) => f.name).toList();
    
    _leftFolder = actualFolders.isNotEmpty ? actualFolders[0] : 'Trash';
    _rightFolder = actualFolders.length > 1 ? actualFolders[1] : 'Trash';
    _upFolder = actualFolders.length > 2 ? actualFolders[2] : 'Trash';
    _downFolder = 'Trash';
    _upLeftFolder = actualFolders.length > 3 ? actualFolders[3] : 'Trash';
    _upRightFolder = actualFolders.length > 4 ? actualFolders[4] : 'Trash';
    _downLeftFolder = actualFolders.length > 5 ? actualFolders[5] : 'Trash';
    _downRightFolder = actualFolders.length > 6 ? actualFolders[6] : 'Trash';
  }

  void _showCreateFolderDialog(BuildContext context, SwipeDirection direction) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.sand, width: 1.5),
          ),
          title: Text(
            'CREATE NEW FOLDER',
            style: AppTypography.label(10, color: AppColors.terracotta, weight: FontWeight.bold),
          ),
          content: TextField(
            controller: textController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Folder name (e.g. Vacation 2026)',
              hintStyle: AppTypography.body(13, color: AppColors.textLight),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.sand),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.terracotta),
              ),
            ),
            style: AppTypography.body(14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'CANCEL',
                style: AppTypography.label(10, color: AppColors.textLight, weight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final newFolderName = textController.text.trim();
                if (newFolderName.isNotEmpty) {
                  _deckState.addVirtualFolder(newFolderName);
                  setState(() {
                    if (direction == SwipeDirection.left) _leftFolder = newFolderName;
                    if (direction == SwipeDirection.right) _rightFolder = newFolderName;
                    if (direction == SwipeDirection.up) _upFolder = newFolderName;
                    if (direction == SwipeDirection.down) _downFolder = newFolderName;
                    if (direction == SwipeDirection.upLeft) _upLeftFolder = newFolderName;
                    if (direction == SwipeDirection.upRight) _upRightFolder = newFolderName;
                    if (direction == SwipeDirection.downLeft) _downLeftFolder = newFolderName;
                    if (direction == SwipeDirection.downRight) _downRightFolder = newFolderName;
                  });
                }
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.warmWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'CREATE',
                style: AppTypography.label(10, weight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> folderOptions = <String>{
      'Trash',
      ..._deckState.folders.map((f) => f.name),
    }.toList();

    return Dialog(
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.sand, width: 1.5),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'SWIPE DESTINATIONS',
              style: AppTypography.label(9, color: AppColors.terracotta, weight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Map Gestures',
              style: AppTypography.display(22, weight: FontWeight.bold, color: AppColors.ink),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Choose what folders swiping in each direction will move assets to.',
              textAlign: TextAlign.center,
              style: AppTypography.body(13, color: AppColors.textLight),
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.sand, height: 1),
            const SizedBox(height: 16),

            // Scrollable directions list to prevent screen overflows
            Flexible(
              child: SizedBox(
                height: 280,
                child: Scrollbar(
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildDirectionRow(
                            direction: SwipeDirection.left,
                            icon: Icons.arrow_back_rounded,
                            value: _leftFolder,
                            options: folderOptions,
                            onChanged: (val) {
                              if (val == '+ Create New Folder...') {
                                _showCreateFolderDialog(context, SwipeDirection.left);
                              } else if (val != null) {
                                setState(() => _leftFolder = val);
                              }
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildDirectionRow(
                            direction: SwipeDirection.right,
                            icon: Icons.arrow_forward_rounded,
                            value: _rightFolder,
                            options: folderOptions,
                            onChanged: (val) {
                              if (val == '+ Create New Folder...') {
                                _showCreateFolderDialog(context, SwipeDirection.right);
                              } else if (val != null) {
                                setState(() => _rightFolder = val);
                              }
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildDirectionRow(
                            direction: SwipeDirection.up,
                            icon: Icons.arrow_upward_rounded,
                            value: _upFolder,
                            options: folderOptions,
                            onChanged: (val) {
                              if (val == '+ Create New Folder...') {
                                _showCreateFolderDialog(context, SwipeDirection.up);
                              } else if (val != null) {
                                setState(() => _upFolder = val);
                              }
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildDirectionRow(
                            direction: SwipeDirection.down,
                            icon: Icons.arrow_downward_rounded,
                            value: _downFolder,
                            options: folderOptions,
                            onChanged: (val) {
                              if (val == '+ Create New Folder...') {
                                _showCreateFolderDialog(context, SwipeDirection.down);
                              } else if (val != null) {
                                setState(() => _downFolder = val);
                              }
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildDirectionRow(
                            direction: SwipeDirection.upLeft,
                            icon: Icons.north_west_rounded,
                            value: _upLeftFolder,
                            options: folderOptions,
                            onChanged: (val) {
                              if (val == '+ Create New Folder...') {
                                _showCreateFolderDialog(context, SwipeDirection.upLeft);
                              } else if (val != null) {
                                setState(() => _upLeftFolder = val);
                              }
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildDirectionRow(
                            direction: SwipeDirection.upRight,
                            icon: Icons.north_east_rounded,
                            value: _upRightFolder,
                            options: folderOptions,
                            onChanged: (val) {
                              if (val == '+ Create New Folder...') {
                                _showCreateFolderDialog(context, SwipeDirection.upRight);
                              } else if (val != null) {
                                setState(() => _upRightFolder = val);
                              }
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildDirectionRow(
                            direction: SwipeDirection.downLeft,
                            icon: Icons.south_west_rounded,
                            value: _downLeftFolder,
                            options: folderOptions,
                            onChanged: (val) {
                              if (val == '+ Create New Folder...') {
                                _showCreateFolderDialog(context, SwipeDirection.downLeft);
                              } else if (val != null) {
                                setState(() => _downLeftFolder = val);
                              }
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildDirectionRow(
                            direction: SwipeDirection.downRight,
                            icon: Icons.south_east_rounded,
                            value: _downRightFolder,
                            options: folderOptions,
                            onChanged: (val) {
                              if (val == '+ Create New Folder...') {
                                _showCreateFolderDialog(context, SwipeDirection.downRight);
                              } else if (val != null) {
                                setState(() => _downRightFolder = val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: AppColors.sand),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'CANCEL',
                      style: AppTypography.label(11, color: AppColors.textLight, weight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _deckState.saveSwipeConfiguration(
                        left: _leftFolder,
                        right: _rightFolder,
                        up: _upFolder,
                        down: _downFolder,
                        upLeft: _upLeftFolder,
                        upRight: _upRightFolder,
                        downLeft: _downLeftFolder,
                        downRight: _downRightFolder,
                      );
                      _deckState.selectDeck(widget.deck);
                      Navigator.of(context).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      foregroundColor: AppColors.warmWhite,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'CONFIRM',
                      style: AppTypography.label(11, weight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectionRow({
    required SwipeDirection direction,
    required IconData icon,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    final dropdownItems = [
      '+ Create New Folder...',
      ...options,
      if (!options.contains(value)) value,
    ];

    return Row(
      children: [
        // Arrow Icon (Only arrow, no text)
        Container(
          width: 32,
          alignment: Alignment.centerLeft,
          child: Icon(icon, size: 20, color: AppColors.terracotta),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.warmWhite,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.sand, width: 1.2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                dropdownColor: AppColors.cream,
                icon: const Icon(Icons.arrow_drop_down, color: AppColors.tan, size: 18),
                style: AppTypography.body(13, color: AppColors.ink),
                onChanged: onChanged,
                items: dropdownItems.map((String opt) {
                  final isNewFolderOpt = opt == '+ Create New Folder...';
                  return DropdownMenuItem<String>(
                    value: opt,
                    child: Text(
                      opt,
                      style: isNewFolderOpt 
                          ? AppTypography.label(11, color: AppColors.terracotta, weight: FontWeight.bold)
                          : AppTypography.body(12, color: AppColors.ink),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
