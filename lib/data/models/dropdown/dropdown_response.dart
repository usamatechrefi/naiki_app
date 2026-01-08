
import 'package:equatable/equatable.dart';

class DropdownResponse extends Equatable {
  final bool success;
  final String message;
  final List<DropdownItem> data;

  const DropdownResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory DropdownResponse.fromJson(Map<String, dynamic> json) {
    return DropdownResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((e) => DropdownItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class DropdownItem extends Equatable {
  final int id;
  final String label;
  final List<DropdownItem>? children;

  const DropdownItem({
    required this.id,
    required this.label,
    this.children,
  });

  factory DropdownItem.fromJson(Map<String, dynamic> json) {
    return DropdownItem(
      id: json['id'] as int? ?? 0,
      label: json['label'] as String? ?? '',
      children: (json['children'] as List<dynamic>?)
          ?.map((e) => DropdownItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, label, children];
}
