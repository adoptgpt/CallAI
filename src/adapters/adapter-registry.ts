import { PosAdapter } from "./pos-adapter.interface";
import { ToastAdapter } from "./toast-adapter";
// import { CloverAdapter } from "./clover-adapter";
// import { SquareAdapter } from "./square-adapter";

/**
 * Adding a new POS/PMS provider means writing one new adapter class and
 * registering it here. Nothing else in the platform changes.
 */
const adapters: Record<string, PosAdapter> = {
  toast: new ToastAdapter(),
  // clover: new CloverAdapter(),
  // square: new SquareAdapter(),
};

export function getAdapter(provider: string): PosAdapter {
  const adapter = adapters[provider];
  if (!adapter) {
    throw new Error(`No adapter registered for provider "${provider}"`);
  }
  return adapter;
}
