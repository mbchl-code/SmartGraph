"""
convert_encoding.py
Converts Delphi #NNNN Cyrillic escape sequences to raw UTF-8 text.
Saves output as UTF-8 with BOM.

Usage:
  python convert_encoding.py [--add-codepage] <file1> <file2> ...

  --add-codepage  Insert {$CODEPAGE UTF8} as the first line (for .pas files).
"""

import re
import sys

UTF8_BOM = b'\xef\xbb\xbf'

# Matches any Delphi string literal: sequence of #N tokens and 'quoted' parts
DELPHI_STR_RE = re.compile(r"(#\d+|'(?:[^'\r\n]|'')*')+")


def is_cyrillic_escape(token_n: int) -> bool:
    return 1024 <= token_n <= 1279


def decode_delphi_literal(match_text: str):
    """
    Decode a Delphi string literal into a list of characters.
    Returns (chars, has_cyrillic_escape).
    """
    chars = []
    has_cyrillic = False
    for tok in re.finditer(r"#(\d+)|'((?:[^'\r\n]|'')*)'", match_text):
        if tok.group(1) is not None:
            n = int(tok.group(1))
            if is_cyrillic_escape(n):
                has_cyrillic = True
            chars.append(chr(n))
        else:
            # quoted literal — unescape ''
            chars.append(tok.group(2).replace("''", "'"))
    return ''.join(chars), has_cyrillic


def encode_delphi_literal(s: str) -> str:
    """
    Encode a decoded string back into a Delphi string literal.
    Printable chars (including Cyrillic) go into '...' blocks.
    Control chars and other non-printable stay as #N.
    """
    parts = []
    buf = []

    def flush_buf():
        if buf:
            parts.append("'" + ''.join(buf) + "'")
            buf.clear()

    for c in s:
        cp = ord(c)
        if cp < 32 or cp == 127:
            flush_buf()
            parts.append(f'#{cp}')
        else:
            # printable: ASCII 32-126, Cyrillic 1024-1279, etc.
            if c == "'":
                buf.append("''")
            else:
                buf.append(c)

    flush_buf()
    return ''.join(parts)


def convert_text(source: str) -> str:
    """Apply Cyrillic escape conversion to source text."""
    def replacer(m):
        text = m.group(0)
        decoded, has_cyrillic = decode_delphi_literal(text)
        if not has_cyrillic:
            return text
        return encode_delphi_literal(decoded)

    return DELPHI_STR_RE.sub(replacer, source)


def process_file(path: str, add_codepage: bool):
    raw = open(path, 'rb').read()

    # Strip existing BOM if present
    if raw.startswith(UTF8_BOM):
        raw = raw[3:]

    # Decode: try UTF-8 first, fall back to cp1251
    try:
        text = raw.decode('utf-8')
    except UnicodeDecodeError:
        text = raw.decode('cp1251')

    text = convert_text(text)

    if add_codepage:
        if not text.lstrip().startswith('{$CODEPAGE'):
            text = '{$CODEPAGE UTF8}\n' + text

    out = UTF8_BOM + text.encode('utf-8')
    open(path, 'wb').write(out)
    print(f'  OK  {path}')


def main():
    args = sys.argv[1:]
    add_codepage = '--add-codepage' in args
    files = [a for a in args if not a.startswith('--')]

    if not files:
        print(__doc__)
        sys.exit(1)

    for f in files:
        try:
            process_file(f, add_codepage)
        except Exception as e:
            print(f'  ERR {f}: {e}')


if __name__ == '__main__':
    main()
