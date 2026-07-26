local M = {}

local last_cmd = ""

Cmd_win_id = nil
Cmd_buf = nil

local function close_buffer()
    if Cmd_buf and vim.api.nvim_win_is_valid(Cmd_win_id) then
	vim.api.nvim_win_close(Cmd_win_id, true)
    end

    if Cmd_buf and vim.api.nvim_buf_is_valid(Cmd_buf) then
	vim.api.nvim_buf_delete(Cmd_buf, { force = true })
    end

    Cmd_win_id = nil
    Cmd_buf = nil
end

local function create_buffer()
    local buf = vim.api.nvim_create_buf(false, true)

    local uis = vim.api.nvim_list_uis()[1]
    local width = uis.width
    local height = uis.height

    local float_width = math.ceil(width * 0.3)
    local float_height = math.ceil(height * 0.3)

    local row = math.ceil((height - float_height) / 2)
    local col = math.ceil((width - float_width) / 2)

    local opts = {
	relative = "editor",
	width = float_width,
	height = float_height,
	row = row,
	col = col,
	style = "minimal",
	border = "single",
	title = "Cmd buffer",
	title_pos = "center",
    }

    local win = vim.api.nvim_open_win(buf, true, opts)

    return buf, win
end

local function submit_buffer_contents()
    local lines = vim.api.nvim_buf_get_lines(Cmd_buf, 0, -1, false)

    close_buffer()

    local content = table.concat(lines, " ")

    if content ~= "" then
        last_cmd = content
        vim.cmd(content)
	vim.cmd('stopinsert')
    else
        print("NULL")
	vim.cmd('stopinsert')
    end
end

function M.toggle_ui()
    if Cmd_win_id ~= nil and vim.api.nvim_win_is_valid(Cmd_win_id) then
	close_buffer()
	return
    end

    Cmd_buf, Cmd_win_id = create_buffer()

    vim.api.nvim_buf_set_name(Cmd_buf, "Cmd_buffer")

    vim.api.nvim_set_option_value("filetype", "cmd", { buf = Cmd_buf })

    if last_cmd ~= "" then
        vim.api.nvim_buf_set_lines(Cmd_buf, 0, -1, false, { last_cmd })

        vim.api.nvim_win_set_cursor(Cmd_win_id, { 1, #last_cmd })
    end

    vim.keymap.set('n', 'q', close_buffer, { buffer = Cmd_buf, silent = true })

    vim.keymap.set({'n', 'i'}, '<CR>', submit_buffer_contents, { buffer = Cmd_buf, silent = true })

end

return M
