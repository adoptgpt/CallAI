/**
 * Every vertical/provider integration (Toast, Clover, Square, Cloudbeds,
 * Dentrix, Shopify...) implements this same interface. The AI conversation
 * engine and the rest of the platform only ever talk to this interface —
 * never to a provider's SDK directly. That's what lets you add a new POS
 * without touching agent logic (see architecture doc, section 3.1).
 */

export interface CatalogItemDTO {
  backendItemId: string;
  name: string;
  price: number | null;
  category: string | null;
  available: boolean;
}

export interface CreateOrderInput {
  tenantId: string;
  items: Array<{ backendItemId: string; quantity: number; notes?: string }>;
  fulfillment: "pickup" | "delivery";
  customerName?: string;
  customerPhone?: string;
}

export interface CreateOrderResult {
  success: boolean;
  backendReferenceId?: string;
  errorReason?: string; // e.g. "item_unavailable", "backend_unreachable"
}

export interface PosAdapter {
  readonly provider: string;

  /** Pull the current catalog from the backend system. Source of truth. */
  getCatalog(tenantId: string): Promise<CatalogItemDTO[]>;

  /** Check a single item's live availability before confirming an order. */
  checkAvailability(tenantId: string, backendItemId: string): Promise<boolean>;

  /**
   * Write an order to the backend system. Must be idempotent — callers
   * pass the same idempotencyKey on retry after a timeout so a slow
   * network response doesn't create a duplicate order.
   */
  createOrder(
    input: CreateOrderInput,
    idempotencyKey: string
  ): Promise<CreateOrderResult>;
}
