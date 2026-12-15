# gitmsg-scopes

Commit message template with scope hints for SSH config repositories.

## Install

./install.sh global

Use ./install.sh local inside a repository for a local setting.

## Files

- .gitmessage: commit template
- config/commit_scopes.toml: scope hints
- scripts/scopes.sh: list scopes or show one
- scripts/check-template.sh: local checks

## Check

./scripts/check-template.sh
./scripts/scopes.sh show ssh

Template path is written to git config by the installer.
