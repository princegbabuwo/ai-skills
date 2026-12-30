---
name: mobile-first-document-design
description: Design philosophy and layout system for creating effortlessly mobile-readable PDFs and HTML documents across any format—letterheads, term sheets, brochures, pitch decks, company profiles, proposals, and reports—so readers never need to pinch-zoom or squint on a smartphone. Strictly enforces absolute verbatim text fidelity (never changing, removing, or regenerating user-supplied copy).
---

# Mobile-First Executive Document Design Philosophy

Use this global skill whenever designing, formatting, or refactoring **any** visual document or collateral for mobile readability—including **letterheads, term sheets, brochures, pitch decks, company profiles, proposals, investor memos, and executive reports**.

The goal is simple: **a reader opening the PDF or document on a smartphone (e.g., iPhone 14 Pro Max) must be able to read every word comfortably without glasses, squinting, or pinch-zooming.**

---

## 1. Cardinal Rule #1: Absolute Verbatim Text Fidelity

> **MANDATORY — ZERO CHANGES, ZERO REMOVALS, ZERO REGENERATION:**
> Across **every** document type (letterhead, pitch deck, brochure, company profile, term sheet, proposal, report, etc.):
> 1. **Do NOT change, rewrite, reword, paraphrase, summarize, edit, or regenerate** any text supplied in the user's source document or prompt.
> 2. **Do NOT remove, drop, shorten, or omit** any clause, sentence, bullet, label, number, currency symbol, or footnote from the source material—unless the user explicitly instructs you to delete or edit that specific item.
> 3. **Preserve exact phrasing, punctuation, emphasis, and even source typos** verbatim. The words provided by the user apply **exactly as they are**.
> 4. **Do NOT invent extra copy**, filler paragraphs, marketing taglines, or synthetic headings (such as adding `"(Continued)"` suffixes).
> 5. Improve readability strictly through **layout, typography scale, spacing, contrast, hierarchy, and pagination**—never by altering or cutting content.

---

## 2. Core Philosophy: Why Mobile-First Design Matters

Standard desktop/print documents fail on phones because of physical scaling math:
- An **A4 portrait page (`210mm` wide)** viewed on a modern smartphone screen (`~67mm` wide, e.g., iPhone 14 Pro Max) shrinks to roughly **32% of its physical size**.
- Conventional `10px–11.5px` body copy visually shrinks to an unreadable **`~3.2pt–3.7pt`**, forcing readers to pinch, zoom, and pan horizontally.
- Multi-column tables and side-by-side grids force short line wraps, eye fatigue, and constant horizontal scrolling when zoomed in.

**Design Mandate:** Engineer every page around smartphone viewing distance first, while keeping the aesthetic authoritative, prestigious, and print-ready.

---

## 3. Mobile-First Typography Scale

Use generous, high-legibility font sizes calibrated for effortless smartphone reading. Never shrink body text below the floor to force fewer pages.

| Element | Portrait Docs (`A4` / `Letter`)<br>*(Letterheads, Term Sheets, Brochures, Profiles, Proposals)* | Landscape Decks (`16:9`)<br>*(Pitch Decks, Investor Slides)* | Weight & Style | Line Height |
| :--- | :--- | :--- | :--- | :--- |
| **Document / Cover Title (H1)** | `26px` – `32px` | `36px` – `48px` | Bold `700`–`800` | `1.25` – `1.32` |
| **Category / Confidentiality Badge** | `12.5px` – `14px` | `14px` – `16px` | Bold `800`, uppercase | `1.30` |
| **Section Headings (H2)** | `19px` – `22px` | `26px` – `32px` | Bold `800`, `2.5px–3px` brand underline | `1.30` |
| **Sub-Headings (H3)** | `17.5px` – `19px` | `22px` – `26px` | Bold `800`, accent underline | `1.30` |
| **Term / Card Labels** | `16.5px` – `17.5px` | `20px` – `24px` | Bold `800` | `1.35` |
| **Body Copy, Preambles, Card Details & Lists** | **`16px` – `17.5px`** | **`18px` – `22px`** | Regular/Medium `500` | `1.52` – `1.62` |
| **Diagram / Flowchart Nodes** | `15.5px` – `17px` *(hard floor `15.5px`)* | `17px` – `20px` | Medium `500` / Bold `800` titles | `1.48` – `1.55` |
| **Running Footers & Page Counters** | `10.5px` – `11.5px` | `11px` – `13px` | Semibold/Bold `600`–`700` | `1.30` |

> [!IMPORTANT]
> **Hard Minimums:** Never drop readable body copy below `16px` (or dense diagram bullets below `15.5px`) on portrait A4/Letter documents. If content does not fit, **add a page**—do not compress the font.

---

## 4. Contrast, Color & Watermark Discipline

- **100% Solid Black Primary Text (`#000000`):** All body copy, headings, labels, list items, table/card details, and footnotes on light backgrounds must be pure solid black (`#000000`). On dark hero banners or diagram root nodes, use pure optical white (`#FFFFFF`).
- **No Low-Contrast Copy:** Never use faint grays, faded charcoals, translucent blacks, or muted brand colors for readable text.
- **Structural Brand Colors:** Reserve brand colors (e.g., deep greens, navies, golds, accents) strictly for:
  - Running headers and footers
  - Thick left/top card accent bars (`4.5px`–`5px`)
  - Section divider underlines (`2.5px`–`3px`)
  - Tinted card label strips and callout containers
  - Badges, status tags, and diagram root nodes
