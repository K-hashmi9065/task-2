import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/activity_entity.dart';
import '../../domain/repositories/activity_repository.dart';

class ActivityRepositoryImpl implements ActivityRepository {
  final FirebaseFirestore _firestore;

  ActivityRepositoryImpl(this._firestore);

  Map<String, dynamic> _prepare(String id, Map<String, dynamic> data) {
    final result = data.map((k, v) {
      if (v is Timestamp) return MapEntry(k, v.toDate().toIso8601String());
      return MapEntry(k, v);
    });
    result['id'] = id;
    return result;
  }

  /// Admin: all activities (last 100, newest first)
  @override
  Stream<List<ActivityEntity>> watchActivities() {
    return _firestore
        .collection('activities')
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .handleError((e) => logger.e('watchActivities: $e'))
        .map(
          (snap) => snap.docs
              .map((d) => ActivityEntity.fromJson(_prepare(d.id, d.data())))
              .toList(),
        );
  }

  /// Staff: activities for their own userId (legacy, kept for compatibility)
  @override
  Stream<List<ActivityEntity>> watchUserActivities(String userId) {
    return _firestore
        .collection('activities')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .handleError((e) => logger.e('watchUserActivities: $e'))
        .map(
          (snap) => snap.docs
              .map((d) => ActivityEntity.fromJson(_prepare(d.id, d.data())))
              .toList(),
        );
  }

  /// Staff: all activities on tasks assigned to them (by taskId list).
  /// Firestore whereIn supports up to 30 values; we chunk if needed.
  @override
  Stream<List<ActivityEntity>> watchTaskActivities(List<String> taskIds) {
    if (taskIds.isEmpty) return Stream.value([]);

    // Split into chunks of 30 (Firestore whereIn limit)
    final chunks = <List<String>>[];
    for (var i = 0; i < taskIds.length; i += 30) {
      chunks.add(
        taskIds.sublist(i, i + 30 > taskIds.length ? taskIds.length : i + 30),
      );
    }

    // Combine all chunk streams into one merged stream
    final streams = chunks.map(
      (chunk) => _firestore
          .collection('activities')
          .where('taskId', whereIn: chunk)
          .orderBy('timestamp', descending: true)
          .limit(50)
          .snapshots()
          .handleError((e) => logger.e('watchTaskActivities chunk: $e'))
          .map(
            (snap) => snap.docs
                .map((d) => ActivityEntity.fromJson(_prepare(d.id, d.data())))
                .toList(),
          ),
    );

    if (streams.length == 1) return streams.first;

    // Merge multiple chunk streams — collect latest value from each
    return _mergeActivityStreams(streams.toList());
  }

  /// Merges a list of activity streams, keeping each stream's latest value
  /// and concatenating them sorted by timestamp descending.
  Stream<List<ActivityEntity>> _mergeActivityStreams(
    List<Stream<List<ActivityEntity>>> streams,
  ) {
    final latestValues = List<List<ActivityEntity>>.filled(
      streams.length,
      [],
      growable: false,
    );
    late final StreamController<List<ActivityEntity>> controller;
    final subscriptions = <StreamSubscription<List<ActivityEntity>>>[];

    void emit() {
      final merged = latestValues.expand((l) => l).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      controller.add(merged);
    }

    controller = StreamController<List<ActivityEntity>>(
      onListen: () {
        for (var i = 0; i < streams.length; i++) {
          final sub = streams[i].listen((data) {
            latestValues[i] = data;
            emit();
          }, onError: controller.addError);
          subscriptions.add(sub);
        }
      },
      onCancel: () {
        for (final sub in subscriptions) {
          sub.cancel();
        }
      },
    );

    return controller.stream;
  }
}
