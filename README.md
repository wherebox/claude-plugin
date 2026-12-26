# Wherebox plugin for Claude Code

Ask for a map in plain words and get a map image back. No account, no key and no setup.

> Show me where Zlín is in Czechia.
>
> A map of Catalonia with Barcelona and Girona marked, for a slide.
>
> The flight from Prague to Lisbon, with the countries labelled.

Claude makes the map with the [Wherebox](https://wherebox.dev) API, looks at it to check it shows the right place, and gives you the PNG file and a link. It then suggests a few optional changes (labels for neighbouring countries, a title, a dark style, a size for slides…), so you can refine it or just use it as it is. When a name is ambiguous ("Nová Ves" is dozens of villages), it shows you the candidates instead of guessing.

## Install

```bash
claude plugin marketplace add wherebox/claude-plugin
claude plugin install wherebox@wherebox
```

Or, inside a Claude Code session: `/plugin marketplace add wherebox/claude-plugin`, then `/plugin install wherebox@wherebox`.

### Codex and other agents

The skills are plain [Agent Skills](https://agentskills.io) folders, so any agent that reads that format can use them. Copy `skills/locator-map` (and, for developers, `skills/wherebox`) into the agent's skills folder: `.agents/skills/` in a project or `~/.agents/skills/` for every project, which Codex reads, or the agent's own skills directory. The skills need `curl` and network access to `api.wherebox.dev`.

## What's inside

| Skill | For | What it does |
|---|---|---|
| `locator-map` | anyone | Turns a place described in words into a PNG map: an area highlighted with its surroundings faded, pins and labels, a flight or trip line, neighbouring-country labels, a title, a globe. |
| `wherebox` | developers | Teaches Claude Code to add Wherebox map images to an app's code: `<img>` URLs or POST specs, signed URLs with publishable keys, the TypeScript and Python SDKs, and error handling. |

## Limits and optional setup

Without a key, each network gets a small daily allowance of new maps (repeating the same map is free, from cache), images up to one megapixel, and straight or great-circle lines (no road routing). That is enough for occasional maps. For more:

- **A key.** Create a free account at [api.wherebox.dev/account](https://api.wherebox.dev/account), make a secret key (`sk_…`) and set it in your shell: `export WHEREBOX_API_KEY=sk_…`. The skill sends it in a header, never in a URL.
- **The MCP server**, if you want Claude to use Wherebox as tools in Claude on the web or desktop too: `claude mcp add --transport http wherebox https://api.wherebox.dev/mcp` (you sign in once in the browser). See the [MCP guide](https://wherebox.dev/docs/guides/mcp/).

## Layout

```text
.claude-plugin/plugin.json        plugin manifest
.claude-plugin/marketplace.json   this folder is also a one-plugin marketplace (source "./")
skills/locator-map/               map pictures on request (no setup)
skills/wherebox/                  the developer skill: SKILL.md plus reference/*.md, loaded on demand
evals/                            trigger and behavior evals (`claude plugin eval`)
LICENSE                           MIT
```

## Maintainers: do not edit `skills/` here

The Wherebox source repository is private, so marketplace installs need a public mirror of this folder.

`skills/*` are generated copies of the canonical `skills/` folders at the root of the Wherebox repository. There, `pnpm docs:gen` regenerates the developer skill's parameter, error and header tables from the code registries and writes the copies, and `pnpm docs:check` fails CI if a copy is stale.

To publish, run `pnpm plugin:publish` in the source repository. It checks that the generated copies are current, then pushes a snapshot of this folder (without eval results) to [wherebox/claude-plugin](https://github.com/wherebox/claude-plugin). Edit only `README.md`, `.claude-plugin/*` and `evals/` here; changes made directly in the public repository are overwritten by the next publish.

## License

MIT, like the Wherebox SDKs. See [LICENSE](LICENSE).
