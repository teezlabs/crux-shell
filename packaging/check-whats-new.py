#!/usr/bin/env python3
# Checks Assets/whats-new.json: valid JSON, at most 7 items an entry, each page a real settings page or empty,
# each symbol in the bundled Material Symbols subset. Pages come from SettingsWindow.qml, symbols from SymbolCodepoints.js.
# Usage: check-whats-new.py [path to whats-new.json]
import json, os, re, sys

MAX_ITEMS = 7
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(rel):
    with open(os.path.join(root, rel)) as f:
        return f.read()


def block(text, start, end, what):
    m = re.search(re.escape(start) + r"(.*?)" + re.escape(end), text, re.S)
    if not m:
        sys.exit("can't find %s in Modules/SettingsPanel/SettingsWindow.qml" % what)
    return m.group(1)


def settings_pages():
    qml = read("Modules/SettingsPanel/SettingsWindow.qml")
    # Plugin pages exist only while that plugin is installed, so they don't count.
    tabs = re.sub(r"\.concat\(Plugins\.idsFor\(.*", "", block(qml, "readonly property var tabs: [", "\n  ]\n", "the tabs model"))
    aliases = block(qml, "readonly property var tabAliases: ({", "})", "tabAliases")
    try:
        groups = json.loads("[" + tabs + "]")
        aliases = json.loads("{" + aliases + "}")
    except json.JSONDecodeError as e:
        sys.exit("can't read the tabs model or tabAliases in SettingsWindow.qml: %s" % e)
    pages = set(aliases)
    for g in groups:
        pages.add(g["id"])
        pages.update(g["id"] + "/" + p["id"] for p in g["pages"])
    if len(groups) < 2 or not any(g["pages"] for g in groups):
        sys.exit("the tabs model in SettingsWindow.qml looks empty")
    return pages


def symbols():
    names = set(re.findall(r'^\s*"(\w+)": 0x[0-9a-f]+,?$', read("Commons/SymbolCodepoints.js"), re.M))
    if not names:
        sys.exit("no symbols found in Commons/SymbolCodepoints.js")
    return names


def check(path):
    try:
        with open(path) as f:
            entries = json.load(f)
    except (OSError, json.JSONDecodeError) as e:
        return ["%s: %s" % (path, e)]
    if not isinstance(entries, list):
        return ["the file should be a list of entries"]
    pages, syms, problems = settings_pages(), symbols(), []
    for i, entry in enumerate(entries):
        name = "entry %d" % i
        if isinstance(entry, dict) and isinstance(entry.get("id"), str):
            name = "entry %r" % entry["id"]
        items = entry.get("items") if isinstance(entry, dict) else None
        if not isinstance(items, list):
            problems.append("%s: should be an object with an items list" % name)
            continue
        if len(items) > MAX_ITEMS:
            problems.append("%s: %d items, keep it to about five (%d at most)" % (name, len(items), MAX_ITEMS))
        for j, item in enumerate(items):
            where = "%s, item %d" % (name, j)
            if not isinstance(item, dict):
                problems.append("%s: should be an object" % where)
                continue
            if isinstance(item.get("title"), str):
                where += " (%r)" % item["title"]
            page, symbol = item.get("page"), item.get("symbol")
            if not (isinstance(page, str) and (page == "" or page in pages)):
                problems.append("%s: page %r isn't a settings page" % (where, page))
            if not (isinstance(symbol, str) and symbol in syms):
                problems.append("%s: symbol %r isn't in the bundled Material Symbols subset" % (where, symbol))
    return problems


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, "Assets/whats-new.json")
    problems = check(path)
    for p in problems:
        print(p)
    if problems:
        sys.exit(1)
    print("whats-new.json is fine")
