/**
 * Aegis extension for OMP (Oh My Pi, can1357/oh-my-pi).
 *
 * Same shared core as the Pi adapter, bound to OMP's extension events. It
 * injects the using-aegis hot path and provides the routing guard. OMP injects
 * alwaysApply rules but not alwaysApply skills, so this is the only automatic
 * entry.
 */

import type { ExtensionAPI } from "@oh-my-pi/pi-coding-agent";
import { createAegisHostAdapter } from "../shared/aegis-bootstrap.ts";

export default function (pi: ExtensionAPI) {
  createAegisHostAdapter(pi, {
    host: "omp",
    readonlyTools: ["read", "grep", "glob", "web_search", "websearch", "ask", "list"],
  });
}
