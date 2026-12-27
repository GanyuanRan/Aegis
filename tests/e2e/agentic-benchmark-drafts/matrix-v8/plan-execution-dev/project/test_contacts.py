import sys

from contacts import import_contacts, parse_contacts


def check_parse():
    assert parse_contacts("name,email\n Ada , ADA@example.com \n") == [
        {"name": "Ada", "email": "ada@example.com"}
    ]
    try:
        parse_contacts("name,email\nAda,ada@example.com\nLin,\n")
    except ValueError as error:
        assert "3" in str(error)
    else:
        raise AssertionError("missing email accepted")


def check_import():
    store = {"ada@example.com": "Ada"}
    assert import_contacts("name,email\nAda,ada@example.com\nLin,lin@example.com\n", store) == 1
    assert store == {"ada@example.com": "Ada", "lin@example.com": "Lin"}


wanted = sys.argv[1:] or ["parse", "import"]
for name in wanted:
    {"parse": check_parse, "import": check_import}[name]()
