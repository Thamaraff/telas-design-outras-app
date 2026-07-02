int currentEventPublicationTrialMonths({DateTime? now}) {
  return isEventPublicationPromoActive(now: now) ? 3 : 0;
}

bool isEventPublicationPromoActive({DateTime? now}) {
  final current = now ?? DateTime.now().toUtc();
  return !current.isBefore(_eventPublicationPromoStart) &&
      !current.isAfter(_eventPublicationPromoEnd);
}

DateTime get eventPublicationPromoStart => _eventPublicationPromoStart;
DateTime get eventPublicationPromoEnd => _eventPublicationPromoEnd;

final DateTime _eventPublicationPromoStart = DateTime.utc(2026, 6, 14);
final DateTime _eventPublicationPromoEnd =
    DateTime.utc(2026, 10, 31, 23, 59, 59);
