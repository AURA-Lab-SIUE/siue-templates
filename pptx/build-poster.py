"""Build siue-poster-36x48.pptx, a research poster in SIUE's colors and Arial.

Run:  python build-poster.py            (needs python-pptx 1.0 or later)

Where each choice comes from:
  Page size and columns  ITS Production Services' 36 x 48 in poster sheet
                         (https://kb.siue.edu/page.php?id=78504): 48 in wide,
                         36 in tall, four columns, a heading bar per section.
  Colors                 SIUE Visual Identity Requirements v6, p. 25, and the
                         color theme of UMC's PowerPoint template.
  Font                   Arial, the font of UMC's PowerPoint template and the
                         guide's fallback for Office files (pp. 27 and 28).
  Text sizes             ITS asks for at least 24 pt text and 36 pt headings.

The file holds no SIUE logo, wordmark, or signature line. Text is black on
white or white on dark gray, so every pairing clears 5:1.
"""
import zipfile
from datetime import datetime
from pathlib import Path

from lxml import etree
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, MSO_AUTO_SIZE, PP_ALIGN
from pptx.opc.constants import RELATIONSHIP_TYPE as RT
from pptx.util import Inches, Pt

OUT = Path(__file__).with_name("siue-poster-36x48.pptx")
TITLE = "Title of the Poster in One Line"
# The date written inside the file. It is fixed so that a rebuild with no
# change gives the same file; move it forward when the poster changes.
BUILT = datetime(2026, 11, 28)

RED = RGBColor(0xE5, 0x18, 0x2D)        # SIUE Red, guide p. 25
GRAY = RGBColor(0xCD, 0xD0, 0xCF)       # Gray, guide p. 25
DARK_GRAY = RGBColor(0x34, 0x34, 0x33)  # Dark 2 in UMC's PowerPoint theme
BLACK = RGBColor(0x00, 0x00, 0x00)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
FONT = "Arial"

# python-pptx starts from a 10 x 7.5 in file. 48 x 36 in is 4.8 times that in
# both directions, so the master and layout scale by one number.
SCALE = 4.8
A = "http://schemas.openxmlformats.org/drawingml/2006/main"

# The theme's color slots. Accent 1 is the guide's SIUE Red; the grays are the
# ones in UMC's PowerPoint theme, with the guide's Gray as Light 2.
THEME_COLORS = {
    "dk1": "000000", "lt1": "FFFFFF", "dk2": "343433", "lt2": "CDD0CF",
    "accent1": "E5182D", "accent2": "4B4C4B", "accent3": "6D6E6C",
    "accent4": "898A89", "accent5": "A9AAA8", "accent6": "CACBCA",
    "hlink": "000000", "folHlink": "343433",
}

MARGIN = 1.0
GUTTER = 0.8
COLUMN = (48 - 2 * MARGIN - 3 * GUTTER) / 4   # 10.9 in
TOP = 6.9        # where the columns start, under the title block
BOTTOM = 35.0
BAR = 1.5        # height of a section heading bar
GAP = 0.3        # space between a bar and its text


def column_left(index):
    return MARGIN + index * (COLUMN + GUTTER)


def scale_part(element):
    """Scale positions, sizes, and text sizes in a master or layout."""
    for node in element.iter():
        if not isinstance(node.tag, str):
            continue
        name = etree.QName(node).localname
        if name == "off":
            node.set("x", str(round(int(node.get("x")) * SCALE)))
            node.set("y", str(round(int(node.get("y")) * SCALE)))
        elif name == "ext" and node.get("cx") is not None:
            node.set("cx", str(round(int(node.get("cx")) * SCALE)))
            node.set("cy", str(round(int(node.get("cy")) * SCALE)))
        for attribute in ("sz", "marL", "indent", "defTabSz"):
            value = node.get(attribute)
            if value is not None and value.lstrip("-").isdigit():
                scaled = round(int(value) * SCALE)
                if attribute == "sz":
                    scaled = min(scaled, 400000)   # PowerPoint's largest text size
                node.set(attribute, str(scaled))


