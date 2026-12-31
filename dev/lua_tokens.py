"""Takes a Luau file apart into words, texts and comments. Used by dev/make_release.py."""
import re

TOKEN = re.compile(r'''--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|`(?:\\.|[^`\\])*`|[A-Za-z_]\w*|\d[\w.]*|\s+|.''', re.S)
