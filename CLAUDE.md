# kiro-news — project notes

In-system news notifier for Kiro (Arch RSS + Kiro signed JSON feed). Source repo;
packaged by `KIRO-PKG-BUILD-APPS/kiro-news` → nemesis_repo → kirodubes/kiro-news.

Design spec: `~/KIRO/kiro-news-channel-DESIGN.md`.

Key invariants:
- The Kiro (`json`, `verify=signed`) source must never display without a valid
  minisign signature. The private key is Erik's, kept off-repo; only `kiro.pub`
  ships.
- The client is headless (systemd user timer) — keep logging lean, no banners.
- One bad source must never abort the others.
- A release item's version must match the released ISO's file name exactly. The local flow scripts check this
  before building and stop on a mismatch.

One feed (since 2026-12-25; Erik: "just text does not sell at all"):
- **Every item goes in this feed, KiroTux items too**, once. Then run `./make-kirotux-feed.py`: it writes the feed of the `kirotux-news`
  package (the premium apps read it). Never edit that one by hand. `~/.bin/check-news-releases.sh` stops a flow when it is out of date.
- `topic` (required): `kiro`, `kirotux`, `kiro-nixos`, `gaming` or `atelier`. It decides the filter. A new topic = also `page_filters` in
  the client, the names and default pictures in `page/items.jq`, and the check script.
- `big: true` on a KiroTux item = people without KiroTux get a notification too (a release, something a visitor would notice). They see the
  other KiroTux items only on the page. Premium app updates and small fixes: no `big`.
- **Every item gets its own fitting picture, and a video whenever we have a public one that fits** (Erik, 2026-12-30). Look before publishing: the `video` fields
  already in the feed and the video lists in HQ `Youtube/`; check that the video is still public.
- `image`: a file in `usr/share/kiro-news/images/` (webp, 960x540, about 80 KB, no host names; a JPG copy in HQ `Kirotux/images/news/`).
  Reuse one that fits; without the field the topic's default is used. The newest item is shown large (21:9), so give it a good one.
  Keep the package under 4 MB: when a new picture comes, drop one that no recent item uses.
- `video`: the YouTube link; gives the play button.
- `kofi` + `price` (since 2026-12-25): every item about a Ko-fi product has both; the page shows "Get it on Ko-fi, from €10". The amount is
  a string without the euro sign ("10", "1.99") and comes from HQ `Kirotux/PRICES.md`. An item about several editions links the shop.
  KiroTux systems don't see the button on KiroTux items.
- A video that shows something new gets its own item; `/kirotux-news-digest` starts with a search for videos without one.
- Two audiences, one item: `summary` is for everybody. A paragraph only for people without KiroTux (donation, "Get it on Ko-fi") gets
  `class="k"`; `extra` holds what only KiroTux systems read (Drive folder, `pacman -U`), also inside `i18n`; `kirotux_url` is their link.
- **Erik approves every item in the browser** (2026-12-31: "new rule - show in browser for approval"): first the English item with its picture, before it is translated. `~/.bin/kiro-news-preview.sh` makes the page from this
  repo's feed and opens it (`--no-open`: only the link). Run it after every change of the page too.

Translations (since 2026-10-31):
- **Every new Kiro feed item gets an `i18n` block** with all 13 languages (nl de es fr pt_BR ru hu it tr pl ja zh_CN
  ro): `"i18n": {"de": {"title": "…", "summary": "…"}, …}`. Copilot drafts or reviews it with `gpt-6-luna`
  (back since 2026-11-03, Erik: translations to Copilot, cheapest model); Claude checks and judges, keep every HTML tag and the product names, then check tags match before publishing. Items without `i18n`
  simply stay English. A release item's version text must match in every language too. Since 2026-11-01 every
  item in both feeds is translated, so new items without `i18n` are the only English ones left.
- **Button and page names in `<strong>` must be the app's own translation**, taken from its `.po` (premium apps:
  `~/KIROTUX/kirotux-*-premium/po`, KiroTux Drive: `~/KIRO/kiro-gdrive/po`), not a fresh translation. The apps
  differ from each other (e.g. ru "Status" is Статус in Ohmychadwm Tweak Tool but Состояние in the premium apps).
- The client picks the language in `news_languages()` + jq `tr()`; kiro-news' own texts go through `_t "…"`
  (gettext, domain `kiro-news`). After changing one: `po/make-mo.sh`. The menu entry is hand-translated (edit it
  directly, all 13 languages).
- Arch Linux news (RSS) is upstream and stays English.
- The news page (`kiro-news show`) carries every language at once and switches in the browser (globe menu,
  since 2026-11-01): page texts use `_tall "…"` (not `_t`), feed items come from `page/items.jq`. A new
  language = an entry in `NEWS_UI_LANGS` + `LANG_NAMES`, besides its `.po`.
