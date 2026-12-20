import { useSyncExternalStore } from "react";

const query = window.matchMedia("(max-width: 767px)");
function subscribe(update: () => void) {
  query.addEventListener("change", update);
  return () => query.removeEventListener("change", update);
}
export function useIsMobile() {
  return useSyncExternalStore(subscribe, () => query.matches);
}
