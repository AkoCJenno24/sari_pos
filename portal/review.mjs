// Build an offline gallery from the simulated-owner screenshots captured by Playwright.
import { readFileSync, writeFileSync } from "node:fs";
const pages = [
  "Login",
  "Dashboard",
  "Products",
  "Inventory",
  "Customers",
  "Expenses",
  "Sales",
  "Reports",
  "Analytics",
  "Settings",
  "Navigation",
  "Payment error",
];
const images = {};
for (const page of pages) {
  const single = page === "Navigation" || page === "Payment error";
  for (const width of single ? [320] : [320, 768, 1440]) {
    for (const theme of single || page === "Login"
      ? [""]
      : ["-light", "-dark"]) {
      const id = page.replace(" ", "-") + "-" + width + theme;
      const data = readFileSync("test-results/review-" + id + ".png");
      images[id] = "data:image/png;base64," + data.toString("base64");
    }
  }
}
writeFileSync(
  "test-results/portal-review.html",
  `<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Sari POS · Phase 2 review</title>
<style>
*{box-sizing:border-box}body{font:15px system-ui;margin:0;background:#f5f7f6;color:#182d26}
header{padding:18px 4vw;background:white;border-bottom:1px solid #d9e2de}
h1{font-size:20px;margin:0 0 6px}p{margin:0;color:#4d635a}
nav,section{display:flex;gap:8px;flex-wrap:wrap}nav{margin-top:16px}
button,select{font:inherit;border:1px solid #c8d7d0;border-radius:8px;padding:10px;background:white;color:inherit;cursor:pointer}
button[aria-pressed=true]{color:white;background:#006e50;border-color:#006e50}
section{justify-content:center;padding:16px}main{padding:0 12px 20px;overflow:auto}
img{display:block;margin:auto;max-width:100%;box-shadow:0 2px 10px #001c131c;border-radius:8px}
main.zoom img{max-width:none}
</style>
<header><h1>Sari POS · Portal review</h1><p>Phase 2 · Sample data · Screenshots only</p><nav aria-label="Screens"></nav></header>
<section><select aria-label="Screen size" id="width"><option value="320">Phone · 320 × 568</option><option value="768">Tablet · 768 × 900</option><option value="1440">Desktop · 1440 × 900</option></select>
<select id="theme" aria-label="Theme"><option value="light">Light</option><option value="dark">Dark</option></select>
<button id="zoom" aria-pressed="false">Actual size</button></section>
<main><img alt=""></main>
<script>
const pages=${JSON.stringify(pages)},images=${JSON.stringify(images)}
const nav=document.querySelector('nav'),size=document.querySelector('#width'),theme=document.querySelector('#theme'),img=document.querySelector('img'),zoom=document.querySelector('#zoom')
let selected='Dashboard'
function render(){
 const single=selected==='Navigation'||selected==='Payment error'
 size.hidden=single
 theme.hidden=single||selected==='Login'
 const key=selected.replace(' ','-')+'-'+(single?'320':size.value)+(theme.hidden?'':'-'+theme.value)
 img.alt=selected+' screenshot'
 img.src=images[key]
 for(const b of nav.children)b.setAttribute('aria-pressed',b.textContent===selected)
}
for(const page of pages){
 const b=document.createElement('button')
 b.textContent=page
 b.onclick=()=>{selected=page;render()}
 nav.append(b)
}
size.onchange=theme.onchange=render
zoom.onclick=()=>zoom.setAttribute('aria-pressed',document.querySelector('main').classList.toggle('zoom'))
render()
</script></html>`,
);
