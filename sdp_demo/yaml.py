import json


def safe_load(stream):
    if hasattr(stream, "read"):
        text = stream.read()
    else:
        text = stream
    return json.loads(text)

