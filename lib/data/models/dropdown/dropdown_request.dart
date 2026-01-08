
import 'package:equatable/equatable.dart';

class DropdownRequest extends Equatable {
  final String dropdownType;

  const DropdownRequest({required this.dropdownType});

  Map<String, dynamic> toJson() {
    return {
      'dropdownType': dropdownType,
    };
  }

  @override
  List<Object?> get props => [dropdownType];
}
