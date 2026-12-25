# kiro-news

In-system news notifier for Kiro. Polls one or more sources and shows a
desktop notification when a source has a new headline — DE-agnostic (XFCE,
every TWM), runs on a per-user systemd timer, no server.

Sources are defined in `/etc/kiro-news/sources.conf` (`id|type|url|name|verify`):

| source | type | location | use |
|--------|------|----------|-----|
| Arch Linux News | `rss` | HTTPS (`archlinux.org`) | upstream news we consume but don't own |
| Kiro News | `json` | **local file in this package** (`/usr/share/kiro-news/feed.json`) | Kiro's own announcements |

**Kiro's own feed ships *inside this package*** — it is not fetched from any
website. The package is the trust boundary: `feed.json` is exactly as trusted as
`/usr/bin/kiro-news` itself (and is covered automatically if/when nemesis_repo
packages get signed). No network, no separate feed-signing key. One unreachable
or malformed source never aborts the others.

## Publishing a Kiro message

1. Edit `usr/share/kiro-news/feed.json` — add an item to the top of `items`
   (`id`, `title`, `url`, `date`, `topic`, `summary`, and when there is one `image` and `video`).
2. Rebuild + publish the package (`build.sh` bumps pkgrel → nemesis_repo).
3. Users receive it on their next `pacman -Syu`; a pacman hook toasts the new item as soon as
   pacman is done (the hourly timer is the fallback).

## Commands

- `kiro-news` (or `kiro-news poll`) — the timer entry point: poll each source,
  toast the newest unseen item.
- `kiro-news show` — open the news page in the browser: recent items as cards with pictures, with filters per topic
  and a language menu. Toasts are ephemeral; this is the re-read view. Exposed in the
  XFCE menu under **Kiro** (next to the Kiro links) via the shipped `.desktop`.

## Sound

A news notification plays the "new message" sound of your sound theme, when event sounds are on in your desktop's
settings. To get news without a sound:

```
mkdir -p ~/.config/kiro-news
echo "sound=no" >> ~/.config/kiro-news/config
```

## Files

- `/usr/bin/kiro-news` — the client (`poll` + `show`)
- `/usr/share/applications/kiro-news.desktop` — menu launcher (`Categories=X-Kiro`)
- `/etc/kiro-news/sources.conf` — source definitions
- `/usr/share/kiro-news/feed.json` — Kiro's own news feed (edit + republish to update)
- `/usr/lib/systemd/user/kiro-news.{service,timer}` + auto-enable symlink
- `/usr/share/libalpm/hooks/kiro-news.hook` + `/usr/share/libalpm/scripts/kiro-news-hook` — after a feed is
  installed or upgraded, start kiro-news at once for every user logged in on a desktop

<!-- KIRO-FUNDING-FOOTER:START — managed by Kiro-HQ/cascade-readme-footer.sh -->
## Help fund Kiro

Everything I build here stays free and open — always. If Kiro or any of these
tools have ever saved you time or taught you something, a small monthly
contribution helps keep the work going. Donations target break-even, nothing
more — the core always stays free for everyone.

- GitHub Sponsors: https://github.com/sponsors/erikdubois
- Patreon: https://www.patreon.com/c/kiroproject
- YouTube memberships: https://www.youtube.com/@ErikDubois/join
- Ko-fi: https://ko-fi.com/erikdubois
- PayPal: https://www.paypal.me/erikdubois
<!-- KIRO-FUNDING-FOOTER:END -->

## Languages

Kiro's own news items and kiro-news' texts follow your system language (Dutch, German, Spanish, French, Portuguese
(Brazil), Russian, Hungarian, Italian, Turkish, Polish, Japanese, Chinese (simplified), Romanian), English otherwise.
Arch Linux news stays in English, as archlinux.org publishes it.
