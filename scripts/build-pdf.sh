#!/usr/bin/env bash
set -Eeuo pipefail

# --------------------------------------------------
# Configuration
# --------------------------------------------------

INPUT_MD="${1:-}"
TEMPLATE="templates/notes-a4.typ"

# --------------------------------------------------
# Validate input
# --------------------------------------------------

if [[ -z "$INPUT_MD" ]]; then
    echo "Usage: $0 notes/<semester>/<subject>/<topic>.md"
    exit 1
fi

if [[ ! -f "$INPUT_MD" ]]; then
    echo "ERROR: Input Markdown file not found: $INPUT_MD"
    exit 1
fi

if [[ "$INPUT_MD" != *.md ]]; then
    echo "ERROR: Input file must have a .md extension."
    exit 1
fi

if [[ "$INPUT_MD" != notes/* ]]; then
    echo "ERROR: Input must be inside the notes/ directory."
    exit 1
fi

if [[ ! -f "$TEMPLATE" ]]; then
    echo "ERROR: Typst template not found: $TEMPLATE"
    exit 1
fi

# --------------------------------------------------
# Validate dependencies
# --------------------------------------------------

for cmd in python3 pandoc mmdc typst; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: Required dependency missing: $cmd"
        exit 1
    fi
done

# --------------------------------------------------
# Resolve paths
# --------------------------------------------------

BASENAME="$(basename "$INPUT_MD" .md)"
REL_PATH="${INPUT_MD#notes/}"
REL_DIR="$(dirname "$REL_PATH")"

OUT_DIR="pdfs/$REL_DIR"
OUTPUT_PDF="$OUT_DIR/$BASENAME.pdf"

mkdir -p "$OUT_DIR"

# --------------------------------------------------
# Temporary workspace
# --------------------------------------------------

WORK_DIR="$(mktemp -d .build-pdf.XXXXXX)"
trap 'rm -rf "$WORK_DIR"' EXIT

echo "Building PDF: $INPUT_MD"

# --------------------------------------------------
# Render Mermaid diagrams
# --------------------------------------------------

python3 - "$INPUT_MD" "$WORK_DIR" <<'PY'
import re
import subprocess
import sys
from pathlib import Path

src = Path(sys.argv[1])
work = Path(sys.argv[2])

text = src.read_text(encoding="utf-8")
counter = 0

def render_mermaid(match):
    global counter
    counter += 1

    diagram = work / f"diagram_{counter}.mmd"
    image = work / f"diagram_{counter}.png"

    diagram.write_text(
        match.group(1).strip() + "\n",
        encoding="utf-8"
    )

    print(f"Rendering Mermaid diagram {counter}...")

    subprocess.run(
        [
            "mmdc",
            "-p", "config/puppeteer-config.json",
            "-c", "config/mermaid-config.json",
            "-i", str(diagram),
            "-o", str(image),
            "-b", "transparent",
            "-s", "3",
        ],
        check=True,
    )

    return f"![Diagram {counter}]({image.name})"


processed, count = re.subn(
    r"```mermaid[ \t]*\r?\n(.*?)```",
    render_mermaid,
    text,
    flags=re.DOTALL | re.IGNORECASE,
)

output = work / "processed.md"
output.write_text(processed, encoding="utf-8")

print(f"Rendered {count} Mermaid diagram(s).")
PY

# --------------------------------------------------
# Compile Markdown to A4 PDF
# --------------------------------------------------

echo "Compiling PDF using Pandoc + Typst..."

INPUT_DIR="$(cd "$(dirname "$INPUT_MD")" && pwd)"

TYPST_SOURCE="$WORK_DIR/document.typ"

pandoc "$WORK_DIR/processed.md" \
    --from=markdown+tex_math_dollars \
    --to=typst \
    --wrap=none \
    --template="$TEMPLATE" \
    --resource-path="$WORK_DIR:$INPUT_DIR" \
    -o "$TYPST_SOURCE"

python3 - "$TYPST_SOURCE" <<'PY'
import re
import struct
import sys
from pathlib import Path

source = Path(sys.argv[1])
text = source.read_text(encoding="utf-8")

# Pandoc 3.1 (texmath) emits Typst names such as dot.circle that
# current Typst no longer accepts. Use the Unicode operators, which
# are valid in every Typst version.
CIRCLED = {
    "dot": "\u2299",    # \odot
    "plus": "\u2295",   # \oplus
    "times": "\u2297",  # \otimes
    "minus": "\u2296",  # \ominus
}
for base, char in CIRCLED.items():
    for suffix in ("circle", "o"):
        name = f"{base}.{suffix}"
        text = re.sub(
            r"(?<![\w.])" + re.escape(name) + r"(?![\w.])", char, text
        )

# Fallback for older Pandoc: renamed Typst symbols.
RENAMED = {"angle.l": "chevron.l", "angle.r": "chevron.r"}
for old, new in RENAMED.items():
    text = re.sub(r"(?<![\w.])" + re.escape(old) + r"(?![\w.])", new, text)

# Other pandoc names that current Typst renamed (math only):
#   \setminus: diff -> without; \cap, \bigcap: sect(.big) -> inter
RULES = [
    (r"(?<![A-Za-z0-9.])diff(?![A-Za-z0-9.])", "without"),
    (r"(?<![A-Za-z0-9.])sect(?![A-Za-z0-9])", "inter"),
]


def fix_math(match):
    body = match.group(0)
    for pattern, repl in RULES:
        body = re.sub(pattern, repl, body)
    return body


text = re.sub(
    r"(?<!\\)\$(?:\\.|[^$\\])+\$",
    fix_math,
    text,
    flags=re.DOTALL,
)


def fix_boxed(src):
    # \boxed{...} becomes #box([...]) inside math. The [...] is
    # markup, so "_", "^" and "(" in it are not parsed as math and
    # Typst reports an unclosed delimiter. Use a math block instead.
    out = []
    i = 0
    while True:
        j = src.find("#box([", i)
        if j < 0:
            out.append(src[i:])
            return "".join(out)
        out.append(src[i:j])
        k = j + len("#box([")
        depth = 1
        while depth and k < len(src):
            if src[k] == "[":
                depth += 1
            elif src[k] == "]":
                depth -= 1
            k += 1
        # src[k-1] is the "]" closing the content block
        out.append("#box($" + src[j + len("#box(["):k - 1] + "$")
        i = k


text = fix_boxed(text)
# \Big[ and friends become #scale(...)[bracket.l]; as markup that
# prints the literal word, so wrap the symbol name in math mode.
text = re.sub(
    r"(#scale\([^)]*\))\[([a-z.]+)\]",
    r"\1[$\2$]",
    text,
)
# **Bold**(x) becomes #strong[Bold](x), which Typst reads as a call
# on the content. Emit the parenthesis as a symbol instead.
text = re.sub(
    r"(#(?:strong|emph)\[[^\[\]]*\])\(",
    r"\1#sym.paren.l#[]",
    text,
)

# Size PNG diagrams: natural size (px / scale * 0.75 pt), capped
# at the text width.
SCALE = 3
MAX_PT = 470


def size_image(match):
    name = match.group(1)
    with open(source.parent / name, "rb") as fh:
        head = fh.read(24)
    px = struct.unpack(">I", head[16:20])[0]
    pt = px / SCALE * 0.75
    width = "100%" if pt >= MAX_PT else f"{pt:.1f}pt"
    return f'image("{name}", width: {width}'


text = re.sub(r'image\("(diagram_\d+\.png)"', size_image, text)
source.write_text(text, encoding="utf-8")
PY

typst compile --root . "$TYPST_SOURCE" "$OUTPUT_PDF"

# --------------------------------------------------
# Verify output
# --------------------------------------------------

if [[ ! -s "$OUTPUT_PDF" ]]; then
    echo "ERROR: PDF generation failed or produced an empty file."
    exit 1
fi

echo ""
echo "=========================================="
echo "PDF generated successfully!"
echo "Output: $OUTPUT_PDF"
echo "=========================================="
