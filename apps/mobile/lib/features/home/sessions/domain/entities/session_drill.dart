class SessionDrill {
  final String uuid;
  final String sessionId;
  final String drillId;
  final int order;
  final Map<String, dynamic>? drill;

  const SessionDrill({
    required this.uuid,
    required this.sessionId,
    required this.drillId,
    required this.order,
    this.drill,
  });
}

