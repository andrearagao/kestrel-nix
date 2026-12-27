{
  pkgs,
  ...
}:
let
  treesitterWithGrammars = pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [
    p.bash
    p.dockerfile
    p.go
    p.gomod
    p.gosum
    p.gowork
    p.hcl
    p.javascript
    p.json
    p.lua
    p.markdown
    p.markdown_inline
    p.nix
    p.rust
    p.terraform
    p.toml
    p.tsx
    p.typescript
    p.yaml
  ]);
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    # Wrapped exclusively into Neovim's PATH so LSP servers and formatters are
    # always available without shadowing CI-locked toolchains in user PATH.
    extraPackages = with pkgs; [
      # Primary requested IDE targets: Terraform, Rust, Go, TypeScript, JSON
      terraform-ls
      rust-analyzer
      gopls
      gotools
      typescript-language-server
      vscode-langservers-extracted
      prettier

      # Supporting repo languages & search helpers
      bash-language-server
      nil
      shfmt
      stylua
      fd
      ripgrep
    ];

    plugins = with pkgs.vimPlugins; [
      gruvbox-nvim
      nvim-lspconfig
      SchemaStore-nvim
      blink-cmp
      conform-nvim
      telescope-nvim
      telescope-fzf-native-nvim
      plenary-nvim
      oil-nvim
      gitsigns-nvim
      trouble-nvim
      which-key-nvim
      lualine-nvim
      nvim-web-devicons
      fidget-nvim
      indent-blankline-nvim
      nvim-autopairs
      comment-nvim
      treesitterWithGrammars
    ];

    initLua = ''
      -- Leader keys (must be set before mappings/plugins)
      vim.g.mapleader = " "
      vim.g.maplocalleader = " "

      -- Core editor ergonomics
      local opt = vim.opt
      opt.number = true
      opt.relativenumber = true
      opt.signcolumn = "yes"
      opt.cursorline = true
      opt.termguicolors = true
      opt.background = "dark"
      opt.expandtab = true
      opt.shiftwidth = 2
      opt.tabstop = 2
      opt.smartindent = true
      opt.ignorecase = true
      opt.smartcase = true
      opt.incsearch = true
      opt.hlsearch = true
      opt.splitright = true
      opt.splitbelow = true
      opt.scrolloff = 6
      opt.sidescrolloff = 6
      opt.updatetime = 250
      opt.timeoutlen = 350
      opt.undofile = true
      opt.swapfile = false
      opt.clipboard = "unnamedplus"
      opt.completeopt = { "menu", "menuone", "noselect" }
      opt.winborder = "rounded"

      -- Filetype associations for OpenTofu / Terraform / JSONC
      vim.filetype.add({
        extension = {
          tf = "terraform",
          tfvars = "terraform-vars",
          tofu = "terraform",
          hcl = "hcl",
          jsonc = "jsonc",
        },
      })

      -- Gruvbox Dark theme
      require("gruvbox").setup({
        contrast = "hard",
        transparent_mode = false,
      })
      vim.cmd.colorscheme("gruvbox")

      -- Treesitter syntax highlighting via Neovim 0.12 native API (prebuilt Nix grammars)
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("kestrel_treesitter", { clear = true }),
        callback = function(ev)
          pcall(vim.treesitter.start, ev.buf)
        end,
      })

      -- Tab width overrides for Go / Rust
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("kestrel_indent", { clear = true }),
        pattern = { "go" },
        callback = function()
          vim.opt_local.expandtab = false
          vim.opt_local.tabstop = 4
          vim.opt_local.shiftwidth = 4
        end,
      })
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("kestrel_indent_rust", { clear = true }),
        pattern = { "rust" },
        callback = function()
          vim.opt_local.expandtab = true
          vim.opt_local.tabstop = 4
          vim.opt_local.shiftwidth = 4
        end,
      })

      -- Completion (blink.cmp with Nix-built Rust fuzzy matcher)
      local blink = require("blink.cmp")
      blink.setup({
        keymap = {
          preset = "default",
          ["<CR>"] = { "accept", "fallback" },
          ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
          ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        },
        appearance = {
          nerd_font_variant = "mono",
        },
        completion = {
          documentation = {
            auto_show = true,
            auto_show_delay_ms = 200,
          },
          ghost_text = { enabled = false },
        },
        signature = { enabled = true },
        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
        },
        fuzzy = {
          implementation = "prefer_rust_with_warning",
        },
      })

      -- Native Neovim 0.12 LSP configuration
      local capabilities = blink.get_lsp_capabilities()

      vim.diagnostic.config({
        severity_sort = true,
        virtual_text = { spacing = 2, prefix = "●" },
        float = { border = "rounded", source = "if_many" },
      })

      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- Terraform / OpenTofu
      vim.lsp.config("terraformls", {
        filetypes = { "terraform", "terraform-vars", "hcl" },
      })

      -- Rust
      vim.lsp.config("rust_analyzer", {
        settings = {
          ["rust-analyzer"] = {
            cargo = { allFeatures = true },
            check = { command = "clippy" },
            procMacro = { enable = true },
            inlayHints = {
              bindingModeHints = { enable = false },
              chainingHints = { enable = true },
              closingBraceHints = { enable = true, minLines = 25 },
              parameterHints = { enable = true },
              typeHints = { enable = true },
            },
          },
        },
      })

      -- Go
      vim.lsp.config("gopls", {
        settings = {
          gopls = {
            gofumpt = true,
            staticcheck = true,
            usePlaceholders = true,
            completeUnimported = true,
            semanticTokens = true,
            analyses = {
              unusedparams = true,
              shadow = true,
              nilness = true,
              unusedwrite = true,
            },
            hints = {
              assignVariableTypes = true,
              compositeLiteralFields = true,
              constantValues = true,
              functionTypeParameters = true,
              parameterNames = true,
              rangeVariableTypes = true,
            },
          },
        },
      })

      -- TypeScript / TSX / JavaScript
      vim.lsp.config("ts_ls", {
        settings = {
          typescript = {
            inlayHints = {
              includeInlayParameterNameHints = "literals",
              includeInlayFunctionParameterTypeHints = true,
              includeInlayVariableTypeHints = false,
              includeInlayPropertyDeclarationTypeHints = true,
              includeInlayFunctionLikeReturnTypeHints = true,
            },
          },
          javascript = {
            inlayHints = {
              includeInlayParameterNameHints = "literals",
              includeInlayFunctionParameterTypeHints = true,
            },
          },
        },
      })

      -- JSON / JSONC with SchemaStore catalog
      vim.lsp.config("jsonls", {
        settings = {
          json = {
            schemas = require("schemastore").json.schemas(),
            validate = { enable = true },
          },
        },
      })

      vim.lsp.enable({
        "terraformls",
        "rust_analyzer",
        "gopls",
        "ts_ls",
        "jsonls",
        "nil_ls",
        "bashls",
      })

      -- Buffer-local LSP keymaps on attach
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("kestrel_lsp_attach", { clear = true }),
        callback = function(ev)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          map("n", "gd", vim.lsp.buf.definition, "Go to definition")
          map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
          map("n", "gr", vim.lsp.buf.references, "References")
          map("n", "gi", vim.lsp.buf.implementation, "Implementations")
          map("n", "gt", vim.lsp.buf.type_definition, "Type definition")
          map("n", "K", vim.lsp.buf.hover, "Hover docs")
          map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("v", "<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("n", "<leader>ci", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
          end, "Toggle inlay hints")
          map("n", "<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
        end,
      })

      -- Formatting (conform.nvim)
      local conform = require("conform")
      conform.setup({
        formatters_by_ft = {
          terraform = { "tofu_fmt", "terraform_fmt", stop_after_first = true },
          ["terraform-vars"] = { "tofu_fmt", "terraform_fmt", stop_after_first = true },
          hcl = { "tofu_fmt", "terraform_fmt", stop_after_first = true },
          rust = { "rustfmt", lsp_format = "fallback" },
          go = { "goimports", "gofmt" },
          typescript = { "prettier" },
          typescriptreact = { "prettier" },
          javascript = { "prettier" },
          javascriptreact = { "prettier" },
          json = { "prettier" },
          jsonc = { "prettier" },
          lua = { "stylua" },
          sh = { "shfmt" },
          bash = { "shfmt" },
        },
        format_on_save = {
          timeout_ms = 2000,
          lsp_format = "fallback",
        },
      })
      vim.keymap.set({ "n", "v" }, "<leader>cf", function()
        conform.format({ async = true, lsp_format = "fallback" })
      end, { desc = "Format buffer" })

      -- Telescope fuzzy finder
      local telescope = require("telescope")
      telescope.setup({
        defaults = {
          path_display = { "truncate" },
        },
      })
      pcall(telescope.load_extension, "fzf")
      local tb = require("telescope.builtin")
      vim.keymap.set("n", "<leader>ff", tb.find_files, { desc = "Find files" })
      vim.keymap.set("n", "<leader>fg", tb.live_grep, { desc = "Live grep" })
      vim.keymap.set("n", "<leader>fb", tb.buffers, { desc = "Buffers" })
      vim.keymap.set("n", "<leader>fs", tb.lsp_document_symbols, { desc = "Document symbols" })
      vim.keymap.set("n", "<leader>fS", tb.lsp_workspace_symbols, { desc = "Workspace symbols" })
      vim.keymap.set("n", "<leader>fd", tb.diagnostics, { desc = "Diagnostics" })
      vim.keymap.set("n", "<leader>fh", tb.help_tags, { desc = "Help tags" })

      -- Oil buffer-style file explorer
      require("oil").setup({
        view_options = { show_hidden = true },
      })
      vim.keymap.set("n", "-", "<cmd>Oil<cr>", { desc = "Open parent directory" })

      -- Gitsigns
      require("gitsigns").setup({
        on_attach = function(bufnr)
          local gs = require("gitsigns")
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
          end
          map("n", "]h", function() gs.nav_hunk("next") end, "Next git hunk")
          map("n", "[h", function() gs.nav_hunk("prev") end, "Prev git hunk")
          map("n", "<leader>gp", gs.preview_hunk, "Preview git hunk")
          map("n", "<leader>gb", gs.blame_line, "Blame line")
          map("n", "<leader>gs", gs.stage_hunk, "Stage hunk")
          map("n", "<leader>gr", gs.reset_hunk, "Reset hunk")
        end,
      })

      -- Trouble diagnostics panel
      require("trouble").setup({})
      vim.keymap.set("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Workspace diagnostics" })
      vim.keymap.set("n", "<leader>xb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer diagnostics" })
      vim.keymap.set("n", "<leader>xq", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix list" })

      -- Statusline, LSP progress, indent guides, pairs, comments, which-key
      require("lualine").setup({
        options = {
          theme = "gruvbox",
          globalstatus = true,
          section_separators = "",
          component_separators = "|",
        },
        sections = {
          lualine_c = { { "filename", path = 1 } },
          lualine_x = {
            {
              function()
                local clients = vim.lsp.get_clients({ bufnr = 0 })
                if #clients == 0 then
                  return ""
                end
                local names = {}
                for _, c in ipairs(clients) do
                  table.insert(names, c.name)
                end
                return "LSP:" .. table.concat(names, ",")
              end,
            },
            "filetype",
          },
        },
      })
      require("fidget").setup({})
      require("ibl").setup({ indent = { char = "│" } })
      require("nvim-autopairs").setup({})
      require("Comment").setup({})
      require("which-key").setup({})

      -- Clear search highlight with Esc
      vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
    '';
  };
}
