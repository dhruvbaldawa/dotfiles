# dotfiles

Two tools: [chezmoi](https://chezmoi.io/) puts the config files in place, and
[mise](https://mise.jdx.dev/) installs everything else.

## Set up a machine

```bash
sh -c "$(curl -fsLS https://get.chezmoi.io)" -- -b ~/.local/bin init --apply dhruvbaldawa
```

This asks for a secrets profile (`personal` or `work`), a git email and a git signing key,
installs mise and the packages in `files/mise/`, then writes the dotfiles.

Then, once per machine:

```bash
gh auth login
gpg --import < keyfile                                        # exported from another machine
gopass clone git@github.com:dhruvbaldawa/secrets.git
```

For GPG agent caching and Keychain integration, see [docs/gpg_setup.md](docs/gpg_setup.md).

## Day to day

| To | Run |
| --- | --- |
| Pull and apply changes | `chezmoi update` (or `syncconfigs`) |
| Add or pin a tool | `mise use -g yq@4.44`, then commit `files/mise/config.toml` |
| Add a system package or app | edit `files/mise/config.toml`, then `chezmoi apply` |
| Upgrade tools and packages | `runupdate` |
| Change the setup answers | `chezmoi init --prompt` |

A failed install never blocks the dotfiles: `chezmoi apply` finishes and retries it next time.
Removing an entry does not uninstall it; `mise prune` and
`mise bootstrap packages prune --dry-run` show what is left over.

## What's included

- **Shell**: zsh with antidote, starship prompt
- **Editors**: vim, VS Code settings
- **Git**: config with delta diff, diff-so-fancy
- **Secrets**: gopass integration with GPG, 7-day passphrase caching
- **Tools**: fzf, ripgrep, zoxide, jq, and more

## Configuration

Per-machine settings (SSH signing keys, extra Claude profiles, git include rules) live in
`.chezmoidata/local.yaml`, which is not committed. Start from `.chezmoidata_template/local.yaml`.

## Machine-local config: `~/.extra`

`~/.zshrc` sources `~/.extra` last, if it exists. It holds machine-specific config
(work PATHs, per-machine secrets, tool init added by installers) and is deliberately
**not managed by chezmoi** — create it by hand on each machine.

Rules for `~/.extra`:

- No literal secrets — reference gopass instead.
- No synchronous `gopass show` or `eval "$(cmd)"` at startup. Each gopass call costs
  ~0.5–1s per shell. Batch secret exports behind the tmpfs cache pattern used in
  `tools.sh` (7-day TTL, `umask 077`, atomic `command mv -f` write, only cache
  when every lookup succeeds), or use `__cache_eval` from `.zshrc` for tool inits.
