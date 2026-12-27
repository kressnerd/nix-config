{
  config,
  lib,
  ...
}:
{
  assertions = [
    {
      assertion = config.stylix.enable;
      message = "J6G6Y9JK7L: stylix must be enabled";
    }
    {
      assertion = config.stylix.polarity == "light";
      message = "J6G6Y9JK7L: stylix polarity must be light, got ${config.stylix.polarity}";
    }
    {
      assertion = config.stylix.base16Scheme.base00 == "fafafa";
      message = "J6G6Y9JK7L: stylix base16 scheme base00 must be One Light background (fafafa), got ${config.stylix.base16Scheme.base00}";
    }
    {
      assertion = config.programs.aerospace.enable;
      message = "aerospace: programs.aerospace.enable must be true — import features/macos/aerospace.nix";
    }
    {
      assertion = lib.versionAtLeast config.programs.aerospace.package.version "0.22.2";
      message = "aerospace: version must be at least 0.22.2 for the macOS 27.3 permission model, got ${config.programs.aerospace.package.version}";
    }
    {
      assertion = (config.programs.aerospace.settings.config-version or 1) == 2;
      message = "aerospace: config-version must be 2";
    }
    {
      assertion =
        let
          settings = config.programs.aerospace.settings;
          workspaces = lib.concatMap (
            command:
            let
              match = builtins.match "(move-node-to-)?workspace ([^-].*)" command;
            in
            lib.optional (match != null) (builtins.elemAt match 1)
          ) (builtins.attrValues settings.mode.main.binding);
        in
        lib.all (name: builtins.elem name (settings.persistent-workspaces or [ ])) workspaces;
      message = "aerospace: every workspace named in a binding must be in persistent-workspaces";
    }
    {
      assertion =
        let
          settings = config.programs.aerospace.settings;
        in
        !(builtins.hasAttr "workspace-to-monitor-force-assignment" settings);
      message = "aerospace: workspace-to-monitor-force-assignment must be absent — dynamic monitor assignment";
    }
    {
      assertion =
        let
          bindings = config.programs.aerospace.settings.mode.main.binding;
        in
        builtins.hasAttr "alt-h" bindings
        && builtins.match ".*all-monitors-outer-frame.*" bindings."alt-h" != null;
      message = "aerospace: alt-h focus must use --boundaries all-monitors-outer-frame for cross-monitor navigation";
    }
    {
      assertion =
        let
          bindings = config.programs.aerospace.settings.mode.main.binding;
        in
        builtins.hasAttr "alt-tab" bindings && builtins.match ".*dfs-next.*" bindings."alt-tab" != null;
      message = "aerospace: alt-tab must be bound to dfs-next (cyclic window focus in workspace)";
    }
    {
      assertion =
        let
          bindings = config.programs.aerospace.settings.mode.main.binding;
        in
        builtins.hasAttr "alt-backtick" bindings
        && bindings."alt-backtick" == "focus-monitor --wrap-around next";
      message = "aerospace: alt-backtick must be bound to focus-monitor --wrap-around next";
    }
    {
      assertion =
        let
          bindings = config.programs.aerospace.settings.mode.main.binding;
        in
        builtins.hasAttr "alt-ctrl-l" bindings
        && bindings."alt-ctrl-l" == "move-workspace-to-monitor --wrap-around next";
      message = "aerospace: alt-ctrl-l must be bound to move-workspace-to-monitor --wrap-around next";
    }
    {
      assertion =
        let
          settings = config.programs.aerospace.settings;
        in
        builtins.hasAttr "on-focused-monitor-changed" settings
        && settings."on-focused-monitor-changed" == [ "move-mouse monitor-lazy-center" ];
      message = "aerospace: on-focused-monitor-changed must move mouse to monitor center";
    }
    {
      assertion =
        let
          bindings = config.programs.aerospace.settings.mode.main.binding;
        in
        builtins.hasAttr "alt-1" bindings && bindings."alt-1" == "workspace 1-WWW";
      message = "aerospace: alt-1 must switch to named workspace 1-WWW";
    }
    {
      assertion =
        let
          settings = config.programs.aerospace.settings;
        in
        builtins.hasAttr "on-window-detected" settings && builtins.length settings.on-window-detected > 0;
      message = "aerospace: on-window-detected rules must be configured for auto-placement";
    }
    {
      assertion =
        let
          bindings = config.programs.aerospace.settings.mode.main.binding;
        in
        builtins.hasAttr "alt-t" bindings && builtins.match ".*Marta.*" bindings."alt-t" != null;
      message = "aerospace: alt-t must open Marta";
    }
    # --- global ---
    {
      assertion = builtins.any (p: lib.getName p == "htop") config.home.packages;
      message = "global: htop must be installed";
    }
    # --- cli/ansible ---
    {
      assertion = builtins.any (p: lib.getName p == "ansible-core") config.home.packages;
      message = "J6G6Y9JK7L: ansible must be installed — import features/cli/ansible.nix";
    }
    # --- cli/cloud-tools ---
    {
      assertion = builtins.any (p: lib.getName p == "google-cloud-sdk") config.home.packages;
      message = "cloud-tools: google-cloud-sdk must be installed";
    }
    # --- cli/deploy-tools ---
    {
      assertion = builtins.any (p: lib.getName p == "colmena") config.home.packages;
      message = "deploy-tools: colmena must be installed";
    }
    # --- cli/git ---
    {
      assertion = config.programs.git.enable;
      message = "git: programs.git.enable must be true";
    }
    {
      assertion = builtins.any (p: lib.getName p == "git-filter-repo") config.home.packages;
      message = "git: git-filter-repo must be installed";
    }
    {
      assertion = builtins.any (p: lib.getName p == "mob") config.home.packages;
      message = "git: mob must be installed";
    }
    # --- cli/kitty ---
    {
      assertion = config.programs.kitty.enable;
      message = "kitty: programs.kitty.enable must be true";
    }
    # --- cli/shell-utils ---
    {
      assertion = builtins.any (p: lib.getName p == "lazygit") config.home.packages;
      message = "shell-utils: lazygit must be installed";
    }
    {
      assertion = builtins.any (p: lib.getName p == "bats-with-libraries") config.home.packages;
      message = "shell-utils: bats (with bats-support + bats-assert) must be installed";
    }
    {
      assertion = builtins.any (p: lib.getName p == "ouch") config.home.packages;
      message = "shell-utils: ouch must be installed so .zip archives can be extracted";
    }
    # --- cli/sops ---
    {
      assertion = builtins.any (p: lib.getName p == "age") config.home.packages;
      message = "sops: age must be installed";
    }
    # --- cli/ssh ---
    {
      assertion = config.programs.ssh.enable;
      message = "ssh: programs.ssh.enable must be true";
    }
    # --- cli/starship ---
    {
      assertion = config.programs.starship.enable;
      message = "starship: programs.starship.enable must be true";
    }
    # --- cli/vim ---
    {
      assertion = config.programs.vim.enable;
      message = "vim: programs.vim.enable must be true";
    }
    # --- cli/yazi ---
    {
      assertion = config.programs.yazi.enable;
      message = "yazi: programs.yazi.enable must be true";
    }
    # --- cli/fish ---
    {
      assertion = config.programs.fish.enable;
      message = "fish: programs.fish.enable must be true";
    }
    # --- development/containers ---
    {
      assertion = builtins.any (p: lib.getName p == "podman") config.home.packages;
      message = "containers: podman must be installed";
    }
    # --- development/formatters ---
    {
      assertion = builtins.any (p: lib.getName p == "nixfmt") config.home.packages;
      message = "formatters: nixfmt must be installed";
    }
    # --- development/go ---
    {
      assertion = builtins.any (p: lib.getName p == "go") config.home.packages;
      message = "go: go must be installed";
    }
    # --- development/python-tools ---
    {
      assertion = builtins.any (p: lib.getName p == "uv") config.home.packages;
      message = "python-tools: uv must be installed";
    }
    # --- development/nodejs ---
    {
      assertion = builtins.any (p: lib.getName p == "nodejs") config.home.packages;
      message = "nodejs: nodejs must be installed";
    }
    # --- development/fnm ---
    {
      assertion = builtins.any (p: lib.getName p == "fnm") config.home.packages;
      message = "fnm: fnm must be installed";
    }
    # --- development/opencode ---
    {
      assertion = builtins.any (p: lib.getName p == "opencode") config.home.packages;
      message = "opencode: opencode must be installed";
    }
    {
      assertion = builtins.any (
        p: lib.getName p == "opencode" && lib.versionAtLeast (lib.getVersion p) "2.0.28"
      ) config.home.packages;
      message = "opencode: OpenCode must be at version 2.0.28 or newer";
    }
    # --- development/maki ---
    {
      assertion = builtins.any (
        p: lib.getName p == "maki" && lib.versionAtLeast (lib.getVersion p) "0.7.0"
      ) config.home.packages;
      message = "maki: Maki must be at version 0.7.0 or newer";
    }
    # --- development/givn ---
    {
      assertion = builtins.any (p: lib.getName p == "givn") config.home.packages;
      message = "givn: givn must be installed";
    }
    # --- productivity/browser ---
    {
      assertion = config.programs.firefox.enable;
      message = "browser: programs.firefox.enable must be true";
    }
    # --- productivity/firefox-company ---
    {
      assertion = config.programs.firefox.profiles ? "company";
      message = "firefox-company: company Firefox profile must be configured";
    }
    {
      assertion =
        let
          allCompanyExts =
            (config.programs.firefox.profiles.company.extensions.packages or [ ])
            ++ (config.programs.firefox.profiles.client001.extensions.packages or [ ])
            ++ (config.programs.firefox.profiles.client002.extensions.packages or [ ]);
        in
        !(builtins.any (
          p: (lib.getName p) == "keepassxc-browser" || (p.pname or p.name or "") == "keepassxc-browser"
        ) allCompanyExts);
      message = "firefox-company: keepassxc-browser must not be present in company or customer profiles";
    }
    # --- productivity/mac-tools ---
    {
      assertion = builtins.any (p: lib.getName p == "utm") config.home.packages;
      message = "mac-tools: utm must be installed";
    }
    # --- productivity/emacs-doom ---
    {
      assertion = config.fonts.fontconfig.enable;
      message = "emacs-doom: fonts.fontconfig.enable must be true";
    }
    {
      assertion = builtins.any (p: lib.getName p == "ripgrep") config.home.packages;
      message = "emacs-doom: ripgrep must be installed (Doom ivy/counsel search uses rg)";
    }
    {
      assertion = !(builtins.any (p: lib.getName p == "silver-searcher") config.home.packages);
      message = "emacs-doom: silver-searcher (ag) must not be installed — ripgrep replaces it";
    }
    # --- home.sessionPath ---
    {
      assertion = builtins.elem "$HOME/.cargo/bin" config.home.sessionPath;
      message = "J6G6Y9JK7L: ~/.cargo/bin must be in home.sessionPath";
    }
    # --- productivity/emacs-doom ---
    {
      assertion = !config.services.gpg-agent.enableSshSupport;
      message = "emacs-doom: services.gpg-agent.enableSshSupport must be false to prevent hijacking macOS SSH_AUTH_SOCK";
    }
    # --- cli/ssh: identity selection ---
    # Scenario: The work laptop keeps its per-purpose identity selection.
    {
      assertion =
        config.programs.ssh.settings."github-personal".data.IdentityFile
        == "~/.ssh/id_ed25519_personal_2026-10-04";
      message = "J6G6Y9JK7L: the private-repository connection must keep its per-purpose identity file, got ${
        config.programs.ssh.settings."github-personal".data.IdentityFile
      }";
    }
    {
      assertion =
        lib.hasInfix "ssh -i ~/.ssh/id_ed25519_personal_2026-10-04 -o IdentitiesOnly=yes"
          config.sops.templates."git-personal".content;
      message = "J6G6Y9JK7L: the workspace identity configuration must keep its per-purpose identity file";
    }
    {
      assertion =
        config.programs.ssh.settings ? "github-company"
        && config.programs.ssh.settings ? "github-client001"
        && config.programs.ssh.settings ? "bitbucket-client002";
      message = "J6G6Y9JK7L: the work identity connection entries must remain declared";
    }
    {
      assertion =
        config.programs.ssh.includes == [
          "config.d/company"
          "config.d/client002"
          "config.d/nix-builder"
        ];
      message = "J6G6Y9JK7L: the three manually maintained work-laptop ssh configuration files must remain included, got ${builtins.toJSON config.programs.ssh.includes}";
    }
    # --- development/omp: the agent, its servers and its guard ---
    {
      assertion = builtins.any (p: lib.getName p == "omp") config.home.packages;
      message = "J6G6Y9JK7L: the coding agent (omp) must be installed — import features/development/omp.nix";
    }
    {
      assertion = builtins.any (
        p: lib.getName p == "omp" && lib.versionAtLeast (lib.getVersion p) "18.10"
      ) config.home.packages;
      message = "J6G6Y9JK7L: the coding agent must be at version 18.10 or newer";
    }
    {
      assertion =
        let
          mcpFile = config.home.file.".omp/agent/mcp.json" or null;
          servers = if mcpFile == null then { } else (builtins.fromJSON mcpFile.text).mcpServers or { };
        in
        servers ? context7 && servers ? "kagi-search";
      message = "J6G6Y9JK7L: the coding agent must declare both shared model servers, as thiniel does";
    }
    {
      assertion = config.home.activation ? installOmpSopsGuard;
      message = "J6G6Y9JK7L: the agent's secret-access guard must be declared for installation";
    }
    {
      # The shared browser feature states the profile location for Linux only
      # (change `quiet-configuration-evaluation`); the MacBook keeps the platform
      # default, so this guard fails if that guard is ever dropped.
      assertion = config.programs.firefox.configPath == "Library/Application Support/Firefox";
      message = "J6G6Y9JK7L: the browser profile must stay at the macOS default path, got ${config.programs.firefox.configPath}";
    }
    # --- github-fetch-credential ---
    # Scenario: The work MacBook declares the credential it presents to the GitHub host
    {
      assertion = config.sops.secrets ? "github/access-token";
      message = "J6G6Y9JK7L: the GitHub fetch credential must be declared as secret material (github/access-token)";
    }
    {
      assertion =
        config.sops.templates ? "nix-github-access-tokens"
        && config.sops.templates."nix-github-access-tokens".mode == "0400"
        &&
          config.sops.templates."nix-github-access-tokens".path
          == "${config.home.homeDirectory}/.config/sops-nix/secrets/rendered/nix-github-access-tokens";
      message = "J6G6Y9JK7L: the rendered credential fragment must be mode 0400 at the owner's runtime secret path";
    }
    {
      assertion =
        lib.hasInfix
          "!include ${config.home.homeDirectory}/.config/sops-nix/secrets/rendered/nix-github-access-tokens"
          config.xdg.configFile."nix/nix.conf".text;
      message = "J6G6Y9JK7L: the owner's nix configuration must include the rendered credential fragment";
    }
  ];
}
