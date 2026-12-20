import { Button } from "@/components/ui/button";
import { ChevronLeft, ChevronRight } from "lucide-react";
export function Pager({
  count,
  page,
  setPage,
}: {
  count: number;
  page: number;
  setPage: (n: number) => void;
}) {
  function go(n: number) {
    setPage(n);
    window.scrollTo(0, 0);
  }
  return (
    <nav
      aria-label="Inventory pages"
      className="flex flex-wrap items-center justify-between gap-2 text-sm text-muted-foreground"
    >
      Showing {(page - 1) * 12 + 1}–{Math.min(page * 12, count)} of {count}
      <div className="flex items-center gap-2">
        <Button
          aria-label="Previous page"
          variant="outline"
          size="icon"
          disabled={page === 1}
          onClick={() => go(page - 1)}
        >
          <ChevronLeft />
        </Button>
        {page} / {Math.ceil(count / 12)}
        <Button
          aria-label="Next page"
          variant="outline"
          size="icon"
          disabled={page * 12 >= count}
          onClick={() => go(page + 1)}
        >
          <ChevronRight />
        </Button>
      </div>
    </nav>
  );
}
