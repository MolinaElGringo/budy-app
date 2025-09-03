// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


enum Severity { low, medium, high }

Severity parseSeverity(String value) {
  switch (value.toLowerCase()) {
    case 'low':
      return Severity.low;
    case 'medium':
      return Severity.medium;
    case 'high':
      return Severity.high;
    default:
      return Severity.low; // fallback
  }
}