{
  lib,
  config,
  pkgs,
  ...
}: let
  mcpServers = {
    cloudflare.url = "https://mcp.cloudflare.com/mcp";
    cloudflare-bindings.url = "https://bindings.mcp.cloudflare.com/mcp";
    cloudflare-builds.url = "https://builds.mcp.cloudflare.com/mcp";
    cloudflare-docs.url = "https://docs.mcp.cloudflare.com/mcp";
    cloudflare-observability.url = "https://observability.mcp.cloudflare.com/mcp";
    supabase.url = "https://mcp.supabase.com/mcp";
    resend.url = "https://mcp.resend.com/mcp";
  };
in {
  home.username = "ezhao";
  home.homeDirectory = "/home/ezhao";
  home.stateVersion = "26.05";

  home.sessionVariables = {
    BROWSER = "explorer.exe";
    CHROME_DEVTOOLS_AXI_EXECUTABLE_PATH = "${pkgs.chromium}/bin/chromium";
  };
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  home.packages = with pkgs; [
    # Core
    git
    fd
    ripgrep # required for agent search and Neovim
    nodejs # Firstmate's universal toolchain (also available without mise)
    curl
    tmux # Firstmate's default runtime backend
    chromium
    lazygit
    lazydocker
    bubblewrap
    cloudflared
    esptool
    # Build and verification deps for runtimes installed by mise
    python3
    gcc
    gnumake
    cmake
    pkg-config
    zlib.dev
    openssl
    openssl.dev
    gnupg
    uv

    # Language Servers (LSPs)
    lua-language-server
    vscode-langservers-extracted # html, css, json
    dockerfile-language-server
    yaml-language-server
    svelte-language-server
    typescript-language-server
    pyright
    nil # nix LSP
    bash-language-server
    clang-tools # provides clangd and clang-format
    cmake-language-server
    rust-analyzer
    sqls

    # Formatters & Linters
    ruff # replaces black + python linter
    stylua # lua formatter
    prettierd
    alejandra # nix formatter

    # Utilities
    gh
    jq
    supabase-cli
    wrangler

    # https://github.com/numtide/llm-agents.nix
    llmAgents.opencode
    llmAgents.herdr
    llmAgents.antigravity-cli # `agy`, proprietary; see docs/agents.md

    # kunchenguid
    treehouse
    noMistakes
    firstmateTools.gh-axi
    firstmateTools.chrome-devtools-axi
    firstmateTools.chrome-devtools-mcp
    firstmateTools.lavish-axi
    firstmateTools.tasks-axi
    firstmateTools.quota-axi
  ];

  # ---------------------------------------------------------------------------
  # Program configs
  # ---------------------------------------------------------------------------
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "Ethan Zhao";
        email = "ethan.yzhao@outlook.com";
      };
      color.ui = true;
      push.autoSetupRemote = true;
      pull.rebase = true;
      rebase.updateRefs = true;
      credential."https://github.com".helper = "!gh auth git-credential";
      credential."https://gist.github.com".helper = "!gh auth git-credential";
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    extraPackages = [pkgs.copilot-language-server];
    # Avoid rustup/mise shims shadowing the Nix-provided language server.
    extraWrapperArgs = ["--set" "NVIM_RUST_ANALYZER" (lib.getExe pkgs.rust-analyzer)];

    # Pre-compile Tree-sitter parsers into the Nix store
    plugins = let
      copilotLua = pkgs.vimPlugins.copilot-lua.overrideAttrs {
        src = pkgs.fetchFromGitHub {
          owner = "zbirenbaum";
          repo = "copilot.lua";
          rev = "refs/tags/v3.0.0";
          hash = "sha256-lfma6pmMPVs4AOwkj69UoSI6Ue7RW4rOuwa1+G5UJ50=";
        };
      };
    in
      with pkgs.vimPlugins; [
        # UI & Theme
        snacks-nvim
        catppuccin-nvim
        oil-nvim

        # LSP & Formatting
        nvim-lspconfig
        conform-nvim

        # Mini suite
        mini-nvim

        # Completion & Snippets
        nvim-cmp
        cmp-nvim-lsp
        copilotLua
        (copilot-cmp.overrideAttrs {
          dependencies = [copilotLua];
        })
        luasnip
        friendly-snippets

        # Treesitter
        nvim-ts-autotag
        (nvim-treesitter.withPlugins (p: [
          p.bash
          p.c
          p.cpp
          p.css
          p.dockerfile
          p.go
          p.html
          p.javascript
          p.json
          p.lua
          p.nix
          p.python
          p.rust
          p.sql
          p.svelte
          p.typescript
          p.yaml
        ]))
      ];
  };

  # Symlink Neovim config directory
  xdg.configFile."nvim".source = ./nvim;

  programs.starship = {
    enable = true;
    enableZshIntegration = true;

    settings = builtins.fromTOML (
      builtins.readFile "${pkgs.starship}/share/starship/presets/nerd-font-symbols.toml"
    );
  };

  programs.mise = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    syntaxHighlighting.enable = true;
    autosuggestion.enable = true;

    history = {
      size = 1000;
      save = 1000;
      path = "${config.home.homeDirectory}/.zsh_history";
      ignorePatterns = [
        "exit"
        "cd"
        "ls"
        "bg"
        "fg"
        "history"
        "f"
        "fd"
        "vim"
      ];
    };

    shellAliases = {
      cls = "clear";
      ll = "ls -la --color=auto";
      lzd = "lazydocker";
      lg = "lazygit";

      # WSL shortcut
      shutdown = "wsl.exe --shutdown";
    };

    sessionVariables = {
      MANPAGER = "nvim +Man!";
    };

    initContent = ''
      # Autosuggestions strategy
      ZSH_AUTOSUGGEST_STRATEGY=(history completion)
      ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'

      # Enable menu selection for completions
      zstyle ':completion:*' menu select

      # Edit command line widget (Ctrl+X, then E to edit command in Neovim)
      autoload -U edit-command-line
      zle -N edit-command-line
      bindkey '^Xe' edit-command-line
    '';
  };

  programs.home-manager.enable = true;

  # ---------------------------------------------------------------------------
  # Coding agents
  # ---------------------------------------------------------------------------

  # MCP servers shared by Claude Code, Codex, and Pi. Each one signs in with
  # OAuth on first use, so no secrets live in this file.
  # Claude Code: /mcp. Codex: codex mcp login <name>. Pi: /mcp or pi mcp login <name>.
  programs.claude-code = {
    enable = true;
    package = pkgs.llmAgents.claude-code;
    inherit mcpServers;
    context = "@~/.AGENTS.md\n";
  };

  programs.codex = {
    enable = true;
    package = pkgs.llmAgents.codex;
    settings.mcp_servers = mcpServers;
    # Codex writes model choices and project trust levels to config.toml.
    mutableSettings = true;
    context = ./files/AGENTS.md;
  };

  programs.pi-coding-agent = {
    enable = true;
    package = pkgs.llmAgents.pi;
    context = ./files/AGENTS.md;
  };

  # Pi has no Home Manager MCP option, and /mcp and `pi mcp add` write to
  # mcp.json, so merge the declared servers into it like Codex's config.toml.
  # Declared fields win; other servers and Pi's per-server toggles are kept.
  home.activation.piMcpServers = lib.hm.dag.entryAfter ["linkGeneration"] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "json";
      empty = "{}";
      mode = "600";
      path = "${config.programs.pi-coding-agent.configDir}/mcp.json";
      staticSettings = (pkgs.formats.json {}).generate "pi-mcp.json" {mcpServers = mcpServers;};
      jqOperation = "$dynamic * $static";
    }
  );

  # ---------------------------------------------------------------------------
  # Files
  # ---------------------------------------------------------------------------

  xdg.configFile."mise/config.toml".source = ./files/mise/config.toml;
  home.file.".AGENTS.md".source = ./files/AGENTS.md;
  home.file.".config/opencode/AGENTS.md".source = ./files/AGENTS.md;

  home.activation.installAgentExtensions = let
    herdr = lib.getExe pkgs.llmAgents.herdr;
    pi = pkgs.llmAgents.pi;
  in
    lib.hm.dag.entryAfter ["writeBoundary"] ''
      if ! ${herdr} integration status | ${pkgs.gnugrep}/bin/grep -Fq 'pi: current'; then
        run ${herdr} integration install pi
      fi

      pi_agent_dir="''${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"
      pi_settings="$pi_agent_dir/settings.json"
      if ! ${pkgs.jq}/bin/jq -e --arg packageName '@ygncode/pi-web' '
        any(.packages[]?;
          if type == "string" then
            . == ("npm:" + $packageName) or startswith("npm:" + $packageName + "@")
          else
            (.source // "") as $source |
            $source == ("npm:" + $packageName) or ($source | startswith("npm:" + $packageName + "@"))
          end
        )
      ' "$pi_settings" >/dev/null 2>&1; then
        # Pi spawns npm, and pi-web's installer downloads its binary with curl.
        # The installer also records PATH for its service, which needs pi itself.
        PATH="${lib.makeBinPath [pkgs.nodejs pkgs.curl pi]}:$PATH" \
          run ${lib.getExe pi} install npm:@ygncode/pi-web@beta
      fi
    '';
}
