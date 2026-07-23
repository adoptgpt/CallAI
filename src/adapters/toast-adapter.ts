import {
  PosAdapter,
  CatalogItemDTO,
  CreateOrderInput,
  CreateOrderResult,
} from "./pos-adapter.interface";

/**
 * Stub adapter for Toast. Replace the TODOs with real calls to Toast's
 * Menus API and Orders API once OAuth credentials are wired up
 * (see architecture doc, section 7.1 — auth model per backend).
 *
 * Toast auth: OAuth2 client-credentials flow at the restaurant-group level,
 * then per-restaurant GUID scoping on every request.
 */
export class ToastAdapter implements PosAdapter {
  readonly provider = "toast";

  async getCatalog(tenantId: string): Promise<CatalogItemDTO[]> {
    // TODO: GET https://ws-api.toasttab.com/menus/v2/menus
    // Map Toast's MenuItem[] -> CatalogItemDTO[]. Toast's own item GUID
    // becomes backendItemId so overlay data can be re-attached after sync.
    throw new Error("ToastAdapter.getCatalog not yet implemented");
  }

  async checkAvailability(
    tenantId: string,
    backendItemId: string
  ): Promise<boolean> {
    // TODO: GET item availability from Toast; Toast models this as
    // item visibility / 86'd status on the menu item.
    throw new Error("ToastAdapter.checkAvailability not yet implemented");
  }

  async createOrder(
    input: CreateOrderInput,
    idempotencyKey: string
  ): Promise<CreateOrderResult> {
    // TODO: POST https://ws-api.toasttab.com/orders/v2/orders
    // Pass idempotencyKey via Toast's own idempotency header if available;
    // otherwise de-dupe at our layer using a keyed lock before the call.
    throw new Error("ToastAdapter.createOrder not yet implemented");
  }
}
