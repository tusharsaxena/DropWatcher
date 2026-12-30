# Ka0s Drop Watcher: debug coverage, plan (2026-12-30)

Status: awaiting rulings

Sixteen rows wait for the owner. They are saved for the pre-release check in `docs/pre-release-checklist/attempt.json`, under
the same ids. Nothing in the addon's code has changed.

## The ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/LootFeed.lua:add` | | | | |
| DC-2 | `DEBUG:missing:modules/Window.lua:UpdateVisibility` | | | | |
| DC-3 | `DEBUG:missing:modules/Window.lua:maybeAutoOpen` | | | | |
| DC-4 | `DEBUG:missing:modules/Pending.lua:linger` | | | | |
| DC-5 | `DEBUG:missing:modules/History.lua:Clear` | | | | |
| DC-6 | `DEBUG:missing:core/DropWatcher.lua:OnInitialize` | | | | |
| DC-7 | `DEBUG:missing:diagnostics:pending` | | | | |
| DC-8 | `DEBUG:missing:core/DropWatcher.lua:PressAsk` | | | | |
| DC-9 | `DEBUG:missing:modules/Pending.lua:OnStartRoll` | | | | |
| DC-10 | `DEBUG:missing:modules/AutoAsk.lua:Consider` | | | | |
| DC-11 | `DEBUG:missing:modules/TradeTimer.lua:sweep` | | | | |
| DC-12 | `DEBUG:missing:modules/LootFeed.lua:add:trim` | | | | |
| DC-13 | `DEBUG:missing:modules/HistoryRetention.lua:LoginPrune` | | | | |
| DC-14 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | | | | |
| DC-15 | `DEBUG:noise:modules/Pending.lua:update` | | | | |
| DC-16 | `DEBUG:noise:core/DropWatcher.lua:OnSharedFeatureEvent` | | | | |