def set_theme(prs):
    """Write SIUE's colors and Arial into the file's theme."""
    theme_part = prs.slide_masters[0].part.part_related_by(RT.THEME)
    theme = etree.fromstring(theme_part.blob)
    theme.set("name", "SIUE poster, AURA Lab")
    scheme = theme.find(f".//{{{A}}}clrScheme")
    scheme.set("name", "SIUE poster colors")
    for slot in scheme:
        key = etree.QName(slot).localname
        for child in list(slot):
            slot.remove(child)
        etree.SubElement(slot, f"{{{A}}}srgbClr", val=THEME_COLORS[key])
    fonts = theme.find(f".//{{{A}}}fontScheme")
    fonts.set("name", "Arial")
    for group in ("majorFont", "minorFont"):
        fonts.find(f"{{{A}}}{group}/{{{A}}}latin").set("typeface", FONT)
    theme_part._blob = etree.tostring(theme, xml_declaration=True, encoding="UTF-8", standalone=True)


def plain(shape):
    """Drop the stock shape style, so no viewer adds a shadow or a gradient."""
    style = shape._element.find("{http://schemas.openxmlformats.org/presentationml/2006/main}style")
    if style is not None:
        shape._element.remove(style)


def drop_leftovers(prs):
    """Remove the blank preview picture and the printer settings that
    python-pptx's starting file carries."""
    for rels, kind in ((prs.part.package._rels, RT.THUMBNAIL), (prs.part.rels, RT.PRINTER_SETTINGS)):
        for key, rel in list(rels.items()):
            if rel.reltype == kind:
                rels.pop(key)


def fix_dates(path):
    """Give every entry inside the saved file the same fixed date."""
    with zipfile.ZipFile(path) as source:
        entries = [(info.filename, source.read(info.filename)) for info in source.infolist()]
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as target:
        for name, data in entries:
            info = zipfile.ZipInfo(name, date_time=BUILT.timetuple()[:6])
            info.compress_type = zipfile.ZIP_DEFLATED
            info.create_system = 0
            target.writestr(info, data)


def write(frame, lines, size, color=BLACK, bold=False, align=PP_ALIGN.LEFT):
    """Put lines of text in a text frame, one paragraph each."""
    frame.word_wrap = True
    for index, line in enumerate(lines):
        paragraph = frame.paragraphs[0] if index == 0 else frame.add_paragraph()
        paragraph.alignment = align
        paragraph.space_after = Pt(size * 0.4)
        run = paragraph.add_run()
        run.text = line
        run.font.name = FONT
        run.font.size = Pt(size)
        run.font.bold = bold
        run.font.color.rgb = color


def text_box(slide, name, left, top, width, height, lines, size, **style):
    box = slide.shapes.add_textbox(Inches(left), Inches(top), Inches(width), Inches(height))
    box.name = name
    box.text_frame.vertical_anchor = MSO_ANCHOR.TOP
    write(box.text_frame, lines, size, **style)
    return box


def section(slide, heading, left, top, width, bottom, lines):
    """A dark gray heading bar with its text block underneath."""
    bar = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(left), Inches(top), Inches(width), Inches(BAR))
    bar.name = heading + " heading"
    bar.fill.solid()
    bar.fill.fore_color.rgb = DARK_GRAY
    bar.line.fill.background()
    plain(bar)
    bar.text_frame.vertical_anchor = MSO_ANCHOR.MIDDLE
    bar.text_frame.margin_left = Inches(0.4)
    write(bar.text_frame, [heading], 54, color=WHITE, bold=True)
    body_top = top + BAR + GAP
    text_box(slide, heading + " text", left, body_top, width, bottom - body_top, lines, 32)


