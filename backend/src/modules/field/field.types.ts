import { FieldType } from "../../shared/enums/FieldType";

export interface Field {
  id: string;
  name: string;
  slug: string;
  type: FieldType;
  categoryId: string;
  required: boolean;
  options?: string[];
  createdAt: Date;
  updatedAt: Date;
}

export interface CreateFieldInput {
  name: string;
  type: FieldType;
  categoryId: string;
  required?: boolean;
  options?: string[];
}

export interface UpdateFieldInput {
  name?: string;
  type?: FieldType;
  required?: boolean;
  options?: string[];
}
