from settings_cache import get_value


def render_header():
    return f"theme={get_value('theme')}"
