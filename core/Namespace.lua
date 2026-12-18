local addonName, NS = ...
-- core/Namespace.lua — the identity every later file reads at load: name, brand, chat tag, slash.

NS.name = addonName

-- The in-code version, the fallback NS.Version() (core/EnvSetup.lua) answers when the TOC cannot be
-- read. Bumped with the TOC by /dev-copilot:bump-version.
NS.version = "2.1.0"

-- THE BRAND NAME, in plain text. One string, read by the LDB label (launcher-§1), the Slash
-- descriptor's brandName (slash-commands-§7), the key-binding header, the settings category and
-- the diagnostics markers (debug-logging-§14). Never the TOC `## Title`, and never carrying a
-- color escape.
NS.BRAND = "Ka0s Drop Watcher"

-- THE PLAIN NAME: what every window title bar reads, the brand word left off (WT-DW, the owner's
-- ruling of 2026-12-18): the main window (full and compact), the sim panel, the debug console and
-- the perf panel. The library windows append their own suffix.
NS.BRAND_SHORT = "Drop Watcher"

-- The mandatory cyan chat tag (slash-commands-§4). The cyan 00ffff is the house color.
NS.PREFIX = "|cff00ffff[DW]|r"

-- The primary chat command, with its slash, and the full-name alias (slash-commands-§3).
NS.SLASH       = "/dw"
NS.SLASH_ALIAS = "/dropwatcher"
