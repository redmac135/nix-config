# Windows side

Templates live in `files/windows/`. WezTerm opens the `WSL:NixOS` domain in the
WSL `HOME`, with FiraCode Nerd Font and Catppuccin Mocha. The WSL distribution
must be named `NixOS`, or change `config.default_domain` in the WezTerm file.

From PowerShell in the repo checkout:

```powershell
# Copy, or symlink to keep it tracking the checkout (needs symlink permission)
Copy-Item .\files\windows\.wezterm.lua $env:USERPROFILE\.wezterm.lua
New-Item -ItemType SymbolicLink -Path $env:USERPROFILE\.wezterm.lua `
  -Target (Resolve-Path .\files\windows\.wezterm.lua)

Copy-Item .\files\windows\.wslconfig $env:USERPROFILE\.wslconfig
wsl --shutdown   # WSL re-reads .wslconfig on restart
```

`.wslconfig` only enables localhost forwarding. Uncomment and adjust the
`memory`, `processors`, and `swap` limits per machine if needed.
