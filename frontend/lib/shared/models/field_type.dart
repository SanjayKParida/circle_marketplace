enum FieldType {
  text,
  textarea,
  number,
  date,
  select,
  radio,
  multiSelect,
  boolean;

  static FieldType fromApi(String value) {
    switch (value) {
      case 'TEXT':
        return FieldType.text;
      case 'TEXTAREA':
        return FieldType.textarea;
      case 'NUMBER':
        return FieldType.number;
      case 'DATE':
        return FieldType.date;
      case 'SELECT':
        return FieldType.select;
      case 'RADIO':
        return FieldType.radio;
      case 'MULTI_SELECT':
        return FieldType.multiSelect;
      case 'BOOLEAN':
        return FieldType.boolean;
      default:
        return FieldType.text;
    }
  }

  String get apiValue {
    switch (this) {
      case FieldType.text:
        return 'TEXT';
      case FieldType.textarea:
        return 'TEXTAREA';
      case FieldType.number:
        return 'NUMBER';
      case FieldType.date:
        return 'DATE';
      case FieldType.select:
        return 'SELECT';
      case FieldType.radio:
        return 'RADIO';
      case FieldType.multiSelect:
        return 'MULTI_SELECT';
      case FieldType.boolean:
        return 'BOOLEAN';
    }
  }

  String get label {
    switch (this) {
      case FieldType.text:
        return 'Text';
      case FieldType.textarea:
        return 'Textarea';
      case FieldType.number:
        return 'Number';
      case FieldType.date:
        return 'Date';
      case FieldType.select:
        return 'Select';
      case FieldType.radio:
        return 'Radio';
      case FieldType.multiSelect:
        return 'Multi-select';
      case FieldType.boolean:
        return 'Boolean';
    }
  }
}
