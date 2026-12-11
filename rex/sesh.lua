-- sesh integration: https://github.com/joshmedeski/sesh (Rex section of its README)
-- Needs Remote Control enabled in Rex (Settings > General) so sesh can switch sessions.
-- Keys are bound in keymaps.lua.
local home = os.getenv("HOME")
local sesh = "/opt/homebrew/bin/sesh"
local rex_dir = home
	.. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS"

local function run_sesh(ctx, args)
	local r = rex.exec({ sesh, unpack(args) }, {
		env = {
			HOME = home,
			PATH = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:" .. rex_dir,
			REX_BLOCK = ctx.block_id or "rex",
			SESH_REX_CLIENT = ctx.client_id or "",
		},
		timeout = 10,
	})
	if r == nil or not r.ok then
		error(r and r.stderr or ("sesh " .. args[1] .. " failed"), 0)
	end
	return r.stdout
end

local function popup(ctx, args, bounds)
	local ok, err = rex.session.new_layer({
		bounds = bounds,
		focus = true,
		layout = rex.layout.block({
			flavor = "com.superlogical.terminal.shell",
			options = { command = { "env", "SESH_REX_CLIENT=" .. (ctx.client_id or ""), sesh, unpack(args) } },
		}),
	})
	if ok == nil then
		error(err, 0)
	end
end

rex.action({
	name = "sesh_pick",
	title = "Sesh Picker",
	category = "Sessions",
	run = function(ctx)
		popup(ctx, { "picker" }, { 0.1, 0.1, 0.8, 0.8 })
	end,
})

rex.action({
	name = "sesh_url",
	title = "Sesh Open URLs",
	category = "Sessions",
	run = function(ctx)
		if run_sesh(ctx, { "url", "--list" }):match("^%s*$") then
			error("No URLs in this pane", 0)
		end
		popup(ctx, { "url" }, { 0.25, 0.1, 0.5, 0.8 })
	end,
})

rex.action({
	name = "sesh_last",
	title = "Sesh Last Session",
	category = "Sessions",
	run = function(ctx)
		run_sesh(ctx, { "last" })
	end,
})
