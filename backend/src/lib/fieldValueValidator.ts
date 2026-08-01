import { FieldType, type FieldDefinition } from "@prisma/client";

export type FieldValueError = {
  fieldKey: string;
  message: string;
};

export type FieldValueValidationResult = {
  valid: boolean;
  errors: FieldValueError[];
};

type FieldOption = { label: string; value: string };

type ValidationRules = {
  min?: number;
  max?: number;
  minLength?: number;
  maxLength?: number;
};

/**
 * Whether a FieldDefinition's dependsOn condition is satisfied by fieldValues.
 * Fields with no dependency are always considered relevant.
 */
export function isDependencyMet(
  field: Pick<FieldDefinition, "dependsOnFieldKey" | "dependsOnValue">,
  fieldValues: Record<string, unknown>,
): boolean {
  if (field.dependsOnFieldKey == null || field.dependsOnFieldKey === "") {
    return true;
  }
  return fieldValues[field.dependsOnFieldKey] === field.dependsOnValue;
}

function isEmpty(value: unknown): boolean {
  if (value === undefined || value === null) return true;
  if (typeof value === "string" && value.trim() === "") return true;
  if (Array.isArray(value) && value.length === 0) return true;
  return false;
}

function parseOptions(options: FieldDefinition["options"]): FieldOption[] {
  if (!Array.isArray(options)) return [];
  return options.filter(
    (opt): opt is FieldOption =>
      typeof opt === "object" &&
      opt !== null &&
      typeof (opt as FieldOption).value === "string",
  );
}

function parseValidation(
  validation: FieldDefinition["validation"],
): ValidationRules {
  if (
    typeof validation !== "object" ||
    validation === null ||
    Array.isArray(validation)
  ) {
    return {};
  }
  return validation as ValidationRules;
}

function optionValues(options: FieldOption[]): string[] {
  return options.map((o) => o.value);
}

function validateType(
  field: FieldDefinition,
  value: unknown,
): string | null {
  const rules = parseValidation(field.validation);
  const options = parseOptions(field.options);
  const allowed = optionValues(options);

  switch (field.type) {
    case FieldType.TEXT:
    case FieldType.TEXTAREA: {
      if (typeof value !== "string") {
        return `${field.label} must be a string`;
      }
      if (
        typeof rules.minLength === "number" &&
        value.length < rules.minLength
      ) {
        return `${field.label} must be at least ${rules.minLength} characters`;
      }
      if (
        typeof rules.maxLength === "number" &&
        value.length > rules.maxLength
      ) {
        return `${field.label} must be at most ${rules.maxLength} characters`;
      }
      return null;
    }

    case FieldType.NUMBER: {
      const num =
        typeof value === "number"
          ? value
          : typeof value === "string" && value.trim() !== ""
            ? Number(value)
            : NaN;
      if (!Number.isFinite(num)) {
        return `${field.label} must be a number`;
      }
      if (typeof rules.min === "number" && num < rules.min) {
        return `${field.label} must be at least ${rules.min}`;
      }
      if (typeof rules.max === "number" && num > rules.max) {
        return `${field.label} must be at most ${rules.max}`;
      }
      return null;
    }

    case FieldType.SELECT:
    case FieldType.RADIO: {
      if (typeof value !== "string") {
        return `${field.label} must be a string`;
      }
      if (allowed.length > 0 && !allowed.includes(value)) {
        return `${field.label} must be one of: ${allowed.join(", ")}`;
      }
      return null;
    }

    case FieldType.MULTI_SELECT: {
      if (!Array.isArray(value)) {
        return `${field.label} must be an array`;
      }
      for (const item of value) {
        if (typeof item !== "string") {
          return `${field.label} must contain only strings`;
        }
        if (allowed.length > 0 && !allowed.includes(item)) {
          return `${field.label} contains an invalid option: ${item}`;
        }
      }
      return null;
    }

    case FieldType.DATE: {
      if (typeof value !== "string" || value.trim() === "") {
        return `${field.label} must be a valid date string`;
      }
      const parsed = Date.parse(value);
      if (Number.isNaN(parsed)) {
        return `${field.label} must be a valid date string`;
      }
      return null;
    }

    case FieldType.BOOLEAN: {
      if (typeof value !== "boolean") {
        return `${field.label} must be true or false`;
      }
      return null;
    }

    default:
      return `Unsupported field type for ${field.label}`;
  }
}

/**
 * Validates a listing's fieldValues JSON against a category's FieldDefinitions.
 * Accumulates every error so the API can return them all at once.
 */
export function validateFieldValues(
  fieldDefinitions: FieldDefinition[],
  fieldValues: Record<string, unknown>,
): FieldValueValidationResult {
  const errors: FieldValueError[] = [];
  const activeDefs = fieldDefinitions.filter((f) => f.isActive);
  const activeKeys = new Set(activeDefs.map((f) => f.fieldKey));

  for (const key of Object.keys(fieldValues)) {
    if (!activeKeys.has(key)) {
      errors.push({
        fieldKey: key,
        message: `Unexpected field: ${key}`,
      });
    }
  }

  for (const field of activeDefs) {
    if (!isDependencyMet(field, fieldValues)) {
      continue;
    }

    const value = fieldValues[field.fieldKey];

    if (field.required && isEmpty(value)) {
      errors.push({
        fieldKey: field.fieldKey,
        message: `${field.label} is required`,
      });
      continue;
    }

    if (isEmpty(value)) {
      continue;
    }

    const typeError = validateType(field, value);
    if (typeError) {
      errors.push({
        fieldKey: field.fieldKey,
        message: typeError,
      });
    }
  }

  return {
    valid: errors.length === 0,
    errors,
  };
}
