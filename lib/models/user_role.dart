enum UserRole { student, teacher, admin }

UserRole parseRole(String role) {
  switch (role.toLowerCase()) {
    case 'teacher':
      return UserRole.teacher;
    case 'admin':
      return UserRole.admin;
    default:
      return UserRole.student;
  }
}
