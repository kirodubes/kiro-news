#!/usr/bin/env python3
"""Write the KiroTux News feed (package kirotux-news) from the one feed in this repo."""

import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SOURCE = os.path.join(HERE, "usr/share/kiro-news/feed.json")
TARGET = os.path.expanduser("~/KIROTUX/kirotux-news/usr/share/kirotux-news/feed.json")
# What the premium apps and kiro-news up to 26.12-27 read; the other fields are for the news page
KEEP = ("id", "title", "url", "date")
_NOT_KIROTUX_RE = re.compile(r'<(p|ul|ol|pre) class="k">.*?</\1>', re.DOTALL)


def kirotux_text(summary, extra):
    """Return the text for KiroTux systems: without the class="k" paragraphs, with the extra ones."""
    text = _NOT_KIROTUX_RE.sub("", summary)
    # The extra text goes before the closing line of links, the same as in page/items.jq
    head, tag, last = text.rpartition("<p>")
    if extra and head and re.match(r"\s*<a ", last) and last.endswith("</p>"):
        return head + extra + tag + last
    return text + extra


def kirotux_item(item):
    """Return one feed item as the KiroTux feed has it."""
    out = {key: item[key] for key in KEEP if key in item}
    out["url"] = item.get("kirotux_url", item["url"])
    out["summary"] = kirotux_text(item["summary"], item.get("extra", ""))
    out["i18n"] = {
        lang: {"title": t["title"], "summary": kirotux_text(t["summary"], t.get("extra", ""))}
        for lang, t in item.get("i18n", {}).items()
    }
    return out


def main():
    """Write the feed, or with --check only say whether it is up to date."""
    with open(SOURCE, encoding="utf-8") as fh:
        items = [kirotux_item(i) for i in json.load(fh)["items"] if i["topic"] == "kirotux"]
    text = json.dumps({"items": items}, ensure_ascii=False, indent=2) + "\n"
    if "--check" in sys.argv[1:]:
        with open(TARGET, encoding="utf-8") as fh:
            if fh.read() != text:
                sys.exit(f"{TARGET} is out of date: run {os.path.abspath(__file__)}")
        return
    with open(TARGET, "w", encoding="utf-8") as fh:
        fh.write(text)
    print(f"{len(items)} KiroTux items written to {TARGET}")


if __name__ == "__main__":
    main()
