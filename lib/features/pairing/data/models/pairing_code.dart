class PairingCode {
  const PairingCode({required this.code, required this.expiresAt});

  final String code;
  final DateTime expiresAt;

  factory PairingCode.fromMap(Map<String, dynamic> map) {
    return PairingCode(
      code: map['code'] as String,
      expiresAt: DateTime.parse(map['expires_at'] as String),
    );
  }
}

class ClaimResult {
  const ClaimResult({required this.parentId, required this.parentName});

  final String parentId;
  final String parentName;

  factory ClaimResult.fromMap(Map<String, dynamic> map) {
    return ClaimResult(
      parentId: map['parent_id'] as String,
      parentName: (map['parent_name'] as String?) ?? '',
    );
  }
}
