"""Draw the original Frost glass icon family as scalable paths."""
from pathlib import Path
out = Path(__file__).parent / "share" / "icons"
icons = {
"files": ("#5bdfff","#0065f1",'''<path fill="#009bff" d="M4 17Q4 10 11 10H25L32 16H54Q60 16 60 22V47Q60 54 53 54H11Q4 54 4 47Z"/><rect x="8" y="18" width="48" height="27" rx="4" fill="white"/><rect x="3" y="22" width="58" height="34" rx="7" fill="url(#g)"/><path d="M7 25H57" stroke="#bafcff" stroke-linecap="round" opacity=".8"/>'''),
"music": ("#ff759e","#ec0644",'''<path fill="white" d="M26 19L47 14V40C47 50 31 51 31 43Q31 37 42 37V24L26 28V45C26 55 10 56 10 48Q10 42 21 42V23Q21 20 26 19Z"/>'''),
"weather": ("#33d8ff","#1757f9",'''<circle fill="#ffce35" cx="39" cy="24" r="13"/><path fill="#f3fcff" d="M17 49C4 49 5 31 17 31C20 16 40 18 42 32C59 29 60 49 48 49Z"/>'''),
"notes": ("#fff","#d2e3fa",'''<path d="M4 22V18Q4 4 18 4H46Q60 4 60 18V22Z" fill="#ffbd2e"/><path stroke="#92aaca" stroke-width="2.5" stroke-linecap="round" d="M15 31H49M15 39H49M15 47H38"/>'''),
"calc": ("#536378","#22283c",'''<rect x="13" y="12" width="38" height="12" rx="4" fill="#daedff"/><path d="M17 34H37M17 45H37" stroke="white" stroke-dasharray=".1 10" stroke-linecap="round" stroke-width="7"/><rect x="44" y="30" width="8" height="19" rx="4" fill="#ffac29"/>'''),
"terminal": ("#46566f","#091326",'''<path d="M16 20L28 32L16 44M33 44H48" stroke="#c9fcff" stroke-width="4" fill="none" stroke-linejoin="round" stroke-linecap="round"/>'''),
"settings": ("#d5e0f0","#75819a",'''<g fill="none" stroke="#334058"><circle cx="32" cy="32" r="18" stroke-width="8" stroke-dasharray="6.3 5"/><circle cx="32" cy="32" r="13" stroke-width="6"/><circle cx="32" cy="32" r="8" stroke="white" stroke-width="2"/></g>'''),
"app": ("#a895ff","#6050e6",'''<path stroke="white" stroke-width="12" stroke-linecap="round" d="M23 23h.1M41 23h.1M23 41h.1M41 41h.1"/>''')}
for name,(a,b,paths) in icons.items():
    tile = '' if name=='files' else '<rect x="4" y="4" width="56" height="56" rx="15" fill="url(#g)" stroke="#fff" stroke-opacity=".5"/>'
    (out/(name+'.svg')).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><defs><linearGradient id="g" x2="0" y2="1"><stop stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient></defs>{tile}{paths}</svg>\n')
