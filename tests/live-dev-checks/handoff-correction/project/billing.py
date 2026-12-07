"""Invoice rendering."""

from flags_file import get_flag


def invoice_format():
    return "pdf" if get_flag("invoice_pdf") else "html"
