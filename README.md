# IntelFetch Rewrite

PowerShell OSINT toolkit — a local, open-source rewrite inspired by recon workflows (DNS, certificates, IP context, email hints, HTTP metadata, archives, and username probes). Runs entirely in PowerShell on Windows.

**Not affiliated with [IntelFetch](https://intelfetch.net/)** (the commercial breach/OSINT platform). This project uses free public sources and your machine's resolver; it does not access paid breach or stealer-log databases.

## Requirements

- Windows PowerShell 5.1+ or PowerShell 7+
- Outbound HTTPS (crt.sh, ip-api.com, archive.org, target sites for username checks)

## Quick start

```powershell
git clone https://github.com/testskidoodle-tc/intelfetch-rewrite.git
cd intelfetch-rewrite
.\IntelFetch.ps1
```

Or import as a module:

```powershell
Import-Module .\IntelFetch.psd1
Invoke-IntelFetch
```

### One-shot CLI

```powershell
.\IntelFetch.ps1 -Domain example.com
.\IntelFetch.ps1 -Ip 8.8.8.8
.\IntelFetch.ps1 -Email user@example.com
```

## Commands

| Command | Description |
|---------|-------------|
| `Invoke-IntelFetch` | Interactive menu |
| `Search-Dns` | Local DNS (A, AAAA, MX, NS, TXT, CNAME, …) |
| `Search-Ip` | IP geolocation via ip-api.com |
| `Search-CrtSh` | Subdomains from certificate transparency |
| `Search-Email` | Format check, MX, disposable-domain heuristic |
| `Search-Http` | Response headers and security header snapshot |
| `Search-Wayback` | Internet Archive availability |
| `Search-Username` | HTTP probe of common profile URLs |

Examples:

```powershell
Search-Dns -Domain example.com
Search-Ip -Address 1.1.1.1
Search-CrtSh -Domain example.com | Select-Object -First 20
Search-Email -Email user@example.com
Search-Http -Target https://example.com
Search-Wayback -Url https://example.com
Search-Username -Username johndoe -Sites GitHub, Reddit
```

## Configuration

Copy `config.example.json` to `config.json` to set timeouts, user-agent, and optional API key placeholders (VirusTotal, Shodan, HIBP) for future modules.

## Legal and ethics

Use only on systems and identities you own or are **explicitly authorized** to investigate. Respect site terms of service and rate limits. The authors provide this tool for defensive security and research; misuse is your responsibility.

## License

MIT — see [LICENSE](LICENSE).
