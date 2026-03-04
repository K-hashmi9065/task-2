import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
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

    // Handle null or pending server timestamps
    if (result['timestamp'] == null || result['timestamp'] is! String) {
      result['timestamp'] = DateTime.now().toIso8601String();
    }

    return result;
  }

  /// Admin: all activities (last 100, newest first)
  /// Simple orderBy on a single field usually works without custom composite indexes.
  @override
  Stream<List<ActivityEntity>> watchActivities() {
    return _firestore
        .collection('activities')
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => ActivityEntity.fromJson(_prepare(d.id, d.data())))
              .toList(),
        );
  }

  /// Staff: activities for their own userId (legacy, kept for compatibility)
  /// Removed orderBy field from Firestore query to avoid composite index requirements.
  /// Sorting is handled in memory.
  @override
  Stream<List<ActivityEntity>> watchUserActivities(String userId) {
    return _firestore
        .collection('activities')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snap) =>
              snap.docs
                  .map((d) => ActivityEntity.fromJson(_prepare(d.id, d.data())))
                  .toList()
                ..sort((a, b) => b.timestamp.compareTo(a.timestamp)),
        );
  }

  /// Staff: all activities on tasks assigned to them (by taskId list).
  /// Firestore whereIn + orderBy requires a composite index.
  /// To avoid requiring the user to manually create indices, we fetch
  /// and sort/limit in memory.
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
          .snapshots()
          .map(
            (snap) => snap.docs
                .map((d) => ActivityEntity.fromJson(_prepare(d.id, d.data())))
                .toList(),
          ),
    );

    if (streams.length == 1) {
      // For a single stream, still sort in memory
      return streams.first.map((list) {
        final sorted = List<ActivityEntity>.from(list)
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        return sorted.length > 50 ? sorted.sublist(0, 50) : sorted;
      });
    }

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
      // Limit to 100 for performance
      final result = merged.length > 100 ? merged.sublist(0, 100) : merged;
      controller.add(result);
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
