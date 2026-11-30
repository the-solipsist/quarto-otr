#!/usr/bin/env python3
"""Build _extensions/otr/otr-proceedings-reference.docx and extract the logo
from organiser-materials/Template - OTR Symposium 2026 Conference Proceedings.docx.

Preserves the organisers' exact A4 page setup, first-page and running headers,
footers, OTR logo, and embedded Raleway fonts, while updating word/styles.xml
so Pandoc/Quarto styles render cleanly in Raleway.
"""

from pathlib import Path
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "organiser-materials" / "Template - OTR Symposium 2026 Conference Proceedings.docx"
EXT = Path(__file__).resolve().parent
OUT_DOCX = EXT / "otr-proceedings-reference.docx"
OUT_LOGO = EXT / "otr-proceedings-logo.png"

W_NS = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
W = f"{{{W_NS}}}"
ET.register_namespace("w", W_NS)
ET.register_namespace("r", "http://schemas.openxmlformats.org/officeDocument/2006/relationships")
ET.register_namespace("mc", "http://schemas.openxmlformats.org/markup-compatibility/2006")
ET.register_namespace("w14", "http://schemas.microsoft.com/office/word/2010/wordml")
ET.register_namespace("w15", "http://schemas.microsoft.com/office/word/2012/wordml")
ET.register_namespace("wp", "http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing")
ET.register_namespace("a", "http://schemas.openxmlformats.org/drawingml/2006/main")
ET.register_namespace("pic", "http://schemas.openxmlformats.org/drawingml/2006/picture")


def make_rpr(pt=None, bold=False, italic=False, caps=False, color="000000", font="Raleway"):
    rpr = ET.Element(W + "rPr")
    if font:
        rf = ET.SubElement(rpr, W + "rFonts")
        for attr in ("ascii", "hAnsi", "eastAsia", "cs"):
            rf.set(W + attr, font)
    if bold:
        ET.SubElement(rpr, W + "b")
        ET.SubElement(rpr, W + "bCs")
    if italic:
        ET.SubElement(rpr, W + "i")
        ET.SubElement(rpr, W + "iCs")
    if caps:
        ET.SubElement(rpr, W + "caps")
    if color:
        ET.SubElement(rpr, W + "color", {W + "val": color})
    if pt is not None:
        val = str(int(round(pt * 2)))
        ET.SubElement(rpr, W + "sz", {W + "val": val})
        ET.SubElement(rpr, W + "szCs", {W + "val": val})
    return rpr


def make_ppr(jc=None, before=None, after=None, line=None, left=None, right=None, hanging=None, keep_next=False):
    ppr = ET.Element(W + "pPr")
    if keep_next:
        ET.SubElement(ppr, W + "keepNext")
        ET.SubElement(ppr, W + "keepLines")
    if any(x is not None for x in (before, after, line)):
        sp = ET.SubElement(ppr, W + "spacing")
        if before is not None:
            sp.set(W + "before", str(before))
        if after is not None:
            sp.set(W + "after", str(after))
        if line is not None:
            sp.set(W + "line", str(line))
            sp.set(W + "lineRule", "auto")
    if any(x is not None for x in (left, right, hanging)):
        ind = ET.SubElement(ppr, W + "ind")
        if left is not None:
            ind.set(W + "left", str(left))
        if right is not None:
            ind.set(W + "right", str(right))
        if hanging is not None:
            ind.set(W + "hanging", str(hanging))
    if jc:
        ET.SubElement(ppr, W + "jc", {W + "val": jc})
    return ppr


