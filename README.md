# homebrew-rattlebell

The Homebrew tap of rattlebell, the security-first package manager of the language Rattle. Its formula installs the CLI, the command `bell`.

## Install

```sh
brew install rattlebell/rattlebell/rattlebell
```

The formula installs the npm package [`rattlebell`](https://www.npmjs.com/package/rattlebell) with the Node.js of Homebrew, and gives the commands `bell`, `b`, and `rattlebell`, which are the same. Check the install:

```sh
bell --version
```

A new release arrives with `brew upgrade rattlebell`. The docs of the CLI are on [rattlebell.com](https://rattlebell.com).

## How the formula follows a release

`Formula/rattlebell.rb` holds two values of the latest release: the URL of its tarball on npm, and the SHA-256 of that tarball. Homebrew reads the version from the URL.

The workflow `Update formula` sets both. It runs each hour and asks npm for the latest version of `rattlebell`. When that is a release newer than the one of the formula, it:

1. downloads the tarball and checks it against the integrity npm recorded at the publish;
2. installs the formula with the new values on macOS and on Linux, and runs its test;
3. commits the formula to `main` as `rattlebell <version>`, when both passed.

So a publish to npm reaches the tap with no step by hand, though GitHub may start a scheduled run hours late. A prerelease such as `1.2.3-beta.1` is never taken, and neither is a version older than the one of the formula.

To update without the wait, or to set a certain version, start the workflow by hand: Actions, `Update formula`, Run workflow, with the version or with the field left empty for the latest. When GitHub has no free macOS runner, tick `skip-macos` there: the formula is then tested on Linux alone.

GitHub stops the hourly runs of a repository that saw no commit for 60 days, and says so by mail. Enable the workflow again under Actions then; a start by hand works either way.

## Changing the formula

Everything but `url` and `sha256` is edited here by hand, for instance when the CLI gains a command name or needs another dependency. The workflow `Tests` checks each push and each pull request: `brew style`, `brew audit --strict`, the install, and the test of the formula, on macOS and on Linux.

`scripts/update-formula.sh` is what the workflow runs; it works the same on your machine and needs `curl`, `jq`, `openssl`, and `shasum`:

```sh
scripts/update-formula.sh          # the latest release
scripts/update-formula.sh 1.2.3    # the release 1.2.3
```
