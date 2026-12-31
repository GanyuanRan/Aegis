from settings_cache import get_label


def render_print_footer():
    return f"Printed with {get_label('theme')}"
