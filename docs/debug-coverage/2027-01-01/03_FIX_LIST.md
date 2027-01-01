# Ka0s Drop Watcher: debug coverage, fix list (2027-01-01)

Nothing to fix. The rows of the earlier bundles are all built, and the code changed since the last one removes unused names only.
The newest audit, `docs/audits/2026-12-31-2/`, lists no debug-logging row.

## For LibKa0s

No new finding. `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` still reaches this addon (hit in the measuring run with
logging off). It is already asked about by other addons' bundles, so it is not asked again.

## Side findings

None. The size ceilings named in the last bundle (DRW-31) have been raised.
