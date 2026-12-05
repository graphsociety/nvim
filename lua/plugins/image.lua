return {
    "3rd/image.nvim",
    lazy = false,
    build = false,

    init = function()
        -- Force direct Kitty graphics transmission.
        -- Workaround for Herdr Desktop.
        if not vim.env.SSH_TTY then
            vim.env.SSH_TTY = "/dev/tty"
        end
    end,

    opts = {
        backend = "kitty",
        processor = "magick_cli",

        kitty_method = "normal",
        kitty_direct_chunk_size = 4096,

        max_width_window_percentage = 100,
        max_height_window_percentage = 40,

        window_overlap_clear_enabled = true,
        editor_only_render_when_focused = false,

        max_width = 100,
        max_height = 20,

        integrations = {
            markdown = {
                enabled = true,
                clear_in_insert_mode = true,
                download_remote_images = false,
                only_render_image_at_cursor = false,
                filetypes = {
                    "markdown",
                    "quarto",
                },
            },

            neorg = { enabled = false },
            typst = { enabled = true },
        },
    },
}