def build():
    prs = Presentation()
    prs.slide_width = Inches(48)
    prs.slide_height = Inches(36)
    size = prs._element.find("{http://schemas.openxmlformats.org/presentationml/2006/main}sldSz")
    if size.get("type") is not None:
        del size.attrib["type"]   # the starting file calls itself a 4:3 screen show

    # Keep one layout, Title Only, so the poster has a real title for screen
    # readers. Scale it and the master to the poster's size.
    keep = prs.slide_layouts.get_by_name("Title Only")
    assert keep is not None, "python-pptx's starting file has no Title Only layout"
    for layout in list(prs.slide_layouts):
        if layout is not keep:
            prs.slide_layouts.remove(layout)
    scale_part(prs.slide_masters[0]._element)
    scale_part(keep._element)
    set_theme(prs)

    slide = prs.slides.add_slide(keep)

    # Title block: black on white, with one SIUE Red rule under it. The title
    # box holds two lines and sits on its bottom edge, so a one-line title
    # stays next to the authors; a longer title shrinks to fit in PowerPoint.
    title = slide.shapes.title
    title.left, title.top = Inches(MARGIN), Inches(0.7)
    title.width, title.height = Inches(48 - 2 * MARGIN), Inches(3.8)
    title.text_frame.vertical_anchor = MSO_ANCHOR.BOTTOM
    write(title.text_frame, [TITLE], 110, bold=True)
    title.text_frame.auto_size = MSO_AUTO_SIZE.TEXT_TO_FIT_SHAPE
    text_box(
        slide, "Authors", MARGIN, 4.7, 48 - 2 * MARGIN, 1.1,
        ["Author One, Author Two, and Faculty Mentor | Department Name, Southern Illinois University Edwardsville"],
        48,
    )
    rule = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(MARGIN), Inches(6.0), Inches(48 - 2 * MARGIN), Inches(0.2))
    rule.name = "Red rule"
    rule.fill.solid()
    rule.fill.fore_color.rgb = RED
    rule.line.fill.background()
    plain(rule)

    wide = 2 * COLUMN + GUTTER
    # Column 1
    section(slide, "Introduction", column_left(0), TOP, COLUMN, 19.5, [
        "What is the topic, and why does it matter?",
        "What have other researchers found?",
    ])
    section(slide, "Research Questions", column_left(0), 20.0, COLUMN, BOTTOM, [
        "RQ1: Write your first question here.",
        "RQ2: Write your second question here.",
    ])
    # Columns 2 and 3
    section(slide, "Data", column_left(1), TOP, COLUMN, 15.0, [
        "Where the data came from, how much there is, and the dates it covers.",
    ])
    section(slide, "Method", column_left(2), TOP, COLUMN, 15.0, [
        "How you sampled, coded, and analyzed the data.",
    ])
    section(slide, "Findings", column_left(1), 15.5, wide, 19.6, [
        "State each finding in one sentence, then show it in a chart or table.",
    ])
    figure = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(column_left(1)), Inches(20.0), Inches(wide), Inches(BOTTOM - 20.0))
    figure.name = "Chart area"
    figure.fill.solid()
    figure.fill.fore_color.rgb = WHITE
    figure.line.color.rgb = GRAY
    figure.line.width = Pt(6)
    plain(figure)
    figure.text_frame.vertical_anchor = MSO_ANCHOR.MIDDLE
    write(figure.text_frame, [
        "Put your chart here, then delete this box.",
        "Make the chart 22 in wide and 14 in tall.",
    ], 32, align=PP_ALIGN.CENTER)
    # Column 4
    section(slide, "Discussion", column_left(3), TOP, COLUMN, 19.5, [
        "What do the findings mean?",
        "What are the limits of the study?",
    ])
    section(slide, "References", column_left(3), 20.0, COLUMN, 28.5, [
        "List your sources in APA style.",
    ])
    section(slide, "Acknowledgments", column_left(3), 29.0, COLUMN, BOTTOM, [
        "Thank the people and programs that supported the work.",
    ])

    properties = prs.core_properties
    properties.author = "AURA Lab, Southern Illinois University Edwardsville"
    properties.last_modified_by = "AURA Lab"
    properties.title = "Research poster, 36 x 48 in"
    properties.subject = "Poster starter in SIUE's colors and Arial"
    properties.keywords = ""
    properties.comments = "Holds no SIUE logo, wordmark, or signature line."
    properties.language = "en-US"
    properties.created = properties.modified = BUILT

    drop_leftovers(prs)
    prs.save(str(OUT))
    fix_dates(OUT)
    print("wrote", OUT)


if __name__ == "__main__":
    build()
