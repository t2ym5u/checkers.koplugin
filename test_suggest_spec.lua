-- "Suggest a move": in 1-player mode, on the human's turn, the engine's Hard
-- search marks a legal move (one step) for the human's side, without
-- playing it. It is
-- never offered when the game is over, against a second human, or on the
-- AI's turn, and a new game, an undo or a played move drops it, even one still being
-- worked out.
local DIR = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])") or "./"
package.path = DIR .. "?.lua;" .. package.path

describe("Checkers suggest a move", function()
    local saved = {}
    local Screen, Game, AI

    -- Every other module is a stub: any field is another stub, and calling
    -- one returns its last argument, so Class:extend{} returns its table
    -- and _("x") returns "x".
    local function stub()
        return setmetatable({}, {
            __index = function(t, k) local s = stub(); rawset(t, k, s); return s end,
            __call  = function(_, a, b) if b ~= nil then return b end return a end,
        })
    end
    local function stubSearcher(name)
        return function() return stub() end, name
    end

    setup(function()
        for k, v in pairs(package.loaded) do saved[k] = v end
        for _, name in ipairs{ "screen_base", "menu_helper", "i18n", "grid_widget_base",
                                "ui/uimanager" } do
            package.loaded[name] = stub()
        end
        local searchers = package.searchers or package.loaders
        searchers[#searchers + 1] = stubSearcher
        Screen = dofile(DIR .. "screen.lua")
        Game = package.loaded[DIR .. "checkersgame"]
        AI = package.loaded[DIR .. "checkersai"]
    end)

    teardown(function()
        local searchers = package.searchers or package.loaders
        for i = #searchers, 1, -1 do
            if searchers[i] == stubSearcher then table.remove(searchers, i) end
        end
        for k in pairs(package.loaded) do
            if saved[k] == nil then package.loaded[k] = nil end
        end
        for k, v in pairs(saved) do package.loaded[k] = v end
    end)

    -- A screen on a fresh game (methods it does not define do nothing);
    -- deferred actions queue up in `pending`
    -- until run by hand, and cancelScheduled drops them as ScreenBase does.
    local function newScreen(settings)
        settings = settings or {}
        local scr
        scr = setmetatable({
            plugin = {
                getSetting  = function(_, k, d) if settings[k] == nil then return d end return settings[k] end,
                saveSetting = function(_, k, v) settings[k] = v end,
                saveState   = function() end,
            },
            board_widget = { refresh = function() end },
            pending      = {},
            schedule     = function(self, _, fn) self.pending[#self.pending + 1] = fn end,
            cancelScheduled = function(self) self.pending = {} end,
            buildLayout  = function() end,
            status       = nil,
            updateStatus = function(self, msg)
                if not msg and self.suggestion then msg = "Suggested move highlighted" end
                self.status = msg
            end,
        }, { __index = function(_, k)
            if Screen[k] ~= nil then return Screen[k] end
            -- Plain fields the screen keeps; anything else is a method that does nothing.
            if k == "suggestion" or k == "_suggest_seq" or k == "selected"
                or k == "ai_pending" or k == "closed" then return nil end
            return function() end
        end })
        scr.game = Game.new()
        return scr
    end

    local function runPending(scr)
        local list = scr.pending
        scr.pending = {}
        for _, fn in ipairs(list) do fn() end
    end

    -- Hard searches until its time budget runs out: a short one here.
    before_each(function() AI.time_scale = 0.02 end)
    after_each(function() AI.time_scale = 1 end)

    local function isLegal(game, m)
        for _, l in ipairs(game:get_possible_moves()) do
            if l[1] == m.from and l[2] == m.to then return true end
        end
        return false
    end

    it("marks a legal move for the human's side and does not play it", function()
        for _, color in ipairs{ "black", "white" } do
            local scr = newScreen{ player_color = color }
            if color == "white" then
                local m = scr.game:get_possible_moves()[1]   -- the AI (Black) opens
                scr.game:move(m[1], m[2])
            end
            assert.equals(color == "white" and 2 or 1, scr.game:whose_turn())
            local before = scr.game:serialize()
            scr:onSuggest()
            assert.equals("Thinking…", scr.status)
            assert.is_nil(scr.suggestion)
            runPending(scr)
            local m = scr.suggestion
            assert.is_table(m)
            assert.is_true(isLegal(scr.game, m))
            assert.same(m, scr:_highlight().suggestion)
            assert.same(before, scr.game:serialize())
            assert.equals("Suggested move highlighted", scr.status)
        end
    end)

    it("is not offered when the game is over, against a human, or on the AI's turn", function()
        local scr = newScreen{ players = 2 }
        assert.is_false(scr:canSuggest())
        scr:onSuggest()
        assert.equals(0, #scr.pending)

        scr = newScreen{ player_color = "white" }  -- Black, the AI, opens
        assert.is_false(scr:canSuggest())

        scr = newScreen()
        scr.game.is_over = function() return true end
        assert.is_false(scr:canSuggest())
        scr:onSuggest()
        assert.equals(0, #scr.pending)
    end)

    it("is dropped by a new game, even while being worked out", function()
        local scr = newScreen()
        scr:onSuggest()
        local stale = scr.pending[1]
        scr:onNewGame()
        assert.equals(0, #scr.pending)
        stale()   -- an action that ran anyway must not mark the new game
        assert.is_nil(scr.suggestion)

        scr:onSuggest()
        runPending(scr)
        assert.is_table(scr.suggestion)
        scr:onNewGame()
        assert.is_nil(scr.suggestion)
    end)

    it("is dropped by undo, even while being worked out", function()
        local scr = newScreen()
        for _ = 1, 2 do
            local m = scr.game:get_possible_moves()[1]
            scr.game:move(m[1], m[2])
        end
        scr:onSuggest()
        local stale = scr.pending[1]
        scr:onUndo()
        assert.equals(0, #scr.pending)
        stale()
        assert.is_nil(scr.suggestion)

        for _ = 1, 2 do
            local m = scr.game:get_possible_moves()[1]
            scr.game:move(m[1], m[2])
        end
        scr:onSuggest()
        runPending(scr)
        assert.is_table(scr.suggestion)
        scr:onUndo()
        assert.is_nil(scr.suggestion)
    end)

    it("is kept while the piece is selected, and cleared by the move played", function()
        local scr = newScreen()
        scr:onSuggest()
        runPending(scr)
        local m = scr.suggestion
        scr:onSquareTap(m.from)
        assert.equals(m.from, scr.selected)
        assert.same(m, scr.suggestion)
        scr:onSquareTap(m.to)
        assert.is_nil(scr.suggestion)
    end)

    it("is cleared when switching to two players", function()
        local scr = newScreen()
        scr:onSuggest()
        runPending(scr)
        assert.is_table(scr.suggestion)
        local MenuHelper = package.loaded["menu_helper"]
        local picker
        MenuHelper.openPickerMenu = function(opts) picker = opts end
        scr:openPlayersMenu()
        picker.on_select(2)
        assert.is_nil(scr.suggestion)
    end)
end)
