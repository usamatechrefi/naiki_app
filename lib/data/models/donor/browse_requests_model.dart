
import 'package:equatable/equatable.dart';

class BrowseDonationRequestsResponse extends Equatable {
  final List<DonationRequest> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;

  const BrowseDonationRequestsResponse({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  factory BrowseDonationRequestsResponse.fromJson(Map<String, dynamic> json) {
    return BrowseDonationRequestsResponse(
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => DonationRequest.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      pageNumber: json['pageNumber'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
      totalCount: json['totalCount'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 1,
    );
  }

  @override
  List<Object?> get props => [items, pageNumber, pageSize, totalCount, totalPages];
}

class DonationRequest extends Equatable {
  final String id;
  final int requestTypeId;
  final String requestTypeName;
  final String story;
  final String? subject;
  final String cnic;
  final double targetAmount;
  final int statusId;
  final String statusTitle;
  final String userId;
  final String userFullName;
  final String? tenantId;
  final String? tenantName;
  final String? assigneeId;
  final String? assigneeFullName;
  final String? donorId;
  final String? donorFullName;
  final String createdAt;
  final List<dynamic> documents;
  final BankAccount? bankAccounts;

  const DonationRequest({
    required this.id,
    required this.requestTypeId,
    required this.requestTypeName,
    required this.story,
    this.subject,
    required this.cnic,
    required this.targetAmount,
    required this.statusId,
    required this.statusTitle,
    required this.userId,
    required this.userFullName,
    this.tenantId,
    this.tenantName,
    this.assigneeId,
    this.assigneeFullName,
    this.donorId,
    this.donorFullName,
    required this.createdAt,
    this.documents = const [],
    this.bankAccounts,
  });

  factory DonationRequest.fromJson(Map<String, dynamic> json) {
    return DonationRequest(
      id: json['id'] as String? ?? '',
      requestTypeId: json['requestTypeId'] as int? ?? 0,
      requestTypeName: json['requestTypeName'] as String? ?? '',
      story: json['story'] as String? ?? '',
      subject: json['subject'] as String?,
      cnic: json['cnic'] as String? ?? '',
      targetAmount: (json['targetAmount'] as num?)?.toDouble() ?? 0.0,
      statusId: json['statusId'] as int? ?? 0,
      statusTitle: json['statusTitle'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userFullName: json['userFullName'] as String? ?? '',
      tenantId: json['tenantId'] as String?,
      tenantName: json['tenantName'] as String?,
      assigneeId: json['assigneeId'] as String?,
      assigneeFullName: json['assigneeFullName'] as String?,
      donorId: json['donorId'] as String?,
      donorFullName: json['donorFullName'] as String?,
      createdAt: json['createdAt'] as String? ?? '',
      documents: json['documents'] as List<dynamic>? ?? [],
      bankAccounts: json['bankAccounts'] != null
          ? BankAccount.fromJson(json['bankAccounts'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        requestTypeId,
        requestTypeName,
        story,
        subject,
        cnic,
        targetAmount,
        statusId,
        statusTitle,
        userId,
        userFullName,
        tenantId,
        tenantName,
        assigneeId,
        assigneeFullName,
        donorId,
        donorFullName,
        createdAt,
        documents,
        bankAccounts,
      ];
}

class BankAccount extends Equatable {
  final String id;
  final String accountTitle;
  final String accountNumber;
  final int bankTypeId;
  final String bankName;

  const BankAccount({
    required this.id,
    required this.accountTitle,
    required this.accountNumber,
    required this.bankTypeId,
    required this.bankName,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      id: json['id'] as String? ?? '',
      accountTitle: json['accountTitle'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      bankTypeId: json['bankTypeId'] as int? ?? 0,
      bankName: json['bankName'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [id, accountTitle, accountNumber, bankTypeId, bankName];
}
