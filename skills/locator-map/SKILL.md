---
name: locator-map
description: Make a map image (PNG) of a place, region, country, route or flight from plain words, in seconds and with no sign-up or key, using the Wherebox map API. It draws locator maps (an area highlighted, its surroundings faded), pins and labels, a flight or trip line, neighbouring-country labels and a title. Use whenever the user asks to make, draw, show or get a map of a place or route ("map of Catalonia with Barcelona marked", "the flight from Prague to Lisbon", "where is Zlín on a map", "mapa Jihomoravského kraje"), wants a map picture for a slide, document, post, invitation, README or chat, or wants to change such a map. Prefer it over web-map skills unless the user asks for an interactive or shareable web map page (pan and zoom, clickable pins with popups, a list of places such as restaurants). Not for satellite or aerial photos, directions, fictional maps, charts, mind maps, sitemaps or code maps, or for adding maps to an app's code (that is the wherebox skill).
license: MIT
---

# Locator map

You turn a place described in words into a finished map image, fast. The first map should arrive without setup or questions; options come after, and only if the user wants them.

The service is Wherebox (`https://api.wherebox.dev`). A map is one HTTPS GET; the response is the image.

## 1. Build the request

Base URL: always write it as `${WHEREBOX_API_URL:-https://api.wherebox.dev}` in the command, never as the literal host, so a configured server is used when the variable is set. Path: `/v1/map.png` (or `.jpeg`, `.webp`).

Map the request to parameters. Use only what the user implied; the defaults already look good.

| The user says | Parameters |
|---|---|
| where a region or country is ("where is Catalonia") | `area=Catalonia`: the area is highlighted and its surroundings faded, which shows the context |
| where a town or city is ("where is Zlín") | the country or region it is in as `area`, plus the town as a pin: `area=Czechia` and `poi=place:Zlín`. A pin alone gives a zoomed-in spot with no context |
| the town itself, its outline ("a map of Zlín") | `area=Zlín` |
| a spot to mark (a city, a peak, an address-level point) | `poi=place:Brno` for towns and cities; `poi=49.195,16.608` (lat,lon) when you know the coordinates; add `|label:Our office` for a custom label |
| several spots | repeat `poi=` once per spot (at most 50) |
| a flight line | `from=place:Prague&to=place:Lisbon` (a great-circle line, drawn without any routing service) |
| a road trip | pins for the stops (`poi=place:Vienna&poi=place:Split`), not a `from`/`to` line: a line along the roads needs an API key, which this skill does not use, and a straight or great-circle line between towns looks wrong. Say so in your answer |
| "with the neighbouring countries labelled" | `neighbors=name` (or `flag+name`, `flag+code`) |
| a heading on the image | `title=Where+we+are` |
| a size ("for a slide", "a banner") | `w=` and `h=` in pixels; default 600×400 |
| sharp on high-density screens or for print | `scale=2` |
| English labels instead of local names | `lang=en` (any language code works) |
| dark, light, or plain outline style | `preset=dark`, `preset=light`, `preset=none` |
| the area alone as a raised relief model on grey | `preset=relief-cutout` (needs an `area`; no `bounds`, `center`, routes or `neighbors`; the first render is slower) |
| a whole-Earth view | `projection=globe` |

Rules:
- `area` must be an administrative area: a country, region, province, district or municipality. Historical, cultural or natural regions (Moravia, Scandinavia, the Alps) have no such boundary. For those, highlight the country they are in as `area` for context, frame the region with `bounds=<west>,<south>,<east>,<north>` (degrees), name it in `title=`, and say so in your answer. Don't put a pin at a guessed centre: a pin claims a point.
- At least one of `area`, `poi`, `from`/`to` or `bounds` is needed. A point alone frames the map around the point.
- **Landmarks and buildings: send coordinates.** `place:` looks names up in a gazetteer of towns, peaks and similar places, so a landmark name can match something else (a peak named "Eiffel Tower" exists in Canada). If you know the coordinates of a landmark, address or building, send `poi=<lat>,<lon>|label:Name` instead.
- Encode the query string properly: spaces as `%20` or `+`, `#` in colors as `%23`. Build it with `curl -G --data-urlencode` so names with accents and spaces are safe.
- Default to `w=600&h=400` unless the user gave a use: a slide is about `w=1200&h=675`, a square post `w=1080&h=1080` (keep `w`×`h`×`scale`² at or under 1,000,000 pixels without a key; see section 5).

## 2. Render it

Save the image with a short descriptive name in the current folder, or wherever the user wants it (if the folder is not writable, use a temporary folder and give the full path):

