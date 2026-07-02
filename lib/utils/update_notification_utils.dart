import '/backend/backend.dart';

DateTime? parseUpdateNotificationDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) {
    if (value > 1000000000000) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return DateTime.fromMillisecondsSinceEpoch(value * 1000);
  }
  if (value is String && value.trim().isNotEmpty) {
    final asInt = int.tryParse(value.trim());
    if (asInt != null) {
      if (asInt > 1000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(asInt);
      }
      return DateTime.fromMillisecondsSinceEpoch(asInt * 1000);
    }
    return DateTime.tryParse(value.trim());
  }
  return null;
}

DateTime? _readDateFromData(Map<String, dynamic> data, List<String> keys) {
  for (final key in keys) {
    final date = parseUpdateNotificationDate(data[key]);
    if (date != null) {
      return date;
    }
  }
  return null;
}

bool _isInvalidPublicStatus(String status) {
  const invalidStatuses = <String>{
    'inactive',
    'cancelled',
    'canceled',
    'removed',
    'deleted',
    'expired',
    'cancel_pending',
    'cancel_scheduled',
    'pause_pending',
    'pause_scheduled',
    'rejected',
    'archived',
    'draft',
  };
  return invalidStatuses.contains(status);
}

bool _isStillActiveUpdatePayload(Map<String, dynamic> data, DateTime now) {
  if (data['isActive'] != true) return false;
  final expiresAt = parseUpdateNotificationDate(data['expiresAt']);
  if (expiresAt != null && !expiresAt.isAfter(now)) {
    return false;
  }
  return true;
}

bool _isActiveEventPayload(Map<String, dynamic> data, DateTime now) {
  final status = (data['status'] ?? '').toString().toLowerCase().trim();
  final isActiveFlag = data['isActive'];
  final isPublic = data['publico'] == true;

  if (isActiveFlag is bool && !isActiveFlag) {
    return false;
  }
  if (!isPublic) {
    return false;
  }
  if (status.isNotEmpty && _isInvalidPublicStatus(status)) {
    return false;
  }

  final endDate = _readDateFromData(data, const [
    'endDateTime',
    'archiveUntil',
    'expiresAt',
    'expirationDate',
    'expiryDate',
  ]);

  if (endDate != null && !endDate.isAfter(now)) {
    return false;
  }

  return true;
}

bool _isActiveBusinessPayload(Map<String, dynamic> data) {
  final status = (data['status'] ?? '').toString().toLowerCase().trim();
  final isActiveFlag = data['isActive'];
  final isPublic = data['publico'] == true;

  if (isActiveFlag is bool && !isActiveFlag) {
    return false;
  }
  if (!isPublic) {
    return false;
  }
  if (status.isNotEmpty && _isInvalidPublicStatus(status)) {
    return false;
  }

  return true;
}

Future<bool> isStaleUpdateNotificationDoc(
  QueryDocumentSnapshot<Map<String, dynamic>> notificationDoc,
) async {
  final now = DateTime.now();
  final data = notificationDoc.data();
  final updateRef = data['updateRef'] as DocumentReference?;
  if (updateRef == null) {
    return true;
  }

  final updateSnapshot = await updateRef.get();
  if (!updateSnapshot.exists) {
    return true;
  }

  final updateData =
      (updateSnapshot.data() as Map<String, dynamic>? ?? <String, dynamic>{});
  if (!_isStillActiveUpdatePayload(updateData, now)) {
    return true;
  }

  final eventRef =
      (updateData['eventRef'] ?? data['eventRef']) as DocumentReference?;
  if (eventRef != null) {
    final eventSnapshot = await eventRef.get();
    if (!eventSnapshot.exists) {
      return true;
    }
    final eventData =
        (eventSnapshot.data() as Map<String, dynamic>? ?? <String, dynamic>{});
    return !_isActiveEventPayload(eventData, now);
  }

  final businessRef = (updateData['businessRef'] ??
      data['businessRef'] ??
      data['profRef']) as DocumentReference?;
  if (businessRef != null) {
    final businessSnapshot = await businessRef.get();
    if (!businessSnapshot.exists) {
      return true;
    }
    final businessData = (businessSnapshot.data() as Map<String, dynamic>? ??
        <String, dynamic>{});
    return !_isActiveBusinessPayload(businessData);
  }

  return false;
}

Future<void> cleanupStaleUpdateNotifications({
  required List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  required Set<String> inProgressPaths,
  void Function(String message)? onError,
}) async {
  await Future.wait(
    docs.map((doc) async {
      if (inProgressPaths.contains(doc.reference.path)) {
        return;
      }
      inProgressPaths.add(doc.reference.path);
      try {
        if (await isStaleUpdateNotificationDoc(doc)) {
          await doc.reference.delete();
        }
      } catch (error) {
        onError?.call(
          '[UpdateNotifications] cleanup failed for ${doc.reference.path}: $error',
        );
      } finally {
        inProgressPaths.remove(doc.reference.path);
      }
    }),
  );
}
