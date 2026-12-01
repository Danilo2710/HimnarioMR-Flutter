enum ProjectionSlideKind { cover, stanza, chorus, coda }

class ProjectionSlide {
  const ProjectionSlide({
    required this.kind,
    required this.pillLabel,
    required this.badge,
    this.title = '',
    this.subtitle = '',
    this.credits = '',
    this.text = '',
  });

  final ProjectionSlideKind kind;
  final String pillLabel;
  final String badge;
  final String title;
  final String subtitle;
  final String credits;
  final String text;
}
