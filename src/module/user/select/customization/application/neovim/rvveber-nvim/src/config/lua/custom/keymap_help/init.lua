-- Shortcut help: one Telescope search over every shortcut, both Neovim's
-- built-in keys (listed in `custom.keymap_help.builtin`) and every mapping
-- defined at the moment of opening, global and buffer-local. Mappings added
-- later appear automatically through their `desc`.
--
-- Description convention, for `builtin.lua` and for the `desc` of every
-- mapping we define: a description explains why the keys are what they are.
--   * Bracketed letters spell the keys in typing order:
--     `ciw` = "[C]hange [I]nner [W]ord", `<leader>sf` = "[S]earch [F]iles".
--   * Keys without a letter mnemonic get the reason in parentheses:
--     `$` = "Line end ($ marks the end, as in regex)".
--
-- When a mapping and a built-in entry share mode and keys, the mapping wins
-- if it has a description or disables the keys (`<Nop>`), because it states
-- what the keys actually do. An undescribed mapping, typically a plugin
-- extending a built-in key, keeps the built-in description.
local M = {}

-- Modes searched for defined mappings: normal, visual, operator-pending,
-- insert, command-line and terminal.
local MAPPING_MODES = { 'n', 'x', 'o', 'i', 'c', 't' }

local function builtin_entries()
  local entries = {}

  for _, section in ipairs(require 'custom.keymap_help.builtin') do
    for _, key in ipairs(section) do
      table.insert(entries, {
        mode = key[1],
        keys = key[2],
        category = section.category,
        desc = key[3],
      })
    end
  end

  return entries
end

local function mapping_entry(mode, map)
  local entry = {
    mode = mode,
    keys = vim.fn.keytrans(map.lhsraw),
    category = map.buffer ~= 0 and 'Buffer' or 'Mapping',
    is_authoritative = true,
  }

  if map.desc then
    entry.desc = map.desc
  elseif map.rhs == '' then
    -- nvim_get_keymap reports a `<Nop>` mapping as an empty rhs.
    entry.desc = 'Disabled (mapped to <Nop>)'
  else
    entry.desc = 'Undescribed mapping: ' .. (map.rhs or 'Lua function')
    entry.is_authoritative = false
  end

  return entry
end

local function mapping_entries()
  local entries = {}

  for _, mode in ipairs(MAPPING_MODES) do
    local maps = vim.list_extend(vim.api.nvim_get_keymap(mode), vim.api.nvim_buf_get_keymap(0, mode))

    for _, map in ipairs(maps) do
      local is_plugin_internal = map.lhs:find('<Plug>', 1, true) ~= nil

      if not is_plugin_internal then
        table.insert(entries, mapping_entry(mode, map))
      end
    end
  end

  return entries
end

local function shortcut_id(entry)
  return entry.mode .. ' ' .. entry.keys
end

--- All shortcuts, each mode+keys pair once, mappings before built-ins.
function M.entries()
  local builtins = builtin_entries()
  local builtin_by_id = {}
  for _, builtin in ipairs(builtins) do
    builtin_by_id[shortcut_id(builtin)] = builtin
  end

  local entries = {}
  local seen = {}

  local function add(entry)
    local id = shortcut_id(entry)

    if not seen[id] then
      seen[id] = true
      table.insert(entries, entry)
    end
  end

  for _, mapping in ipairs(mapping_entries()) do
    local builtin = builtin_by_id[shortcut_id(mapping)]
    add((builtin and not mapping.is_authoritative) and builtin or mapping)
  end

  for _, builtin in ipairs(builtins) do
    add(builtin)
  end

  return entries
end

function M.open()
  local actions = require 'telescope.actions'
  local entry_display = require 'telescope.pickers.entry_display'
  local finders = require 'telescope.finders'
  local pickers = require 'telescope.pickers'
  local sorters = require('telescope.config').values

  local displayer = entry_display.create {
    separator = '  ',
    items = {
      { width = 1 },
      { width = 16 },
      { width = 8 },
      { remaining = true },
    },
  }

  pickers
    .new({}, {
      prompt_title = 'Shortcuts (search keys, category or description)',
      finder = finders.new_table {
        results = M.entries(),
        entry_maker = function(entry)
          return {
            value = entry,
            ordinal = table.concat({ entry.mode, entry.keys, entry.category, entry.desc }, ' '),
            display = function()
              return displayer { entry.mode, entry.keys, entry.category, entry.desc }
            end,
          }
        end,
      },
      sorter = sorters.generic_sorter {},
      previewer = false,
      -- The help is for looking keys up; selecting an entry only closes it.
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          actions.close(prompt_bufnr)
        end)
        return true
      end,
    })
    :find()
end

return M