def upsert_style(root, style_id, name, ppr=None, rpr=None, based_on="Normal", stype="paragraph", outline_lvl=None):
    target = None
    for st in root.findall(W + "style"):
        if st.get(W + "styleId") == style_id:
            target = st
            break
    if target is None:
        target = ET.SubElement(root, W + "style", {W + "type": stype, W + "styleId": style_id})
        ET.SubElement(target, W + "name", {W + "val": name})
        if based_on:
            ET.SubElement(target, W + "basedOn", {W + "val": based_on})
        ET.SubElement(target, W + "qFormat")
    else:
        for child_tag in (W + "pPr", W + "rPr"):
            old = target.find(child_tag)
            if old is not None:
                target.remove(old)
    if ppr is not None:
        if outline_lvl is not None:
            ET.SubElement(ppr, W + "outlineLvl", {W + "val": str(outline_lvl)})
        target.append(ppr)
    elif outline_lvl is not None:
        p = ET.Element(W + "pPr")
        ET.SubElement(p, W + "outlineLvl", {W + "val": str(outline_lvl)})
        target.append(p)
    if rpr is not None:
        target.append(rpr)


def update_styles(xml_bytes: bytes) -> bytes:
    root = ET.fromstring(xml_bytes)

    # Update docDefaults to Raleway 10pt
    doc_def = root.find(W + "docDefaults")
    if doc_def is not None:
        rpr_def = doc_def.find(W + "rPrDefault")
        if rpr_def is not None:
            old_rpr = rpr_def.find(W + "rPr")
            if old_rpr is not None:
                rpr_def.remove(old_rpr)
            rpr_def.append(make_rpr(pt=10, color="000000", font="Raleway"))
        ppr_def = doc_def.find(W + "pPrDefault")
        if ppr_def is not None:
            old_ppr = ppr_def.find(W + "pPr")
            if old_ppr is not None:
                ppr_def.remove(old_ppr)
            ppr_def.append(make_ppr(after=160, line=259))

    # Core paragraph styles matching OTR Proceedings template
    upsert_style(root, "Normal", "Normal",
                 ppr=make_ppr(jc="left", after=160, line=259),
                 rpr=make_rpr(pt=10), based_on=None)
    upsert_style(root, "BodyText", "Body Text",
                 ppr=make_ppr(jc="left", after=160, line=259),
                 rpr=make_rpr(pt=10))
    upsert_style(root, "FirstParagraph", "First Paragraph",
                 ppr=make_ppr(jc="left", after=160, line=259),
                 rpr=make_rpr(pt=10), based_on="BodyText")
    upsert_style(root, "Compact", "Compact",
                 ppr=make_ppr(jc="left", before=0, after=60, line=250),
                 rpr=make_rpr(pt=10), based_on="BodyText")
    upsert_style(root, "Title", "Title",
                 ppr=make_ppr(jc="left", before=200, after=120, line=260),
                 rpr=make_rpr(pt=18, bold=False))
    upsert_style(root, "Subtitle", "Subtitle",
                 ppr=make_ppr(jc="left", before=0, after=120, line=259),
                 rpr=make_rpr(pt=11, italic=True))
    upsert_style(root, "Author", "Author",
                 ppr=make_ppr(jc="left", before=0, after=60, line=259),
                 rpr=make_rpr(pt=10, bold=True))
    upsert_style(root, "Affiliation", "Affiliation",
                 ppr=make_ppr(jc="left", before=0, after=60, line=240),
                 rpr=make_rpr(pt=8, bold=False))
    upsert_style(root, "Date", "Date",
                 ppr=make_ppr(jc="left", before=0, after=120, line=240),
                 rpr=make_rpr(pt=8, bold=False))
    upsert_style(root, "AbstractTitle", "Abstract Title",
                 ppr=make_ppr(jc="center", before=360, after=120, line=240, keep_next=True),
                 rpr=make_rpr(pt=11, bold=True, caps=True))
    upsert_style(root, "Abstract", "Abstract",
                 ppr=make_ppr(jc="both", before=40, after=160, line=240, left=720, right=720),
                 rpr=make_rpr(pt=10))
    upsert_style(root, "Keywords", "Keywords",
                 ppr=make_ppr(jc="left", before=80, after=180, line=259),
                 rpr=make_rpr(pt=10))

    # Headings: Level 1 is 11pt bold ALL CAPS per OTR template
    upsert_style(root, "Heading1", "heading 1",
                 ppr=make_ppr(jc="left", before=300, after=160, line=259, keep_next=True),
                 rpr=make_rpr(pt=11, bold=True, caps=True), outline_lvl=0)
    upsert_style(root, "Heading2", "heading 2",
                 ppr=make_ppr(jc="left", before=220, after=100, line=259, keep_next=True),
                 rpr=make_rpr(pt=10.5, bold=True), outline_lvl=1)
    upsert_style(root, "Heading3", "heading 3",
                 ppr=make_ppr(jc="left", before=160, after=80, line=259, keep_next=True),
                 rpr=make_rpr(pt=10, bold=True, italic=True), outline_lvl=2)
    upsert_style(root, "Heading4", "heading 4",
                 ppr=make_ppr(jc="left", before=120, after=60, line=259, keep_next=True),
                 rpr=make_rpr(pt=10, italic=True), outline_lvl=3)

    # References, footnotes, quotes, captions
    upsert_style(root, "Bibliography", "Bibliography",
                 ppr=make_ppr(jc="both", before=0, after=140, line=240, left=284, hanging=284),
                 rpr=make_rpr(pt=10))
    upsert_style(root, "FootnoteText", "footnote text",
                 ppr=make_ppr(jc="left", before=0, after=60, line=240),
                 rpr=make_rpr(pt=8.5))
    upsert_style(root, "BlockText", "Block Text",
                 ppr=make_ppr(jc="left", before=80, after=140, line=240, left=560, right=560),
                 rpr=make_rpr(pt=9.5))
    upsert_style(root, "Caption", "Caption",
                 ppr=make_ppr(jc="left", before=100, after=140, line=240),
                 rpr=make_rpr(pt=9, italic=True))
    upsert_style(root, "ImageCaption", "Image Caption",
                 ppr=make_ppr(jc="left", before=80, after=160, line=240),
                 rpr=make_rpr(pt=9, italic=True), based_on="Caption")
    upsert_style(root, "TableCaption", "Table Caption",
                 ppr=make_ppr(jc="left", before=140, after=80, line=240, keep_next=True),
                 rpr=make_rpr(pt=9, italic=True), based_on="Caption")

    return ET.tostring(root, encoding="utf-8", xml_declaration=True)


