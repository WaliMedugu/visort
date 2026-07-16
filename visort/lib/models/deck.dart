import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

class MediaItem {
  final String id;
  final String imageUrl;
  final String title;
  final String location;
  final String date;
  final Color color1;
  final Color color2;
  final AssetEntity? asset;
  bool isSorted;
  String? sortedTo;
  final double? width;
  final double? height;

  MediaItem({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.location,
    required this.date,
    required this.color1,
    required this.color2,
    this.asset,
    this.isSorted = false,
    this.sortedTo,
    this.width,
    this.height,
  });

  MediaItem copyWith({
    String? id,
    String? imageUrl,
    String? title,
    String? location,
    String? date,
    Color? color1,
    Color? color2,
    AssetEntity? asset,
    bool? isSorted,
    String? sortedTo,
    double? width,
    double? height,
  }) {
    return MediaItem(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      title: title ?? this.title,
      location: location ?? this.location,
      date: date ?? this.date,
      color1: color1 ?? this.color1,
      color2: color2 ?? this.color2,
      asset: asset ?? this.asset,
      isSorted: isSorted ?? this.isSorted,
      sortedTo: sortedTo ?? this.sortedTo,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}

enum DeckSource {
  folder,
  month,
  curated,
}

class Deck {
  final String id;
  final String name;
  final DeckSource source;
  final String coverImageUrl;
  final List<MediaItem> items;

  Deck({
    required this.id,
    required this.name,
    required this.source,
    required this.coverImageUrl,
    required this.items,
  });

  int get unsortedCount => items.where((item) => !item.isSorted).length;
  int get totalCount => items.length;
}

enum SwipeDirection {
  left,
  right,
  up,
  down,
  upLeft,
  upRight,
  downLeft,
  downRight,
}
