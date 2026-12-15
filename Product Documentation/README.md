# FieldOps product documentation

Brochures and user guides. Brochures are A4 landscape, ready to print or share. Open `index.html` to browse them all.

| File (PDF) | For |
| --- | --- |
| `FieldOps_Brochure_00_Master` | Everyone: the whole product |
| `FieldOps_Brochure_01_Field_Worker` | Field workers (Marathi + English) |
| `FieldOps_Brochure_02_Inspector` | Inspectors (Marathi + English) |
| `FieldOps_Brochure_03_Ward_Inspector` | Ward inspectors |
| `FieldOps_Brochure_04_Office_Staff` | Office staff |
| `FieldOps_Brochure_05_Administrator` | Administrators |
| `FieldOps_Brochure_06_Citizen` | Citizens (Marathi + English) |
| `FieldOps_Brochure_07_Technical_Team` | SMKMC IT team |

`web/` holds the same brochures as single-file web pages. Screens, maps and numbers inside the device
pictures are illustrations with sample data; ward shapes are not the official boundaries.

## Change a brochure

Edit the file in `_source/brochures/`, then run `node build.js` in `_source/` (add `03` to build only that one).
It needs Node and Chrome or Edge, no packages, and rewrites the PDF and the web page.
`python preview.py 03 <folder>` writes a PNG of each page (needs PyMuPDF). Icons: Lucide (ISC licence).

## Guides

`Guides/English` and `Guides/Marathi` hold a master guide and one guide per role, as Word files and PDFs:
key points, daily steps, how the app or website works, and what to do for each message.
The master guide lists every message with its code and who can fix it.

Text: `_source/guides/content.py` (guides), `shared.py` (sections used by several guides) and `errors.py`
(what to do for each message). Message texts come from `openapi/error-messages.json`, and the build stops if
a message there has no advice. Rebuild with `python build.py` in `_source/guides/` (add `01` for one role);
it needs python-docx, PyMuPDF, Node, Chrome or Edge, and Microsoft Word. A rebuild overwrites changes made
in the Word files, such as contacts you filled in. Then run `python index.py` in `_source/`.
