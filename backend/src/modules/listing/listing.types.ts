export interface Listing {
  id: string;
  title: string;
  description: string;
  categoryId: string;
  fieldValues: Record<string, unknown>;
  createdAt: Date;
  updatedAt: Date;
}

export interface CreateListingInput {
  title: string;
  description: string;
  categoryId: string;
  fieldValues?: Record<string, unknown>;
}

export interface UpdateListingInput {
  title?: string;
  description?: string;
  fieldValues?: Record<string, unknown>;
}
