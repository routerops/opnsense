# Contributing

[AGENTS.md](AGENTS.md) holds the rules for every contributor, and [docs/testing.md](docs/testing.md) describes the tests.

1. Run `make venv` once to set up.
2. Run `make check` before every commit.
3. Add a changelog fragment in `changelogs/fragments/` for every user-visible change.
4. Integration tests need a dedicated OPNsense test VM. Never run them against a production router. If you have no test VM, say in the pull request that the integration tests did not run.
5. Sign off your commits with `git commit -s`. Contributions are under the [Developer Certificate of Origin](https://developercertificate.org/), there is no CLA.
6. Open a pull request to `main`. CI must be green before a merge, and pull requests are merged by rebase or squash.

For the licences, see [Licence](README.md#licence) in the README.
