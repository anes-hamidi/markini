class ModeratorConfig {
  // Static moderator account credentials
  static const String moderatorEmail = 'moderator@markini.com';
  static const String moderatorPassword = 'Moderator@2024';
  static const String moderatorName = 'System Moderator';
  static const String moderatorPhone = '0673336972';
  
  // Check if the given credentials match the moderator account
  static bool isModeratorCredentials(String email, String password) {
    return email.toLowerCase() == moderatorEmail.toLowerCase() && 
           password == moderatorPassword;
  }
  
  // Get moderator user data for registration
  static Map<String, dynamic> getModeratorUserData() {
    return {
      'email': moderatorEmail,
      'name': moderatorName,
      'phone': moderatorPhone,
      'role': 'moderator',
      'createdAt': DateTime.now(),
      'updatedAt': DateTime.now(),
    };
  }
}