def clean_document_body(xml_bytes: bytes) -> bytes:
    """Keep sectPr (headers, footers, A4 margins) and a single empty paragraph."""
    root = ET.fromstring(xml_bytes)
    body = root.find(W + "body")
    sect_pr = body.find(W + "sectPr")
    for child in list(body):
        if child is not sect_pr:
            body.remove(child)
    p = ET.Element(W + "p")
    body.insert(0, p)
    return ET.tostring(root, encoding="utf-8", xml_declaration=True)


def clean_footer_rels(xml_bytes: bytes) -> bytes:
    """Replace Outlook SafeLinks wrapper with direct CC-BY-4.0 URL."""
    text = xml_bytes.decode("utf-8")
    if "safelinks.protection.outlook.com" in text:
        import re
        text = re.sub(
            r'Target="https://eur03\.safelinks\.protection\.outlook\.com/[^"]*"',
            'Target="https://creativecommons.org/licenses/by/4.0/"',
            text,
        )
    return text.encode("utf-8")


def main():
    if not SRC.exists():
        raise FileNotFoundError(f"Missing organiser template: {SRC}")

    with zipfile.ZipFile(SRC, "r") as zin, zipfile.ZipFile(OUT_DOCX, "w", zipfile.ZIP_DEFLATED) as zout:
        for item in zin.infolist():
            data = zin.read(item.filename)
            if item.filename == "word/media/image1.png":
                OUT_LOGO.write_bytes(data)
            if item.filename == "word/styles.xml":
                data = update_styles(data)
            elif item.filename == "word/document.xml":
                data = clean_document_body(data)
            elif item.filename == "word/_rels/footer2.xml.rels":
                data = clean_footer_rels(data)
            zout.writestr(item, data)

    print(f"Wrote {OUT_DOCX} ({OUT_DOCX.stat().st_size} bytes)")
    print(f"Wrote {OUT_LOGO} ({OUT_LOGO.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