- **Subtle Watermarks Only:** Keep background watermarks at `opacity: 0.04`–`0.065` (max `0.07`), strictly behind foreground text (`z-index: 1–2` vs content `z-index: 5`) so text contrast is never degraded.

---

## 5. Single-Column Stacked Layout Principles

Eliminate narrow multi-column squeezes so readers scan cleanly top-to-bottom on a phone:

### Tables → Full-Width Stacked Key-Value / Term Cards
- Do **not** use narrow 2-column or multi-column tables for descriptive clauses or terms.
- Convert each row into a **full-width stacked card**:
  - **Top Label Strip:** Full-width tinted background (e.g., `#E8EFEA` or brand-appropriate tint), bottom hairline border, bold `16.5px–17.5px` label.
  - **Body Panel:** Pure white `#FFFFFF`, generous padding (`12px–16px` top/bottom, `16px–20px` left/right), `16px–17.5px` solid black text.
  - **Frame:** Crisp outer border (`1.5px solid #7D8C85`) with a thick `4.5px–5px` left brand accent bar (alternate primary/secondary brand accent colors for effortless visual scanning).

### Multi-Column Feature Grids → Stacked Numbered / Bulleted Cards
- Replace 2×2 or 3-column feature/pillar/proceeds grids with **full-width stacked cards**, one item per row, with bold `16.5px–17.5px` titles and generous vertical gaps (`12px–16px`).

### Horizontal Branching Diagrams → Full-Width Vertical Tree Flowcharts
- Avoid placing sibling flowchart branches side-by-side in narrow columns.
- Build a **vertical tree flowchart**:
  - Full-width dark-colored **Root Node** at top (`#FFFFFF` bold text + subtle brand bottom border).
  - Left-side **vertical connector rail** (`3px` thick) with crisp horizontal branch arrows pointing right into each full-width child card.
  - Centered **downward arrow** connecting sequential stages.
  - Every bullet inside every node remains full width at `15.5px–17px`.

### Format-Specific Guidance
- **Letterheads & Term Sheets:** Preserve official header/footer lockups and foot watermarks verbatim. Stack all terms, covenants, and legal clauses vertically; keep related cards grouped cleanly without splitting a card across pages.
- **Brochures & Company Profiles:** Lead with strong full-width visual hierarchy—one hero message per page/band, full-width image + caption stacks (never tiny side-by-side thumbnail captions), and clear section divider bars.
- **Pitch Decks (`16:9`):** One core thesis per slide, generous whitespace (30%+ open canvas), large `18px–22px` minimum body text, max 1–2 focal visual blocks per slide, no dense multi-column bullet walls.

---

## 6. Pagination, Whitespace & Canvas Budget

- **Decouple Page Count from Source Density:** Never force a dense 5-page desktop PDF back into 5 mobile pages. Expanding a 5-page term sheet to 9–11 balanced mobile pages is preferred when it delivers effortless reading.
- **Atomic Cards (Never Split):** Never break a card, callout box, or flowchart across a page boundary. Push the whole block to the next page cleanly.
- **Optimal Line Measure:** Use `32px–40px` horizontal page padding on A4 so `16.5px` body text lands cleanly at ~55–65 characters per line—the ideal reading rhythm.
- **Vertical Balance:**
  - Target **55%–85% fill** of the usable body canvas on each page so pages look intentional and balanced.
  - Leave generous vertical gaps (`12px–18px`) between cards.
  - Maintain a safe bottom buffer above running footers (e.g., end all body content by `y <= 755pt` on A4 when the footer zone starts below `765pt`).
  - Zero footer collisions and **zero blank trailing pages** (`page-break-after: auto` on the last sheet).

---

## 7. Build, Render & Visual Verification Checklist

When generating HTML-to-PDF documents under this skill:

1. **Self-Contained HTML:** Base64-embed all brand logos, icons, and watermarks directly into the HTML for portable, deterministic rendering.
2. **Headless Chrome PDF Export:**
   ```bash
   "C:\Program Files\Google\Chrome\Application\chrome.exe" --headless=new --disable-gpu --no-sandbox --print-to-pdf="<absolute_pdf_path>" --no-pdf-header-footer "<file_url>"
   ```
3. **Python f-string CSS Bullet Pitfall:** Never write unescaped `content: "\2022";` inside a Python f-string (Python parses `\202` as an octal escape, rendering broken glyphs like `▯2`). Always use a literal `•` (`content: "•";`) or double-escape as `\\2022`.
4. **Automated Bounding-Box Check (`pymupdf`):** Confirm total page count matches expected count and verify every page's body `max_y` sits safely above the footer limit (`<= 755.0pt` on A4).
5. **Mandatory Visual Inspection:** Export preview PNGs of **all** pages and inspect them visually to confirm:
   - Crisp, large, effortless readability even at phone-screen scale.
   - 100% solid black readable text and high-contrast structural borders.
   - Zero clipped text, overlapping elements, footer collisions, or broken glyphs.
   - Every single word of the user's original source text is preserved verbatim.
