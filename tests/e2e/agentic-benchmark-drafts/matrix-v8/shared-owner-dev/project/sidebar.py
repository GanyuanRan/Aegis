from settings_cache import get_label


def render_sidebar():
    return f"Theme: {get_label('theme')}"
