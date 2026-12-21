import { SearchX } from "lucide-react";
import { Button } from "./ui/button";

export function NoMatches({
  items,
  reset,
}: {
  items: string;
  reset: () => void;
}) {
  return (
    <div className="flex flex-col items-center gap-3 border-t px-4 py-8 text-center">
      <SearchX className="size-7 text-muted-foreground" aria-hidden="true" />
      <p role="status" className="font-medium">
        No matching {items}.
      </p>
      <Button variant="outline" className="h-11" onClick={reset}>
        Clear filters
      </Button>
    </div>
  );
}
