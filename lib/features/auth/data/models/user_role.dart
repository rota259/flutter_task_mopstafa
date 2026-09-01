enum UserRole { rider, driver, unknown }

UserRole roleFromString(String? value) {
  switch (value?.toLowerCase().trim()) {
    case 'rider':
    case 'passenger':
    case 'customer':
      return UserRole.rider;
    case 'driver':
    case 'captain':
      return UserRole.driver;
    default:
      return UserRole.unknown;
  }
}
