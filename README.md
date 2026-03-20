# brave-debloat
Removes unnecessary bloat from Brave Browser.

-------

# What is disabled?

The following items are disabled by applying brave debloat:

* Brave Rewards & Wallet
* Brave VPN
* Brave AI/Leo
* Brave's Tor integration (insecure)
* Password manager (we recommend a third party manager such as [Bitwarden](https://bitwarden.com) or [Proton Pass](https://proton.me/pass) that isn't tied to one browser)
* Telemetry, metrics reporting, and feedback surveys
* AI features (Gemini, GenAI, HelpMeWrite, Lens)
* Privacy Sandbox / ad tracking features
* Autofill for addresses and credit cards
* Search suggestions, spell check service, and more

See [policies.json](policies.json) for the full list.

## Customizing Policies
**`policies.json` is the single source of truth.** Edit this one file and re-run the install script for your platform — all platforms read from it.

* `brave://policy/` — shows real-time policy status in the browser
* https://chromeenterprise.google/policies/ — Google's policy documentation
* https://instinctive.app/chromesettings/ — detailed explanation of each policy

-------

# How does it work?

Brave debloat uses [group policies](https://support.brave.com/hc/en-us/articles/360039248271-Group-Policy) typically used to manage organisation browsers to force disable features. Group policies are the only way to completely hide these features from settings and context menus.

Each install script reads `policies.json` and converts it to the platform's native policy format:
* **Linux** — copies JSON to `/etc/brave/policies/managed/`
* **macOS** — converts JSON to plist in `/Library/Managed Preferences/` (or `~/Library/Preferences/` for user mode)
* **Windows** — writes registry keys under `HKLM:\Software\Policies\BraveSoftware\Brave` (or `HKCU:` for user mode)

-------

# Installation

Each script supports two modes:

| Mode | Flag | Admin required? | Effect |
|------|------|-----------------|--------|
| **System** (default) | *(none)* | Yes | Policies are **mandatory** — the browser enforces them fully, users cannot override them |
| **User** | `--user` (macOS) / `-User` (Windows) | No | Policies apply to current user. On Windows they remain mandatory; on macOS they are "recommended" (may not be fully enforced for Brave-specific policies) |

> **Important:** Brave-specific policies (Rewards, Wallet, Leo, Tor, VPN) may not fully work when set as user-level/recommended policies. For reliable enforcement, use system-level (admin) mode.

> **Linux note:** Linux does not support user-level policies. Both mandatory and recommended modes require root. Use `--recommended` to install as recommended (user-overridable) policies.

## Windows
```powershell
# System-wide (Run PowerShell as Administrator):
.\brave-debloat-windows-install.ps1

# Current user only (no admin needed):
.\brave-debloat-windows-install.ps1 -User
```
Restart Brave and visit `brave://policy` to verify.

## Linux
```bash
# Mandatory (locked):
sudo ./brave-debloat-linux-install.sh

# Recommended (user can override):
sudo ./brave-debloat-linux-install.sh --recommended
```
Restart Brave and visit `brave://policy` to verify.

## macOS
```bash
# System-wide mandatory (locked):
sudo ./brave-debloat-macos-install.sh

# Current user only (recommended level, no admin needed):
./brave-debloat-macos-install.sh --user
```

**Note:** Brave-specific policies (Rewards, Wallet, Leo, Tor) require **system-level** (mandatory) policies to work reliably. User-level mode may not enforce these policies. Use `sudo` mode for full effect.

**Quit Brave completely** (Cmd+Q) before restarting. Visit `brave://policy` to verify.

-------

# Additional Resources
If you are running a network DNS server, AdGuard, or PiHole, here is a handy list of domains to blacklist:

* p3a.brave.com  
* rewards.brave.com  
* api.rewards.brave.com  
* grant.rewards.brave.com  
* variations.brave.com  
* laptop-updates.brave.com  
* static1.brave.com  
* crlsets.brave.com  
* static.brave.com  
* ads.brave.com  
* ads-admin.brave.com  
* ads-help.brave.com  
* referrals.brave.com  
* analytics.brave.com  
* search.anonymous.ads.brave.com  
* p3a.brave.com  
* variations.brave.com  
* star-randsrv.bsg.brave.com  
* usage-ping.brave.com

# Brave Debloaters

* https://github.com/MulesGaming/brave-debullshitinator  
* https://github.com/nomadxxxx/fast-brave-debloater
* https://github.com/libalpm64/Better-Brave-Browser
* https://gist.github.com/yashgorana/869542b66d7188729716379abe7464e0
* https://github.com/ltx0101/SlimBrave
