import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/item.dart';
import 'project_media.dart';

late final Map<String, Item> itemsBySlug;
late final Iterable<Item> chronologicalItems;
late final Map<String, List<ProjectMedia>> mediaByProject;

Future<void> loadProjects() async {
  final catalog =
      jsonDecode(await rootBundle.loadString('assets/projects.json')) as List;
  final items = <Item>[];
  final media = <String, List<ProjectMedia>>{};
  for (final entry in catalog.cast<Map<String, dynamic>>()) {
    final slug = entry['slug'] as String;
    items.add(
      Item(
        slug: slug,
        title: entry['title'] as String,
        cat: Cat.values.byName(entry['category'] as String),
        year: entry['year'] as String,
        sortDate: entry['sortDate'] as int?,
        role: entry['role'] as String,
        summary: entry['summary'] as String,
        tags: (entry['tags'] as List).cast<String>(),
        status: switch (entry['status']) {
          final String value => ProjectStatus.values.byName(value),
          _ => null,
        },
        note: entry['note'] as String?,
        avatar: entry['avatar'] as String?,
        avatarIcon: entry['avatarIcon'] == 'hexagon'
            ? Icons.hexagon_outlined
            : null,
        avatarBackground: entry['avatarBackground'] == 'black'
            ? Colors.black
            : null,
        cover: entry['cover'] as String?,
        link: entry['link'] as String?,
        linkLabel: entry['linkLabel'] as String? ?? 'Open the project',
        presentationUrl: entry['presentationUrl'] as String?,
        supportingLinks: (entry['supportingLinks'] as Map)
            .cast<String, String>(),
        sections: (entry['sections'] as Map).cast<String, String>(),
      ),
    );
    media[slug] = [
      for (final asset
          in (entry['gallery'] as List).cast<Map<String, dynamic>>())
        ProjectMedia(
          asset['file'] as String,
          asset['caption'] as String,
          hasVideo: asset['hasVideo'] == true,
        ),
    ];
  }
  itemsBySlug = {for (final item in items) item.slug: item};
  chronologicalItems = newestFirst(items);
  mediaByProject = media;
}

Iterable<Item> newestFirst(Iterable<Item> entries) {
  final ranked = entries.indexed.toList()
    ..sort((a, b) {
      final byDate = b.$2.chronologicalOrder.compareTo(a.$2.chronologicalOrder);
      return byDate == 0 ? a.$1.compareTo(b.$1) : byDate;
    });
  return ranked.map((entry) => entry.$2);
}