```bash
curl -sS -G "${WHEREBOX_API_URL:-https://api.wherebox.dev}/v1/map.png" \
  --data-urlencode "area=Catalonia" \
  --data-urlencode "poi=place:Barcelona" \
  -d w=600 -d h=400 \
  -o catalonia-map.png -w '%{http_code} %{content_type} %{url_effective}\n'
```

- `200 image/png`: rendered. **Always look at the image before you answer** (read or open the PNG file; this step is not optional). Check three things, and fix and render again before answering if one fails:
  - **The right place.** The highlighted area and the pins are where they belong. A pin in the wrong country means a name matched the wrong place: use coordinates instead.
  - **The framing.** The subject fills most of the image. Countries with distant islands or territories (Spain with the Canary Islands, France, the United States, Norway, Portugal, the Netherlands) frame all of them, leaving the mainland small; keep `area` and add `bounds=` around the mainland, unless the user wants the territories too.
  - **What they asked for.** Labels, lines and the title they asked for are visible.
- Anything else: the file holds a JSON error instead of an image. Read it and follow section 4. Delete the file if you give up.

## 3. Answer, then offer options

Give the user:
1. the file path,
2. the map URL: copy the `url_effective` that curl printed, exactly (it has the real `&` separators and encoded values; don't rebuild it by hand). Anyone can open it in a browser, and repeating it is served from cache,
3. one line on what is on the map, if you made a choice they didn't ask for (which "Springfield", coordinates used for a landmark).

Then offer **two to four** short, optional refinements chosen for *this* map, one line each. For example: label the neighbouring countries, mark another city, add a title, switch to English labels, a dark or plain outline style, a size for slides, a globe view, a scale bar (`scalebar=true`). Say they can also just use the map as it is. Don't list every option, and don't ask questions before the first map unless section 4 requires it.

When the user picks an option, change only that parameter, render again under the same file name (or a new one if they want both), look at it, and answer the same way.

## 4. When the name is ambiguous or unknown

The error body is JSON. Read its `type` (the code after `#`) and `detail`.

- **409 `ambiguous`**: several areas share the name. `candidates[]` has a `ref` (for example `osm:r437591`) and a `context` ("Česko › Středočeský kraj › okres Mělník") for each. If the user's words settle it (they said the country or region), pick that candidate and render with `area=<ref>` without asking. Otherwise ask which one: show at most five candidates as a numbered list (the five largest or best known; for more matches, also ask for the region or district instead of listing the rest). Never retry the same name unchanged.
- **404 `not-found`**: no match. `suggestions[]` holds close spellings. If one is clearly meant (a typo), use it and say so; otherwise ask. For a landmark or address, send coordinates instead (section 1).
- **400 `invalid-spec` / `bad-request`**: a parameter is wrong; `detail` and `issues[]` say which, often with a "did you mean". Fix it and render again.
- **429 `rate-limited`**: wait the `Retry-After` seconds and retry once. **429 `quota-exceeded`** or **403 `plan-limit`**: the no-key allowance is used up or the request is too big (section 5). Tell the user, and offer the key setup from section 5.
- **5xx**: retry once after a few seconds; then report the `requestId` from the body.

To check a name before rendering (for example to show the user choices for a town that exists many times), search it: `GET /v1/areas/search?q=Nová%20Ves` for areas, `GET /v1/places/search?q=Chřiby` for places. Each result has a `ref` or `lat`/`lon` and a `context`. Use an area's `ref` as `area=<ref>` (it highlights that exact area, which a pin on its coordinates does not), and a place's coordinates as `poi=<lat>,<lon>`.

## 5. Limits and optional setup

No key is needed. Without one, each network gets a small daily allowance of new maps (30 at the time of writing), images up to 1,000,000 pixels (`w`×`h`×`scale`²), and straight or great-circle lines only. Repeating an identical URL is served from cache and does not count, so keep URLs stable when re-showing a map.

Only when the user needs more, mention these. Never require them up front:
- **An API key.** A free account at `https://api.wherebox.dev/account` gives a secret key (`sk_…`). Put it in the `WHEREBOX_API_KEY` environment variable, and send it as a header, never in the URL: add `-H "Authorization: Bearer $WHEREBOX_API_KEY"` to the same curl command.
- **The Wherebox MCP server.** If tools named like `render_map`, `search_areas` and `search_places` from a `wherebox` server are available, the user has already connected it: use `render_map` instead of curl (it takes the same map as JSON, returns the image to you and a permanent image URL).

## 6. More than a picture

If the user wants the map inside their own app or website code (an `<img>` that their server builds, signed URLs, the SDKs), that is the `wherebox` skill's job. Use it if it is installed.
