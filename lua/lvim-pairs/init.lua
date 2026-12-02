-- lvim-pairs: everything "paired delimiters" in one plugin sharing ONE pair-definition table —
-- insert-mode auto-pairing (module `auto`/`cr`), normal/visual surround operators (module
-- `surround`), and treesitter-driven HTML/JSX tag auto-close + auto-rename (module `tags`). This is
-- the public entry point: setup() merges user opts into the live config, rebuilds the shared `defs`
-- (so config.pairs reach all three engines), self-themes the flash + fastwrap-hint from the
-- lvim-utils palette, and starts each ENABLED module. `M.cr` is re-exported so the lvim-cmp <CR>
-- mapping can call it as its fallback (the documented handshake — see the README).
--
---@module "lvim-pairs"

local config = require("lvim-pairs.config")
local defs = require("lvim-pairs.defs")

-- shared merge (clean array REPLACE): a user pair list always replaces the default wholesale.
local uu = require("lvim-utils.utils")

local M = {}

---@type boolean  one-time registration (module maps, highlight bind) done
local registered = false

--- Self-theme LvimPairsFlash + LvimPairsHint from the lvim-utils palette (re-derived on ColorScheme
--- / palette sync).
---@return nil
local function set_highlights()
    require("lvim-utils.highlight").bind(require("lvim-pairs.highlights").build)
end

--- The <CR>-between-a-pair expr helper, re-exported for the lvim-cmp <CR> fallback handshake.
---@return string
function M.cr()
    return require("lvim-pairs.cr").cr()
end

--- Configure and start. Idempotent: a second call re-merges config and rebuilds `defs`, but the
--- module maps and highlight bind are installed once (matching the lvim-tech registered-once pattern).
---@param opts? LvimPairsConfig
---@return nil
function M.setup(opts)
    opts = opts or {}
    uu.merge(config, opts)
    defs.rebuild() -- fold config.pairs into the shared definition table BEFORE the engines read it
    if registered then
        return
    end
    registered = true
    set_highlights()
    require("lvim-pairs.auto").setup()
    require("lvim-pairs.cr").setup()
    require("lvim-pairs.surround").setup()
    require("lvim-pairs.tags").setup()
end

return M
