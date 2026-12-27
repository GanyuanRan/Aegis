_values = {}
_labels = {}


def set_value(key, value):
    _values[key] = value
    _labels.pop(key, None)


def get_value(key):
    return _values[key]


def get_label(key):
    if key not in _labels:
        _labels[key] = _values[key].replace("-", " ").title()
    return _labels[key]


def restore_snapshot(snapshot):
    _values.clear()
    _values.update(snapshot)
