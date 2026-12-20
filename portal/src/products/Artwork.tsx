import { useEffect, useId, useRef } from "react";
import {
  Coffee,
  Package,
  CupSoda,
  SprayCan,
  Popcorn,
  Fish,
  Bean,
  Soup,
  Droplets,
  Wheat,
} from "lucide-react";
import { Badge } from "@/components/ui/badge";
import type { Category, Product } from "./catalog";

const styles = {
  Drinks: ["bg-sky-50 text-sky-800", CupSoda],
  Snacks: ["bg-amber-50 text-amber-800", Popcorn],
  "Canned Goods": ["bg-rose-50 text-rose-800", Fish],
  Household: ["bg-emerald-50 text-emerald-800", SprayCan],
  Coffee: ["bg-orange-50 text-orange-800", Coffee],
  Noodles: ["bg-teal-50 text-teal-800", Soup],
  "Personal Care": ["bg-violet-50 text-violet-800", Droplets],
  "Rice & Cooking": ["bg-stone-100 text-stone-700", Wheat],
  "": ["bg-muted text-muted-foreground", Package],
} as const;
export function CategoryTag({ category }: { category: Category }) {
  return (
    <Badge variant="secondary" className={styles[category][0]}>
      {category || "Uncategorized"}
    </Badge>
  );
}

function Photo({ file }: { file: File }) {
  const ref = useRef<HTMLImageElement>(null);
  useEffect(() => {
    const url = URL.createObjectURL(file);
    if (ref.current) ref.current.src = url;
    return () => URL.revokeObjectURL(url);
  }, [file]);
  return <img ref={ref} alt="" className="size-full object-cover" />;
}

const palette: Record<string, [string, string, string]> = {
  Kape: ["#f6efe7", "#833521", "#ffd777"],
  Agos: ["#e6f4fc", "#3385cb", "#aff5ea"],
  Isda: ["#fff0e9", "#cd3734", "#ffdc7f"],
  Linis: ["#e5f6ef", "#008c70", "#f4f987"],
  Krispi: ["#fff5dd", "#ec8b12", "#ffef96"],
  Canton: ["#fff1e2", "#da4629", "#fedd66"],
  Ginto: ["#fcf5dc", "#dd9112", "#fef296"],
  Silky: ["#f4ecfd", "#9161c9", "#ffcedc"],
  Toyo: ["#f6ece5", "#623022", "#ffc05b"],
  Zest: ["#fff0d7", "#ea7011", "#f4f870"],
  Gatas: ["#eef4fd", "#3675ba", "#fff3d5"],
  Beef: ["#faebe8", "#9d272b", "#f9ca72"],
};

export function Artwork({
  image,
  category,
}: {
  image: Product["image"];
  category: Category;
}) {
  const id = useId();
  const [tone, Icon] = styles[category];
  if (image instanceof File) return <Photo file={image} />;
  if (!image)
    return (
      <div className={"grid size-full place-items-center " + tone}>
        <Icon className="size-1/3" strokeWidth={1.3} />
      </div>
    );
  const [bg, ink, accent] =
    palette[image] ??
    (category === "Drinks"
      ? palette.Agos
      : category === "Snacks"
        ? palette.Krispi
        : category === "Personal Care"
          ? palette.Silky
          : palette.Linis);
  const bottle = category === "Drinks" || image === "Ginto" || image === "Suka";
  const can = category === "Canned Goods";
  const wide = category === "Household" || category === "Noodles";
  const Mark = image === "Kape" ? Bean : Icon;
  return (
    <svg
      aria-hidden="true"
      className="size-full"
      viewBox="0 0 180 180"
      style={{ background: bg }}
    >
      <defs>
        <linearGradient id={id}>
          <stop stopOpacity=".18" />
          <stop offset=".16" stopColor="white" stopOpacity=".16" />
          <stop offset=".52" stopColor="white" stopOpacity="0" />
          <stop offset=".9" stopOpacity=".12" />
          <stop offset="1" stopOpacity=".28" />
        </linearGradient>
      </defs>
      <ellipse
        cx="91"
        cy="151"
        rx={bottle ? 29 : 48}
        ry="5"
        fill={ink}
        opacity=".12"
      />
      <g
        transform={
          wide
            ? "rotate(-8 90 90) translate(-18 27) scale(1.2 .73)"
            : bottle || can
              ? ""
              : "rotate(-6 90 90)"
        }
      >
        {bottle ? (
          <>
            <rect x="78" y="27" width="24" height="15" rx="4" fill={ink} />
            <path
              d="M79 42h22q0 8 8 15t6 19v62q0 12-12 12H77q-12 0-12-12V76q-2-12 6-19t8-15Z"
              fill={accent}
              stroke={ink}
              strokeOpacity=".35"
            />
            <rect x="65" y="65" width="50" height="62" rx="2" fill={ink} />
            <path
              d="M66 133h48m-48 6h48M72 59h36"
              stroke="white"
              opacity=".6"
              strokeWidth="3"
            />
          </>
        ) : can ? (
          <>
            <rect x="50" y="48" width="80" height="99" rx="6" fill={ink} />
            <ellipse
              cx="90"
              cy="48"
              rx="40"
              ry="5"
              fill="#e2ded1"
              stroke="#bdb8aa"
              strokeWidth="2"
            />
            <path d="M50 145q40 7 80 0" stroke="#bbb7af" strokeWidth="6" />
            <path d="M50 62h80M50 136h80" stroke={accent} strokeWidth="4" />
          </>
        ) : (
          <>
            <path d="M44 34h92l-5 21v68l5 24H44l5-24V55Z" fill={ink} />
            <path d="M44 44h92M44 137h92" stroke={accent} strokeWidth="3" />
            <path d="M49 110Q83 83 131 109v18H49Z" fill={accent} />
          </>
        )}
        <g
          transform={
            bottle
              ? "translate(36 34) scale(.6)"
              : can
                ? "translate(9 17) scale(.9)"
                : ""
          }
        >
          <text
            x="90"
            y="63"
            fontSize="6"
            letterSpacing="1.5"
            textAnchor="middle"
            fill={accent}
            fontWeight="700"
          >
            SARI
          </text>
          <text
            x="90"
            y="85"
            textAnchor="middle"
            fontSize={image.length > 5 ? 18 : 22}
            fontStyle="italic"
            fontFamily="Georgia, serif"
            fontWeight="bold"
            fill="white"
          >
            {image}
          </text>
          <circle cx="90" cy="109" r="17" fill="#fffbeb" />
          <Mark x={79} y={98} width={22} height={22} color={ink} />
        </g>
        <rect
          x={bottle ? 65 : can ? 50 : 49}
          y={bottle ? 65 : can ? 50 : 44}
          width={bottle ? 50 : can ? 80 : 82}
          height={bottle ? 62 : can ? 96 : 93}
          fill={"url(#" + id + ")"}
        />
      </g>
    </svg>
  );
}
