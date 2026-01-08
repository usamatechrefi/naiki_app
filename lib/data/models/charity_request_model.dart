
import 'package:equatable/equatable.dart';

// Request Model (Creation)
class CreateCharityRequest extends Equatable {
  final int requestTypeId;
  final String story;
  final int targetAmount;
  final int cityId;
  final int? bankAccountId;
  
  // File Fields
  final String? voice; // Path to voice recording
  final List<String> documents; // List of paths to images/documents
  
  // Fields for creating/linking bank account inline if supported
  final String? accountNumber;
  final int? bankTypeId;
  final String? accountTitle;
  
  const CreateCharityRequest({
    required this.requestTypeId,
    required this.story,
    required this.targetAmount,
    required this.cityId,
    this.voice,
    this.documents = const [],
    this.bankAccountId,
    this.accountNumber,
    this.bankTypeId,
    this.accountTitle,
  });

  Map<String, dynamic> toJson() {
    return {
      'requestTypeId': requestTypeId,
      'story': story,
      'targetAmount': targetAmount,
      'cityId': cityId,
      if (bankAccountId != null) 'bankAccountId': bankAccountId,
      if (accountNumber != null) 'BankAccount': {
        'AccountNumber': accountNumber,
        'BankTypeId': bankTypeId,
        'AccountTitle': accountTitle,
      },
    };
  }
  
  @override
  List<Object?> get props => [
    requestTypeId, story, targetAmount, cityId, bankAccountId, 
    accountNumber, bankTypeId, accountTitle, voice, documents
  ];
}

// Response Model
class CharityRequestResponse extends Equatable {
  final bool success;
  final String message;
  final CharityRequestData? data;

  const CharityRequestResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory CharityRequestResponse.fromJson(Map<String, dynamic> json) {
    return CharityRequestResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null ? CharityRequestData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': data?.toJson(),
  };

  @override
  List<Object?> get props => [success, message, data];
}

class CharityRequestData extends Equatable {
  final String id;
  final int requestTypeId;
  final String story;
  final String? voice;
  final int targetAmount;
  final int statusId;
  final String userId;
  final String? tenantId;
  final List<Document> documents;
  final BankAccount? bankAccounts;

  const CharityRequestData({
    required this.id,
    required this.requestTypeId,
    required this.story,
    this.voice,
    required this.targetAmount,
    required this.statusId,
    required this.userId,
    this.tenantId,
    this.documents = const [],
    this.bankAccounts,
  });

  factory CharityRequestData.fromJson(Map<String, dynamic> json) {
    return CharityRequestData(
      id: json['id'] as String? ?? '',
      requestTypeId: json['requestTypeId'] as int? ?? 0,
      story: json['story'] as String? ?? '',
      voice: json['voice'] as String?,
      targetAmount: json['targetAmount'] as int? ?? 0,
      statusId: json['statusId'] as int? ?? 0,
      userId: json['userId'] as String? ?? '',
      tenantId: json['tenantId'] as String?,
      documents: (json['documents'] as List<dynamic>?)
          ?.map((e) => Document.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      bankAccounts: json['bankAccounts'] != null
          ? BankAccount.fromJson(json['bankAccounts'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'requestTypeId': requestTypeId,
    'story': story,
    'voice': voice,
    'targetAmount': targetAmount,
    'statusId': statusId,
    'userId': userId,
    'tenantId': tenantId,
    'documents': documents.map((e) => e.toJson()).toList(),
    'bankAccounts': bankAccounts?.toJson(),
  };

  @override
  List<Object?> get props => [
    id, requestTypeId, story, voice, targetAmount, statusId, userId, tenantId, documents, bankAccounts
  ];
}

class BankAccount extends Equatable {
  final String id;
  final String accountTitle;
  final String accountNumber;
  final int bankTypeId;

  const BankAccount({
    required this.id,
    required this.accountTitle,
    required this.accountNumber,
    required this.bankTypeId,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      id: json['id'] as String? ?? '',
      accountTitle: json['accountTitle'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      bankTypeId: json['bankTypeId'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'accountTitle': accountTitle,
    'accountNumber': accountNumber,
    'bankTypeId': bankTypeId,
  };

  @override
  List<Object?> get props => [id, accountTitle, accountNumber, bankTypeId];
}

class Document extends Equatable {
  final String id;
  final String documentName;
  final String documentUrl;
  final int documentTypeId;

  const Document({
    required this.id,
    required this.documentName,
    required this.documentUrl,
    required this.documentTypeId,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as String? ?? '',
      documentName: json['documentName'] as String? ?? '',
      documentUrl: json['documentUrl'] as String? ?? '',
      documentTypeId: json['documentTypeId'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'documentName': documentName,
    'documentUrl': documentUrl,
    'documentTypeId': documentTypeId,
  };

  @override
  List<Object?> get props => [id, documentName, documentUrl, documentTypeId];
}
