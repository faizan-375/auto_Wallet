class UserModel {
  final String userId;
  final String name;
  final String email;

  UserModel({
    required this.userId,
    required this.name,
    required this.email,
    this.bankDetails,
  });

  final BankDetails? bankDetails;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'bankDetails': bankDetails?.toMap(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      bankDetails: map['bankDetails'] != null
          ? BankDetails.fromMap(map['bankDetails'])
          : null,
    );
  }

  UserModel copyWith({
    String? userId,
    String? name,
    String? email,
    BankDetails? bankDetails,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      bankDetails: bankDetails ?? this.bankDetails,
    );
  }
}

class BankDetails {
  final String accountTitle;
  final String accountNumber;
  final String bankName;

  BankDetails({
    required this.accountTitle,
    required this.accountNumber,
    required this.bankName,
  });

  Map<String, dynamic> toMap() {
    return {
      'accountTitle': accountTitle,
      'accountNumber': accountNumber,
      'bankName': bankName,
    };
  }

  factory BankDetails.fromMap(Map<String, dynamic> map) {
    return BankDetails(
      accountTitle: map['accountTitle'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      bankName: map['bankName'] ?? '',
    );
  }

  BankDetails copyWith({
    String? accountTitle,
    String? accountNumber,
    String? bankName,
  }) {
    return BankDetails(
      accountTitle: accountTitle ?? this.accountTitle,
      accountNumber: accountNumber ?? this.accountNumber,
      bankName: bankName ?? this.bankName,
    );
  }
}
