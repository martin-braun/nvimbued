local wnd = require("utils.wnd")
local maps = require("maps.firenvim_maps")

local M = { "glacambre/firenvim" }
M.main = "firenvim"
M.cond = true -- can't wnd.is_browser(), because it can't install in the browser

M.build = function()
    vim.fn["firenvim#install"](0)

    -- additional Zen Browser support:
    local linux = vim.fn.has("linux") == 1
    local mac = vim.fn.has("mac") == 1
    if not linux and not mac then
        return
    end
    local home = vim.env.HOME
    local data = vim.env.XDG_DATA_HOME
    if not data or data == "" then
        data = vim.fs.dirname(vim.fn.stdpath("data"))
    end
    local launcher = data .. "/firenvim/firenvim"
    local manifest = {
        name = "firenvim",
        description = "Turn your browser into a Neovim GUI.",
        path = launcher,
        type = "stdio",
        allowed_extensions = { "firenvim@lacamb.re" },
    }

    local zen = mac and home .. "/Library/Application Support/zen"
        or home .. "/.zen"
    local mozilla = mac and home .. "/Library/Application Support/Mozilla/NativeMessagingHosts"
        or home .. "/.mozilla/native-messaging-hosts"

    -- native Zen Browser
    if vim.fn.isdirectory(zen) == 1 then
        vim.fn.mkdir(mozilla, "p")
        vim.fn.writefile({ vim.json.encode(manifest) }, mozilla .. "/firenvim.json")
    end

    -- Zen Browser Flatpak
    local app = "app.zen_browser.zen"
    if not linux or vim.fn.executable("flatpak") == 0
        or vim.system({ "flatpak", "info", app }):wait().code ~= 0 then
        return
    end

    local dir = home .. "/.var/app/" .. app .. "/.mozilla/native-messaging-hosts"
    vim.fn.mkdir(dir, "p")
    vim.fn.writefile({
        "#!/bin/sh",
        'exec flatpak-spawn --host --directory="$HOME" '
            .. vim.fn.shellescape(launcher) .. ' "$@"',
    }, dir .. "/firenvim")
    vim.fn.setfperm(dir .. "/firenvim", "rwx------")

    manifest.path = mozilla .. "/firenvim"
    vim.fn.writefile({ vim.json.encode(manifest) }, dir .. "/firenvim.json")
end

M.lazy = false

M.config = function()
    if not wnd.is_browser() then
        return
    end
    maps.config()
end

M.init = function()
    if not wnd.is_browser() then
        return
    end

    -- only take over when using the keyboard shortcut
    vim.g.firenvim_config = {
        localSettings = {
            [".*"] = {
                cmdline = "vim",
                takeover = "never"
            }
        }
    }

    -- wrap by default:
    vim.opt.wrap = true

    -- start in append mode:
    vim.cmd("set guifont=:h16")
    vim.cmd("call cursor(0, col('.') + 1)")
    vim.cmd("startinsert")
end

return M

