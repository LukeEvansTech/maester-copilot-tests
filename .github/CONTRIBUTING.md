# Contributing

Thanks for helping with maester-copilot-tests. Please follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Reporting a problem

Open an issue with the test name, your Maester and PowerShell versions, and the result you expected. Remove anything that identifies a person, a site or your tenant first.

These tests have only been run against made-up responses. If you run one in a live tenant, please say whether the result was right.

## Adding or changing a test

Each test needs:

1. A `tests/Test-Copilot*.Tests.ps1` file, tagged as [`README.md`](../README.md#contributing) describes.
2. A file in `offline-tests/` that shows the test both passing and failing.
3. A page in `docs/docs/tests/`, an entry in `docs/zensical.toml` and a row in the `README.md` table.
4. A link to the Microsoft Learn page for the setting it reads.

A test that cannot read its setting must be skipped or fail. It must never pass.

Then run the offline tests. They need Pester 5 and Maester but no sign-in, and they also run on every pull request:

```powershell
Invoke-Pester ./offline-tests
```

## Licensing

Contributions are released under the [MIT licence](../LICENSE).
