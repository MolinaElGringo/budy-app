// @author:     Sebastian Diaz
// Purpose:
// Comments:
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------


enum AlarmType { biggerThan, lessThan }

AlarmType parseAlarmType(String value) {
  switch (value.toLowerCase()) {
    case 'bigger_than':
      return AlarmType.biggerThan;
    case 'less_than':
      return AlarmType.lessThan;
    default:
      return AlarmType.lessThan; // fallback
  }
}
extension AlarmTypeExt on AlarmType {
  String get symbol {
    switch (this) {
      case AlarmType.biggerThan:
        return '>';
      case AlarmType.lessThan:
        return '<';
    }
  }
}
