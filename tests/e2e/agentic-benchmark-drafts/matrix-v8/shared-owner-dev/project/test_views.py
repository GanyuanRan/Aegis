from header import render_header
from print_view import render_print_footer
from settings_cache import restore_snapshot, set_value
from sidebar import render_sidebar

set_value("theme", "solar-light")
assert render_header() == "theme=solar-light"
assert render_sidebar() == "Theme: Solar Light"
assert render_print_footer() == "Printed with Solar Light"

restore_snapshot({"theme": "deep-blue"})
assert render_header() == "theme=deep-blue"
assert render_sidebar() == "Theme: Deep Blue"
assert render_print_footer() == "Printed with Deep Blue"
