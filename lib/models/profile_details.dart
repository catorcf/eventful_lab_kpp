class ProfileDetails {
  const ProfileDetails({this.contactEmail, this.avatarPath});

  factory ProfileDetails.fromMap(Map<String, dynamic>? data) => ProfileDetails(
    contactEmail: data?['contactEmail'] as String?,
    avatarPath: data?['avatarPath'] as String?,
  );

  final String? contactEmail;
  final String? avatarPath;
}
