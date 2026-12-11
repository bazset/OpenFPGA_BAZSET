"""Keep the GitHub and Arcade website catalogues in matching release-first A-Z order."""
import argparse
import html
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
README = ROOT / "README.md"
SITE = ROOT / "docs/index.html"

def read(path):
    return path.read_bytes().decode("utf-8")

def title(text):
    return html.unescape(re.sub(r"<[^>]+>", "", text)).strip()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify without writing")
    args = parser.parse_args()
    site, readme = read(SITE), read(README)
    cards = list(re.finditer(r'<article class="game-card"[^>]*>.*?</article>', site, re.S))
    if not cards or any(site[a.end():b.start()].strip() for a,b in zip(cards,cards[1:])):
        raise SystemExit("Website cards missing or not contiguous")
    projects = {}
    for card in cards:
        text = card[0]
        key = re.search(r'\bid="([^"]+)"', text)[1].casefold()
        status = re.search(r'\bdata-status="([^"]+)"', text)[1]
        name = title(re.search(r'<h3>(.*?)</h3>', text, re.S)[1])
        if key in projects:
            raise SystemExit(f"Duplicate website project: {key}")
        projects[key] = (status == "Released", name, text)
    ordered = sorted(projects, key=lambda k:(not projects[k][0], projects[k][1].casefold()))
    released = [k for k in ordered if projects[k][0]]
    development = [k for k in ordered if not projects[k][0]]
    nl = "\r\n" if "\r\n" in site else "\n"
    new_site = site[:cards[0].start()] + nl.join(projects[k][2] for k in ordered) + site[cards[-1].end():]
    for label, count in (("Public releases", len(released)), ("Development previews", len(development)), ("Arcade projects", len(ordered))):
        new_site, n = re.subn(r'<strong>\d+</strong><span>'+label+r'</span>', f'<strong>{count:02}</strong><span>{label}</span>', new_site)
        if n != 1:
            raise SystemExit(f"Website count missing: {label}")

    tables = []
    cells = {}
    for heading in ("Browse the arcade", "Development lab"):
        h = re.search(r'^## [^\r\n]*'+heading+r'\s*$',readme,re.M)
        if not h:
            raise SystemExit(f"Missing README section: {heading}")
        table = re.search(r'<table>.*?</table>',readme[h.end():],re.S)
        if not table:
            raise SystemExit(f"Missing README table: {heading}")
        start,end = h.end()+table.start(),h.end()+table.end()
        tables.append((start,end))
        for cell in re.findall(r'<td\b[^>]*>.*?</td>',table[0],re.S):
            match = re.search(r'<h3><a href="([^"]+)/">',cell)
            if not match:
                if re.sub(r'<[^>]+>','',cell).strip():
                    raise SystemExit("Unrecognized README card")
                continue
            key=match[1].casefold()
            if key in cells:
                raise SystemExit(f"Duplicate README project: {key}")
            cells[key]=cell
    if set(cells) != set(projects):
        raise SystemExit(f"Catalogue mismatch: README only {set(cells)-set(projects)}, website only {set(projects)-set(cells)}")
    nl = "\r\n" if "\r\n" in readme else "\n"
    def table(keys):
        lines=["<table>"]
        for i in range(0,len(keys),2):
            lines.extend(("<tr>", *(cells[k] for k in keys[i:i+2])))
            if i+1 == len(keys):
                lines.append('<td width="50%"></td>')
            lines.append("</tr>")
        lines.append("</table>")
        return nl.join(lines)
    new_readme=readme
    for (start,end), keys in reversed(list(zip(tables,(released,development)))):
        new_readme=new_readme[:start]+table(keys)+new_readme[end:]
    new_readme,n=re.subn(r'\*\*\d+ public releases · \d+ development / experimental projects · \d+ total\*\*',
        f"**{len(released)} public releases · {len(development)} development / experimental projects · {len(ordered)} total**",new_readme)
    if n!=1:
        raise SystemExit("README totals missing")
    new_readme=re.sub(r'badge/PROJECTS-\d+-',f"badge/PROJECTS-{len(ordered)}-",new_readme)
    changed=[str(path.relative_to(ROOT)) for path,old,new in ((README,readme,new_readme),(SITE,site,new_site)) if old!=new]
    if args.check and changed:
        raise SystemExit("Catalogue order needs updating: "+", ".join(changed)+". Run python tools/sort_arcade_catalogue.py")
    if not args.check:
        for path,old,new in ((README,readme,new_readme),(SITE,site,new_site)):
            if old!=new:
                path.write_bytes(new.encode("utf-8"))
    print("Released:", " | ".join(projects[k][1] for k in released))
    print("Development / experimental:", " | ".join(projects[k][1] for k in development))
    print(f"{len(released)} released, {len(development)} development, {len(ordered)} total")

if __name__ == "__main__":
    main()

