# The news page's cards. Input: one array of {src, topic, name, items} per JSON feed. Output: HTML.
# Arguments: $pick = starting language, $kt = this is a KiroTux system, $images = folder with the pictures,
# $read, $less, $watch, $web, $kofi = button texts in every language (HTML from kiro-news' _tall).
# Title and summary carry every language as data-l children of a .tr group; the page's script switches them.
# The feeds ship in packages, so a summary is trusted HTML and not escaped.

def val($it; $l; $f): if $l == "en" then ($it[$f] // "") else ($it.i18n[$l][$f]? // "") end;
def langs($it; $f): ["en"] + (($it.i18n // {}) | keys | map(select(. != "en")))
    | map(. as $l | select(val($it; $l; $f) != ""));
def shown($it; $f): if (langs($it; $f) | index($pick)) then $pick else "en" end;
def hid($l; $s): if $l == $s then "" else " hidden" end;

# class="k" marks a paragraph that is not for KiroTux systems; "extra" is the text only they get, and it goes
# before the closing line of links.
def text($it; $l):
    val($it; $l; "summary") as $s | val($it; $l; "extra") as $e
    | if $kt | not then $s
      else (if $s | contains("class=\"k\"")
            then $s | gsub("<(?<t>p|ul|ol|pre) class=\"k\">[\\s\\S]*?</\\k<t>>"; "") else $s end) as $t
        | ($t | split("<p>")) as $parts
        | if $e == "" then $t
          elif ($parts | length) > 1 and ($parts[:-1] | join("<p>")) != ""
               and ($parts[-1] | test("^\\s*<a ")) and ($parts[-1] | endswith("</p>"))
          then ($parts[:-1] | join("<p>")) + $e + "<p>" + $parts[-1]
          else $t + $e end
      end;

# The Ko-fi button is translated once, with 10 as the amount; another price takes its place ("1,99" outside en, ja, zh).
def kofi($price): if $price == "10" then $kofi
    else $kofi | gsub("data-l=\"(?<l>[^\"]+)\"(?<h>[^>]*)>(?<a>[^<]*?)10"; "data-l=\"\(.l)\"\(.h)>\(.a)"
        + (if .l | IN("en", "ja", "zh_CN") then $price else $price | sub("\\."; ",") end)) end;

def image($it): $it.image // ({"kirotux": "looks", "kiro-nixos": "kiro-nixos", "gaming": "gaming",
    "atelier": "kiro-atelier", "gdrive": "kirotux-drive"}[$it.topic] // "kiro") + ".webp";

[.[] | . as $f | .items[]? | select((.title // "") != "")
    | .src = $f.src | .name = $f.name | .topic = (.topic // $f.topic)
    | .url = ((if $kt then .kirotux_url else null end) // .url // "") ]
| sort_by(.date // "") | reverse
# sort_by + reverse would turn round the items of one day; the feed's own order counts there
| group_by(.date // "") | reverse | map(reverse) | add // []
| (reduce .[] as $i ({n: {}, out: []};
    (.n[$i.topic] // 0) as $c
    | if (.out | length) < 48 or $c < 6 then .out += [$i] else . end
    | .n[$i.topic] = $c + 1)).out[]
| . as $it
| shown($it; "title") as $st | shown($it; "summary") as $ss
# without the pictures (a sandboxed browser may not read them) the card is text only
| "<img src=\"\($images)/\(image($it) | @html)\" alt=\"\" loading=\"lazy\" width=\"960\" height=\"540\" onerror=\"this.parentNode.hidden=true\">" as $img
| "<article class=\"card\" data-topic=\"\(if .topic == "gdrive" then "kirotux" else .topic end | @html)\"\(if (.id // "") != ""
      then " id=\"n-\(.src)-\(.id | gsub("[^A-Za-z0-9_-]"; "-"))\"" else "" end)>"
  + (if .video then "<a class=\"pic\" href=\"\(.video | @html)\" tabindex=\"-1\" aria-hidden=\"true\">" + $img + "<span class=\"play\"></span></a>"
      else "<div class=\"pic\">" + $img + "</div>" end)
  + "<div class=\"body\"><p class=\"meta\"><b>\({"kiro": "Kiro", "kirotux": "KiroTux", "kiro-nixos": "Kiro-NixOS",
      "gaming": "Gaming Tweak Tool", "atelier": "Kiro Atelier", "gdrive": "KiroTux Drive"}[.topic] // .name | @html)</b>"
  + " <time datetime=\"\((.date // "") | @html)\">\((.date // "") | @html)</time></p>"
  + "<h2 class=\"tr\">" + (langs($it; "title") | map(. as $l
      | "<span data-l=\"\($l)\"\(hid($l; $st))>\(val($it; $l; "title") | @html)</span>") | join("")) + "</h2>"
  + "<div class=\"text\"><div class=\"tr\">" + (langs($it; "summary") | map(. as $l
      | "<div class=\"summary\" data-l=\"\($l)\"\(hid($l; $ss))>\(text($it; $l))</div>") | join("")) + "</div>"
  + (if .url != "" and .url != .video and (text($it; "en") | contains($it.url) | not)
      then "<p class=\"web\"><a class=\"tr\" href=\"\(.url | @html)\">\($web)</a></p>" else "" end)
  + "</div><p class=\"buttons\">"
  + (if .video then "<a class=\"btn main tr\" href=\"\(.video | @html)\">\($watch)</a>" else "" end)
  # someone who has KiroTux gets its new versions already
  + (if .kofi and (($kt and .topic == "kirotux") | not)
      then "<a class=\"btn kofi tr\" href=\"\(.kofi | @html)\">\(kofi(.price))</a>" else "" end)
  + "<button type=\"button\" class=\"btn more\" aria-expanded=\"false\"><span class=\"tr on\">\($read)</span><span class=\"tr off\">\($less)</span></button>"
  + "</p></div></article>"
