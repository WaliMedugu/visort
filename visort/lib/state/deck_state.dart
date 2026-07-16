import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../models/deck.dart';
import '../theme/app_theme.dart';

class PendingAction {
  final MediaItem item;
  final SwipeDirection direction;
  final String destination;

  PendingAction({
    required this.item,
    required this.direction,
    required this.destination,
  });
}

class DeckState extends ChangeNotifier {
  // Singleton pattern for easy global access
  static final DeckState _instance = DeckState._internal();
  factory DeckState() => _instance;
  DeckState._internal() {
    _initializeDecks();
  }

  final List<PendingAction> _pendingActions = [];
  List<PendingAction> get pendingActions => _pendingActions;

  Deck? _selectedDeck;
  Deck? get selectedDeck => _selectedDeck;

  List<Deck> _allDecks = [];
  List<Deck> get allDecks => _allDecks;

  List<Deck> get folders => _allDecks.where((d) => d.source == DeckSource.folder).toList();
  List<Deck> get months => _allDecks.where((d) => d.source == DeckSource.month).toList();
  List<Deck> get curated => _allDecks.where((d) => d.source == DeckSource.curated).toList();

  // Multi-select chain indices
  final List<int> _selectedChainIndices = [];
  List<int> get selectedChainIndices => _selectedChainIndices;

  bool _hasRealDecks = false;
  bool get hasRealDecks => _hasRealDecks;

  void selectDeck(Deck deck) {
    // Clone items so we can sort them without mutating the original template
    final clonedItems = deck.items.map((item) => item.copyWith()).toList();
    _selectedDeck = Deck(
      id: deck.id,
      name: deck.name,
      source: deck.source,
      coverImageUrl: deck.coverImageUrl,
      items: clonedItems,
    );
    _selectedChainIndices.clear();
    notifyListeners();
  }

  void deselectDeck() {
    _selectedDeck = null;
    _selectedChainIndices.clear();
    notifyListeners();
  }

  void sortItem(String itemId, String destination) {
    if (_selectedDeck == null) return;
    
    final itemIndex = _selectedDeck!.items.indexWhere((item) => item.id == itemId);
    if (itemIndex != -1) {
      _selectedDeck!.items[itemIndex].isSorted = true;
      _selectedDeck!.items[itemIndex].sortedTo = destination;
      notifyListeners();
    }
  }

