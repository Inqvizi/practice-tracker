import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Status of a practice entry.
enum PracticeStatus {
  inProgress('In progress'),
  done('Done');

  final String label;
  const PracticeStatus(this.label);

  /// Resolves [PracticeStatus] from stored enum name, defaulting to [inProgress].
  static PracticeStatus fromName(String name) {
    for (final value in PracticeStatus.values) {
      if (value.name == name) return value;
    }
    return PracticeStatus.inProgress;
  }
}

/// Data model representing a single student practice diary entry.
class PracticeEntry extends Equatable {
  final String id;
  final DateTime date;
  final String title;
  final String description;
  final double hours;
  final List<String> skills;
  final PracticeStatus status;

  const PracticeEntry({
    required this.id,
    required this.date,
    required this.title,
    required this.description,
    required this.hours,
    required this.skills,
    required this.status,
  });

  static const _monthAbbreviations = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// Formats [date] as `'MMM d, yyyy'` (e.g. `'May 24, 2025'`).
  String get formattedDate =>
      '${_monthAbbreviations[date.month - 1]} ${date.day}, ${date.year}';

  PracticeEntry copyWith({
    String? id,
    DateTime? date,
    String? title,
    String? description,
    double? hours,
    List<String>? skills,
    PracticeStatus? status,
  }) {
    return PracticeEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      description: description ?? this.description,
      hours: hours ?? this.hours,
      skills: skills ?? this.skills,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'title': title,
      'description': description,
      'hours': hours,
      'skills': skills,
      'status': status.name,
    };
  }

  factory PracticeEntry.fromJson(Map<String, dynamic> json) {
    return PracticeEntry(
      id: json['id'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      hours: (json['hours'] as num?)?.toDouble() ?? 0.0,
      skills: List<String>.from(json['skills'] as List<dynamic>? ?? const []),
      status: PracticeStatus.fromName(json['status'] as String? ?? ''),
    );
  }

  /// Serializes this entry into a Cloud Firestore document payload.
  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'title': title,
      'description': description,
      'hours': hours,
      'skills': skills,
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Creates a [PracticeEntry] from a Cloud Firestore document [data] map and [id].
  factory PracticeEntry.fromFirestore(Map<String, dynamic> data, String id) {
    final rawDate = data['date'];
    DateTime parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    return PracticeEntry(
      id: id,
      date: parsedDate,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      hours: (data['hours'] as num?)?.toDouble() ?? 0.0,
      skills: List<String>.from(data['skills'] as List<dynamic>? ?? const []),
      status: PracticeStatus.fromName(data['status'] as String? ?? ''),
    );
  }

  @override
  List<Object?> get props => [id, date, title, description, hours, skills, status];
}
