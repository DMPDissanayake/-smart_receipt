enum AlertType { success, fail, warning }

enum ButtonType { enabled, disabled }

enum ThemeType { light, dark }

enum FilterType {
  decimal, // Allow only digits, dots, and commas.
  letters, // Allow only a to z, A to Z or a whitespace.
  alphanumeric, // Allow only a to z, A to Z, digits or a whitespace.
  digits, // Only allow digits.
  amount, // Allow only an integer or a double (up to 2 decimals).
  noDigits, // Allow anything except numbers.
  email, // Allow characters valid in an email address.
  noLeadingSpecialOrSpace, // Block leading spaces and special characters.
  noLeadingSpace, // Block leading spaces.
}
