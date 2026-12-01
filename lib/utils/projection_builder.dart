import '../models/hymn.dart';
import '../models/projection_slide.dart';

List<ProjectionSlide> buildProjectionSlides(
  Hymn hymn, {
  required bool showCover,
}) {
  final slides = <ProjectionSlide>[];

  if (showCover) {
    final credits = [
      if (hymn.author != null && hymn.author!.trim().isNotEmpty)
        'Autor: ${hymn.author}',
      if (hymn.translator != null && hymn.translator!.trim().isNotEmpty)
        'Traductor: ${hymn.translator}',
    ].join(' · ');

    slides.add(ProjectionSlide(
      kind: ProjectionSlideKind.cover,
      pillLabel: 'Portada',
      badge: 'Himno ${hymn.number}',
      title: hymn.title,
      subtitle: hymn.musicNote ?? '',
      credits: credits,
    ));
  }

  final content = hymn.content;
  HymnContentItem? firstChorus;
  for (final item in content) {
    if (item.type == 'chorus') {
      firstChorus = item;
      break;
    }
  }
  HymnContentItem? activeChorus = firstChorus;

  for (var i = 0; i < content.length; i++) {
    final item = content[i];
    if (item.type == 'chorus') {
      activeChorus = item;
      final prev = slides.isNotEmpty ? slides.last : null;
      if (prev == null ||
          prev.kind != ProjectionSlideKind.chorus ||
          prev.text != item.text) {
        slides.add(ProjectionSlide(
          kind: ProjectionSlideKind.chorus,
          pillLabel: 'Coro',
          badge: 'Coro',
          text: item.text,
        ));
      }
    } else if (item.type == 'stanza') {
      final numStr = (item.number ?? 0).toString();
      slides.add(ProjectionSlide(
        kind: ProjectionSlideKind.stanza,
        pillLabel: numStr,
        badge: 'Estrofa $numStr',
        text: item.text,
      ));

      final nextItem = (i + 1 < content.length) ? content[i + 1] : null;
      if (nextItem != null && nextItem.type == 'chorus') {
        activeChorus = nextItem;
      } else if (activeChorus != null) {
        slides.add(ProjectionSlide(
          kind: ProjectionSlideKind.chorus,
          pillLabel: 'Coro',
          badge: 'Coro',
          text: activeChorus.text,
        ));
      }
    } else if (item.type == 'coda') {
      slides.add(ProjectionSlide(
        kind: ProjectionSlideKind.coda,
        pillLabel: 'Final',
        badge: 'Final',
        text: item.text,
      ));
    }
  }

  if (slides.isEmpty) {
    slides.add(ProjectionSlide(
      kind: ProjectionSlideKind.cover,
      pillLabel: 'Portada',
      badge: 'Himno ${hymn.number}',
      title: hymn.title,
      subtitle: hymn.musicNote ?? '',
    ));
  }

  return slides;
}
