# IntelFetch Rewrite

Menu-driven **legal OSINT** toolkit for **PowerShell**. Clean terminal UI with nested menus — email, username, gaming IDs, Discord snowflakes, and name search.

## Run

```powershell
cd C:\Users\ethan\Projects\intelfetch-rewrite
.\IntelFetch.ps1
```

Requires **PowerShell 5.1+** (Windows PowerShell or PowerShell 7).

## Menus

| Key | Module | Data sources |
|-----|--------|----------------|
| 1 | Email | Gravatar, EmailRep, DNS MX, HIBP (optional key) |
| 2 | Username | GitHub API, Reddit API, public profile URL checks |
| 3 | Full name | DuckDuckGo search link (no gray-market brokers) |
| 4 | Gaming | Steam API, Mojang, Roblox |
| 5 | Discord | Snowflake → account creation time (no profile API) |
| 6 | Settings | `config.json` API keys |

## Optional API keys

Copy `config.example.json` to `config.json`:

- **steamApiKey** — [Steam Web API](https://steamcommunity.com/dev/apikey) (free)
- **hibpApiKey** — [Have I Been Pwned](https://haveibeenpwned.com/API/Key) (free tier)
- **emailRepKey** — [EmailRep](https://emailrep.io/) if you hit unauthenticated limits

GitHub, Reddit, Mojang, Roblox, Gravatar, and profile probes work **without keys**.

## Legal use

Use only on targets you are **authorized** to investigate, for **lawful** purposes. This project queries **public** endpoints only — no credential stuffing, no bypassing access controls, no harassment.

Discord has **no** public username lookup API; module 5 only decodes **snowflake IDs** you already possess.

## License

MIT
