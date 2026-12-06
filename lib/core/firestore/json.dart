import 'package:cloud_firestore/cloud_firestore.dart';

/// Small helpers for reading loosely-typed Firestore maps.
typedef Json = Map<String, Object?>;

DateTime? readDate(Object? v) => switch (v) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  _ => null,
};

Timestamp? writeDate(DateTime? d) => d == null ? null : Timestamp.fromDate(d);

int readInt(Object? v, [int fallback = 0]) => (v as num?)?.toInt() ?? fallback;

T readEnum<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.firstWhere((e) => e.name == name, orElse: () => fallback);