  void rewindToItem(String itemId) {
    if (_selectedDeck == null) return;
    final index = _selectedDeck!.items.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      for (int i = index; i < _selectedDeck!.items.length; i++) {
        _selectedDeck!.items[i].isSorted = false;
        _selectedDeck!.items[i].sortedTo = null;
      }
      _selectedChainIndices.clear();
      notifyListeners();
    }
  }

  void fastForwardToItem(String itemId, {String defaultDestination = 'Trash'}) {
    if (_selectedDeck == null) return;
    final targetIndex = _selectedDeck!.items.indexWhere((item) => item.id == itemId);
    if (targetIndex != -1) {
      for (int i = 0; i < targetIndex; i++) {
        if (!_selectedDeck!.items[i].isSorted) {
          _selectedDeck!.items[i].isSorted = true;
          _selectedDeck!.items[i].sortedTo = defaultDestination;
        }
      }
      _selectedChainIndices.clear();
      notifyListeners();
    }
  }

  void resetCurrentDeck() {
    if (_selectedDeck == null) return;
    
    for (var item in _selectedDeck!.items) {
      item.isSorted = false;
      item.sortedTo = null;
    }
    _selectedChainIndices.clear();
    notifyListeners();
  }

  // Chaining methods
  void toggleChainItem(int index) {
    if (_selectedChainIndices.contains(index)) {
      _selectedChainIndices.remove(index);
    } else {
      _selectedChainIndices.add(index);
    }
    notifyListeners();
  }

  void clearChain() {
    _selectedChainIndices.clear();
    notifyListeners();
  }

  // Dynamic swipe mappings: Direction -> Album/Folder name
  final Map<SwipeDirection, String> _directionMappings = {
    SwipeDirection.left: 'Trash',
    SwipeDirection.right: 'Trash',
    SwipeDirection.up: 'Trash',
    SwipeDirection.down: 'Trash',
    SwipeDirection.upLeft: 'Trash',
    SwipeDirection.upRight: 'Trash',
    SwipeDirection.downLeft: 'Trash',
    SwipeDirection.downRight: 'Trash',
  };
  Map<SwipeDirection, String> get directionMappings => _directionMappings;

  void saveSwipeConfiguration({
    required String left,
    required String right,
    required String up,
    required String down,
    required String upLeft,
    required String upRight,
    required String downLeft,
    required String downRight,
  }) {
    _directionMappings[SwipeDirection.left] = left;
    _directionMappings[SwipeDirection.right] = right;
    _directionMappings[SwipeDirection.up] = up;
    _directionMappings[SwipeDirection.down] = down;
    _directionMappings[SwipeDirection.upLeft] = upLeft;
    _directionMappings[SwipeDirection.upRight] = upRight;
    _directionMappings[SwipeDirection.downLeft] = downLeft;
    _directionMappings[SwipeDirection.downRight] = downRight;
    notifyListeners();
  }

  void addVirtualFolder(String folderName) {
    final exists = _allDecks.any((d) => d.source == DeckSource.folder && d.name.toLowerCase() == folderName.toLowerCase());
    if (!exists) {
      _allDecks.insert(0, Deck(
        id: 'virtual_f_${folderName.toLowerCase().replaceAll(' ', '_')}',
        name: folderName,
        source: DeckSource.folder,
        coverImageUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=400&auto=format&fit=crop',
        items: [],
      ));
      notifyListeners();
    }
  }

  Future<void> moveAsset(MediaItem item, SwipeDirection direction) async {
    final destination = _directionMappings[direction];
    if (destination == null) return;

    // 1. Logical move in memory state
    sortItem(item.id, destination);

    // 2. Queue the action for physical processing later
    _pendingActions.add(PendingAction(
      item: item,
      direction: direction,
      destination: destination,
    ));
    notifyListeners();
  }

  void undoLastAction() {
    if (_pendingActions.isEmpty) return;

    final lastAction = _pendingActions.removeLast();

    // Revert logical sort state
    if (_selectedDeck != null) {
      final index = _selectedDeck!.items.indexWhere((item) => item.id == lastAction.item.id);
      if (index != -1) {
        _selectedDeck!.items[index].isSorted = false;
        _selectedDeck!.items[index].sortedTo = null;
      }
    }

    _selectedChainIndices.clear();
    notifyListeners();
  }

  void discardPendingActions() {
    if (_pendingActions.isEmpty) return;

    // Revert all logical sort states
    if (_selectedDeck != null) {
      for (var action in _pendingActions) {
        final index = _selectedDeck!.items.indexWhere((item) => item.id == action.item.id);
        if (index != -1) {
          _selectedDeck!.items[index].isSorted = false;
          _selectedDeck!.items[index].sortedTo = null;
        }
      }
    }

    _pendingActions.clear();
    _selectedChainIndices.clear();
    notifyListeners();
  }

  Future<bool> commitPendingActions() async {
    if (_pendingActions.isEmpty) return true;

    try {
      final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList(
        type: RequestType.common,
      );

      // Try to identify the source album
      AssetPathEntity? sourcePath;
      final currentDeck = selectedDeck;
      if (currentDeck != null && currentDeck.id.startsWith('real_f_')) {
        final sourcePathId = currentDeck.id.replaceFirst('real_f_', '');
        for (var p in paths) {
          if (p.id == sourcePathId) {
            sourcePath = p;
            break;
          }
        }
      }

      final List<String> assetIdsToDelete = [];

      for (var action in _pendingActions) {
        final item = action.item;
        final destination = action.destination;

        if (item.asset == null) {
          continue;
        }

        final asset = item.asset!;

        if (destination.toLowerCase() == 'trash') {
          assetIdsToDelete.add(asset.id);
          continue;
        }

        AssetPathEntity? targetPath;
        for (var p in paths) {
          if (p.name.toLowerCase() == destination.toLowerCase()) {
            targetPath = p;
            break;
          }
        }

        if (targetPath != null) {
          if (sourcePath != null && sourcePath.id == targetPath.id) {
            continue;
          }

          try {
            await PhotoManager.editor.copyAssetToPath(
              asset: asset,
              pathEntity: targetPath,
            );
            
            if (sourcePath != null) {
              if (Platform.isIOS) {
                await PhotoManager.editor.darwin.removeInAlbum(asset, sourcePath);
              } else if (Platform.isAndroid) {
                assetIdsToDelete.add(asset.id);
              }
            }
          } catch (e) {
            debugPrint('Failed to copy to existing album: $e');
            if (Platform.isAndroid) {
              final success = await _fallbackSaveOnly(asset, destination);
              if (success) {
                assetIdsToDelete.add(asset.id);
              }
            }
          }
        } else {
          if (Platform.isIOS) {
            targetPath = await PhotoManager.editor.darwin.createAlbum(destination);
            if (targetPath != null) {
              await PhotoManager.editor.copyAssetToPath(
                asset: asset,
                pathEntity: targetPath,
              );
              if (sourcePath != null) {
                await PhotoManager.editor.darwin.removeInAlbum(asset, sourcePath);
              }
            }
          } else if (Platform.isAndroid) {
            final success = await _fallbackSaveOnly(asset, destination);
            if (success) {
              assetIdsToDelete.add(asset.id);
            }
          }
        }
      }

      // Perform all deletes at once
      if (assetIdsToDelete.isNotEmpty) {
        final List<String> deletedIds = await PhotoManager.editor.deleteWithIds(assetIdsToDelete);
        if (deletedIds.isEmpty) {
          // User cancelled the permission prompt
          return false;
        }
      }

      _pendingActions.clear();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error committing pending actions: $e');
      return false;
    }
  }

  Future<bool> _fallbackSaveOnly(AssetEntity asset, String destination) async {
    try {
      final file = await asset.file;
      if (file != null) {
        AssetEntity? newAsset;
        if (asset.type == AssetType.image) {
          final bytes = await file.readAsBytes();
          newAsset = await PhotoManager.editor.saveImage(
            bytes,
            filename: asset.title ?? 'image_${DateTime.now().millisecondsSinceEpoch}.jpg',
            relativePath: 'DCIM/$destination',
          );
        } else if (asset.type == AssetType.video) {
          newAsset = await PhotoManager.editor.saveVideo(
            file,
            title: asset.title ?? 'video_${DateTime.now().millisecondsSinceEpoch}.mp4',
            relativePath: 'DCIM/$destination',
          );
        }
        return newAsset != null;
      }
    } catch (e) {
      debugPrint('Error in fallback save only: $e');
    }
    return false;
  }

  MediaItem _mapAssetToMediaItem(AssetEntity asset) {
    final title = asset.title?.isNotEmpty == true ? asset.title! : 'Image ${asset.id}';
    final createDate = asset.createDateTime;
    final months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    final dateStr = '${months[createDate.month - 1]} ${createDate.year}';
    
    // Generate deterministic warm brand colors based on asset id
    final colorPalette = [
      [AppColors.terracotta, AppColors.sand],
      [AppColors.rust, AppColors.tan],
      [AppColors.brown, AppColors.sand],
      [AppColors.tan, AppColors.warmWhite],
    ];
    final colors = colorPalette[asset.id.hashCode % colorPalette.length];

    return MediaItem(
      id: asset.id,
      imageUrl: '',
      title: title,
      location: 'Local gallery',
      date: dateStr,
      color1: colors[0],
      color2: colors[1],
      asset: asset,
      width: asset.width.toDouble(),
      height: asset.height.toDouble(),
    );
  }

  Future<bool> scanLocalStorage() async {
    try {
      final PermissionState ps = await PhotoManager.requestPermissionExtend();
      if (!ps.isAuth && !ps.hasAccess) {
        return false;
      }

      // Query all albums
      final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList(
        type: RequestType.common,
      );

      final List<Deck> realFolders = [];
      final List<Deck> realMonths = [];

      // 1. Folders (Albums)
      for (var path in paths) {
        final int assetCount = await path.assetCountAsync;
        if (assetCount == 0) continue;

        // Fetch first 100 assets
        final List<AssetEntity> assets = await path.getAssetListRange(start: 0, end: 100);
        final filteredAssets = assets.where((a) => a.type == AssetType.image || a.type == AssetType.video).toList();
        if (filteredAssets.isEmpty) continue;

        final items = filteredAssets.map((a) => _mapAssetToMediaItem(a)).toList();
        realFolders.add(Deck(
          id: 'real_f_${path.id}',
          name: path.name.isNotEmpty ? path.name : 'Album',
          source: DeckSource.folder,
          coverImageUrl: '',
          items: items,
        ));
      }

      // 2. Months Grouping from "All Photos / Recent" album
      final allPathIndex = paths.indexWhere((p) => p.isAll);
      final AssetPathEntity? allPath = allPathIndex != -1 ? paths[allPathIndex] : (paths.isNotEmpty ? paths.first : null);
      
      if (allPath != null) {
        // Fetch up to 400 recent assets
        final List<AssetEntity> recentAssets = await allPath.getAssetListRange(start: 0, end: 400);
        final filteredRecent = recentAssets.where((a) => a.type == AssetType.image || a.type == AssetType.video).toList();
        
        final Map<String, List<AssetEntity>> groupedByMonth = {};
        final monthNames = [
          'January', 'February', 'March', 'April', 'May', 'June',
          'July', 'August', 'September', 'October', 'November', 'December'
        ];

        for (var asset in filteredRecent) {
          final date = asset.createDateTime;
          final key = '${monthNames[date.month - 1]} ${date.year}';
          groupedByMonth.putIfAbsent(key, () => []).add(asset);
        }

        groupedByMonth.forEach((monthName, assets) {
          final items = assets.map((a) => _mapAssetToMediaItem(a)).toList();
          realMonths.add(Deck(
            id: 'real_m_${monthName.replaceAll(' ', '_')}',
            name: monthName,
            source: DeckSource.month,
            coverImageUrl: '',
            items: items,
          ));
        });
      }

      final curatedDecks = _allDecks.where((d) => d.source == DeckSource.curated).toList();
      _allDecks = [
        ...realFolders,
        ...realMonths,
        ...curatedDecks,
      ];
      _hasRealDecks = true;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error scanning local storage: $e');
      return false;
    }
  }

  void _initializeDecks() {
    // Curated editorial images with matching color palettes
    final mediaTemplates = [
      MediaItem(
        id: 'm1',
        imageUrl: 'https://images.unsplash.com/photo-1505252585461-04db1eb84625?w=600&auto=format&fit=crop',
        title: 'Oatmeal Textures',
        location: 'Kyoto, Japan',
        date: 'OCT 2026',
        color1: AppColors.tan,
        color2: AppColors.sand,
        width: 600,
        height: 400,
      ),
      MediaItem(
        id: 'm2',
        imageUrl: 'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?w=600&auto=format&fit=crop',
        title: 'Terracotta Facade',
        location: 'Marrakech, Morocco',
        date: 'NOV 2026',
        color1: AppColors.terracotta,
        color2: AppColors.rust,
        width: 400,
        height: 600,
      ),
      MediaItem(
        id: 'm3',
        imageUrl: 'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?w=600&auto=format&fit=crop',
        title: 'Earthy Ceramics',
        location: 'Fajance, France',
        date: 'DEC 2026',
        color1: AppColors.brown,
        color2: AppColors.tan,
        width: 400,
        height: 600,
      ),
      MediaItem(
        id: 'm4',
        imageUrl: 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=600&auto=format&fit=crop',
        title: 'Concrete Shadows',
        location: 'Berlin, Germany',
        date: 'JAN 2027',
        color1: AppColors.dark,
        color2: AppColors.sand,
        width: 600,
        height: 400,
      ),
      MediaItem(
        id: 'm5',
        imageUrl: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=600&auto=format&fit=crop',
        title: 'Linen & Shadow',
        location: 'Milano, Italy',
        date: 'FEB 2027',
        color1: AppColors.sand,
        color2: AppColors.warmWhite,
        width: 400,
        height: 600,
      ),
      MediaItem(
        id: 'm6',
        imageUrl: 'https://images.unsplash.com/photo-1612196808214-b8e1d6145a8c?w=600&auto=format&fit=crop',
        title: 'Rustic Pots',
        location: 'Athens, Greece',
        date: 'MAR 2027',
        color1: AppColors.brown,
        color2: AppColors.terracotta,
        width: 600,
        height: 400,
      ),
      MediaItem(
        id: 'm7',
        imageUrl: 'https://images.unsplash.com/photo-1509316975850-ff9c5edd0cd9?w=600&auto=format&fit=crop',
        title: 'Sand Dunes',
        location: 'Namib, Namibia',
        date: 'APR 2027',
        color1: AppColors.tan,
        color2: AppColors.rust,
        width: 600,
        height: 400,
      ),
      MediaItem(
        id: 'm8',
        imageUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
        title: 'Minimalist Bee',
        location: 'Copenhagen, Denmark',
        date: 'MAY 2027',
        color1: AppColors.sand,
        color2: AppColors.tan,
        width: 600,
        height: 400,
      ),
    ];

    _allDecks = [
      // FOLDERS
      Deck(
        id: 'f_camera',
        name: 'Camera Roll',
        source: DeckSource.folder,
        coverImageUrl: 'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?w=400&auto=format&fit=crop',
        items: [
          mediaTemplates[0].copyWith(id: 'cam_1', title: 'Captured Moment 01'),
          mediaTemplates[1].copyWith(id: 'cam_2', title: 'Terracotta Detail'),
          mediaTemplates[2].copyWith(id: 'cam_3', title: 'Clay Study'),
          mediaTemplates[5].copyWith(id: 'cam_4', title: 'Vase Textures'),
          mediaTemplates[6].copyWith(id: 'cam_5', title: 'Golden Sands'),
        ],
      ),
      Deck(
        id: 'f_screenshots',
        name: 'Screenshots',
        source: DeckSource.folder,
        coverImageUrl: 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=400&auto=format&fit=crop',
        items: [
          mediaTemplates[3].copyWith(id: 'sc_1', title: 'Layout Screenshot'),
          mediaTemplates[4].copyWith(id: 'sc_2', title: 'Design Inspiration'),
          mediaTemplates[7].copyWith(id: 'sc_3', title: 'Interface Draft'),
        ],
      ),
      Deck(
        id: 'f_downloads',
        name: 'Downloads',
        source: DeckSource.folder,
        coverImageUrl: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=400&auto=format&fit=crop',
        items: [
          mediaTemplates[1].copyWith(id: 'dl_1', title: 'Downloaded Facade'),
          mediaTemplates[5].copyWith(id: 'dl_2', title: 'Ceramics Guide'),
          mediaTemplates[0].copyWith(id: 'dl_3', title: 'Textured Background'),
          mediaTemplates[2].copyWith(id: 'dl_4', title: 'Sculpture Catalog'),
        ],
      ),
      Deck(
        id: 'f_inspiration',
        name: 'Inspiration Board',
        source: DeckSource.folder,
        coverImageUrl: 'https://images.unsplash.com/photo-1505252585461-04db1eb84625?w=400&auto=format&fit=crop',
        items: [
          mediaTemplates[0].copyWith(id: 'ins_1', title: 'Oatmeal & Soft Light'),
          mediaTemplates[1].copyWith(id: 'ins_2', title: 'Warm Plaster'),
          mediaTemplates[2].copyWith(id: 'ins_3', title: 'Editorial Still Life'),
          mediaTemplates[4].copyWith(id: 'ins_4', title: 'Drape & Shadows'),
          mediaTemplates[6].copyWith(id: 'ins_5', title: 'Dune Contours'),
          mediaTemplates[7].copyWith(id: 'ins_6', title: 'Arch Architectural'),
        ],
      ),

      // MONTHS
      Deck(
        id: 'm_june_2026',
        name: 'June 2026',
        source: DeckSource.month,
        coverImageUrl: 'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=400&auto=format&fit=crop',
        items: [
          mediaTemplates[4].copyWith(id: 'jun_1', date: 'JUN 2026', title: 'Early Summer Light'),
          mediaTemplates[5].copyWith(id: 'jun_2', date: 'JUN 2026', title: 'Terracotta Pots'),
          mediaTemplates[7].copyWith(id: 'jun_3', date: 'JUN 2026', title: 'Copenhagen Room'),
        ],
      ),
      Deck(
        id: 'm_may_2026',
        name: 'May 2026',
        source: DeckSource.month,
        coverImageUrl: 'https://images.unsplash.com/photo-1509316975850-ff9c5edd0cd9?w=400&auto=format&fit=crop',
        items: [
          mediaTemplates[6].copyWith(id: 'may_1', date: 'MAY 2026', title: 'Namib Contours'),
          mediaTemplates[0].copyWith(id: 'may_2', date: 'MAY 2026', title: 'Morning Table'),
          mediaTemplates[2].copyWith(id: 'may_3', date: 'MAY 2026', title: 'French Pottery'),
          mediaTemplates[3].copyWith(id: 'may_4', date: 'MAY 2026', title: 'Brutalist Contrast'),
        ],
      ),
      Deck(
        id: 'm_april_2026',
        name: 'April 2026',
        source: DeckSource.month,
        coverImageUrl: 'https://images.unsplash.com/photo-1612196808214-b8e1d6145a8c?w=400&auto=format&fit=crop',
        items: [
          mediaTemplates[1].copyWith(id: 'apr_1', date: 'APR 2026', title: 'Marrakech Shadow'),
          mediaTemplates[5].copyWith(id: 'apr_2', date: 'APR 2026', title: 'Greek Vessel'),
          mediaTemplates[4].copyWith(id: 'apr_3', date: 'APR 2026', title: 'Linen Drape'),
        ],
      ),

      // CURATED
      Deck(
        id: 'c_kyoto',
        name: 'Kyoto Wabi-Sabi',
        source: DeckSource.curated,
        coverImageUrl: 'https://images.unsplash.com/photo-1505252585461-04db1eb84625?w=400&auto=format&fit=crop',
        items: [
          mediaTemplates[0].copyWith(id: 'ky_1', title: 'Kyoto Textures', location: 'Kyoto, Japan'),
          mediaTemplates[2].copyWith(id: 'ky_2', title: 'Zen Ceramics', location: 'Uji, Japan'),
          mediaTemplates[4].copyWith(id: 'ky_3', title: 'Tatami Shadows', location: 'Kyoto, Japan'),
          mediaTemplates[7].copyWith(id: 'ky_4', title: 'Asymmetric Wood', location: 'Nara, Japan'),
        ],
      ),
      Deck(
        id: 'c_terracotta',
        name: 'Terracotta & Ochre',
        source: DeckSource.curated,
        coverImageUrl: 'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?w=400&auto=format&fit=crop',
        items: [
          mediaTemplates[1].copyWith(id: 'tc_1', title: 'Terracotta Facade', location: 'Marrakech, Morocco'),
          mediaTemplates[5].copyWith(id: 'tc_2', title: 'Rustic Clay Vessel', location: 'Athens, Greece'),
          mediaTemplates[6].copyWith(id: 'tc_3', title: 'Orange Sand Ripple', location: 'Namib Desert'),
        ],
      ),
    ];
  }
}
