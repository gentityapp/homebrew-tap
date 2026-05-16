# gentityapp/homebrew-tap

Homebrew tap for [Gentity](https://gentity.ai) tools.

## Install the `gentity` CLI

```bash
brew install gentityapp/tap/gentity
```

Or, if you want to keep the tap pinned for explicit upgrades:

```bash
brew tap gentityapp/tap
brew install gentity
brew upgrade gentity   # later, when a new release is published
```

After install:

```bash
gentity --version
gentity login --token gn_live_...    # mint one at https://gentity.ai/dashboard/settings/tokens
gentity compute create --agent claude-code --model claude-sonnet-4-5
```

Source for the CLI lives at [github.com/gentityapp/cli](https://github.com/gentityapp/cli).
This tap only hosts the Homebrew formula and the script that bumps it on
each new CLI release.

## Updating the formula (release time)

Run from the CLI repo (or anywhere with a clone of it):

```bash
./scripts/bump-version.sh <new-version>
# e.g. ./scripts/bump-version.sh 0.0.3
```

The script fetches the `.sha256` sidecars from the new GitHub Release,
rewrites `Formula/gentity.rb`'s `version` and four sha256 lines, and
prints the diff. Commit + push and `brew upgrade gentity` picks it up.

## License

MIT — see [LICENSE](LICENSE).
