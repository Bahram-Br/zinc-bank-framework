# Zinc Bank Framework
[![CI](https://github.com/Bahram-Br/zinc-bank-framework/actions/workflows/ci.yml/badge.svg)](https://github.com/Bahram-Br/zinc-bank-framework/actions/workflows/ci.yml)

UI test automation for the [Zinc Bank](https://zincbank.cydeo.io/login) and [ZincTM](https://zinctm.cydeo.io) apps, using Playwright, Cucumber.js, and TypeScript with the Page Object Model.

Each scenario is linked to a ZincTM test case by a `@ztmN` tag. There are 14 scenarios, and 12 of them run in CI.

## Stack

| Layer | Choice |
|-------|--------|
| Language | TypeScript (run on the fly with `ts-node`) |
| Browser automation | Playwright (`@playwright/test`) |
| BDD | Cucumber.js (Gherkin features + step definitions) |
| Design pattern | Page Object Model (`src/pages/`) |
| Config | `dotenv` + typed `src/config/config.ts` |
| Reports | Cucumber HTML + JSON, Allure (`allure-cucumberjs`) |
| CI | GitHub Actions (`.github/workflows/ci.yml`) |
| Test management | ZincTM (test cases and defects) |

## Test coverage

| Tag | Scenario | Notes |
|-----|----------|-------|
| `@smoke` | Login with valid credentials shows the dashboard | Zinc Bank |
| `@negative` | Login with invalid credentials shows an error | Zinc Bank |
| `@ztm1` | Transfer above available balance is rejected (INSUFFICIENT_FUNDS) | `@known-bug`, skipped in CI |
| `@ztm2` | Sign up with valid details creates a ready-to-use account | |
| `@ztm4` | Sign up with an already-registered email is rejected | |
| `@ztm7` | Account detail shows payment details | |
| `@ztm8` | Listed owned accounts are correct | |
| `@ztm9` | Dashboard "Move Money" shortcut opens the Move Money page | |
| `@ztm10` | Dashboard total balance equals the sum of all accounts | `@smoke` |
| `@ztm24` | Credit card shows on the dashboard | |
| `@ztm26` | Recent Activity shows the user's recent transactions | |
| `@ztm27` | Signed-in customer can open an additional savings account | |
| `@ztm29` | Signed-in customer cannot see another customer's account | Access control |
| `@smoke` | ZincTM login shows the dashboard | ZincTM, `@quarantined`, skipped in CI |

`@known-bug` marks a scenario that fails because of an open defect in the app. It stays in the suite but is excluded in CI until the defect is fixed.

`@quarantined` marks a scenario that cannot run reliably for a reason outside the test code. The ZincTM login page now shows a captcha, which automation cannot pass, so the ZincTM login scenario is excluded in CI for now.

## Project structure

```text
.github/workflows/ci.yml      # GitHub Actions: typecheck, smoke, full suite, reports
features/
  zincbank.feature            # Zinc Bank scenarios (Gherkin)
  zinctm.feature              # ZincTM scenarios
  step-definitions/
    zincbank.step.ts          # Zinc Bank step definitions
    zinctm.step.ts            # ZincTM step definitions
src/
  config/config.ts            # Typed config (URLs, browser, headless) from .env
  pages/                      # Page Objects: locators and actions, no assertions
  support/
    world.ts                  # Custom World shared by steps in a scenario
    hooks.ts                  # Before/After: start browser, screenshot on failure
    browser.ts                # Launch browser, new context per scenario, record video + trace
  utils/testData.ts           # Credentials read from env vars (fail fast if missing)
docs/metrics.md               # Test run measurements
cucumber.js                   # Cucumber config: TypeScript, steps, reporters
reports/                      # Cucumber HTML/JSON output (gitignored)
screenshots/                  # Failure screenshots (gitignored)
```

## Setup

Requirements: Node.js 22 and Git.

```bash
git clone https://github.com/Bahram-Br/zinc-bank-framework.git
cd zinc-bank-framework
npm ci
npx playwright install chromium
```

Create a `.env` file in the project root (it is gitignored, so never commit it):

```env
TEST_USERNAME=
TEST_PASSWORD=
ZINCTM_USERNAME=
ZINCTM_PASSWORD=
```

## Environment variables

| Variable | Required | Default / notes |
|----------|----------|-----------------|
| `TEST_USERNAME` / `TEST_PASSWORD` | Yes | Zinc Bank test account |
| `ZINCTM_USERNAME` / `ZINCTM_PASSWORD` | Yes, for `@zinctm` | ZincTM account |
| `BASE_URL` | No | `https://zincbank.cydeo.io/login` |
| `ZINCTM_BASE_URL` | No | `https://zinctm.cydeo.io` |
| `BROWSER` | No | `chromium` (`firefox` and `webkit` also supported) |
| `HEADLESS` | No | `true`; set `false` to watch the browser |
| `SCREENSHOT_DIR` | No | `screenshots` |

Credentials are read only when a scenario needs them. If one is missing, that scenario fails with a clear error instead of falling back to a hard-coded value. In CI the same variables come from GitHub Actions secrets.

## How to run

```bash
npm test                                   # all scenarios
npm run test:headed                        # visible browser (HEADLESS=false)
npm run test:chromium                      # force Chromium
npm run typecheck                          # TypeScript check only (tsc --noEmit)

npm run test:tag -- "@smoke"               # smoke scenarios
npm run test:tag -- "@ztm29"               # one scenario by ZincTM ID
npm run test:tag -- "not @known-bug and not @quarantined"   # same filter CI uses
```

Available tags: `@zincbank`, `@zinctm`, `@smoke`, `@positive`, `@negative`, `@known-bug`, `@quarantined`, and `@ztmN` for each ZincTM test case.

## CI

GitHub Actions runs `.github/workflows/ci.yml` on every push and pull request to `main`, and it can also be started by hand (`workflow_dispatch`).

1. Set up Node 22 (with npm cache) and run `npm ci`
2. Type-check with `npm run typecheck`
3. Install Chromium
4. **Smoke stage:** `@smoke and not @known-bug and not @quarantined` gives fast feedback first
5. **Full suite:** `not @known-bug and not @quarantined`
6. Generate the Allure report and upload the Cucumber and Allure reports as artifacts (kept 14 days), even when tests fail

Credentials come from GitHub Actions secrets (`TEST_USERNAME`, `TEST_PASSWORD`, `ZINCTM_USERNAME`, `ZINCTM_PASSWORD`). CI runs headless Chromium only.

## Reports and debugging

Every run writes:

- `reports/cucumber-report.html`: Cucumber HTML report (open in a browser)
- `reports/cucumber-report.json`: machine-readable results
- `allure-results/`: raw Allure results. To build the report, run `npx allure generate ./allure-results` and then open `allure-report/index.html`

When a scenario fails, the `After` hook also:

- takes a full-page screenshot, attaches it to the report, and saves it to `screenshots/`
- attaches the scenario's video (`.webm`) to the report
- saves a Playwright trace to `reports/traces/`. Open it with `npx playwright show-trace <file>.zip`

Passing scenarios keep no video or trace. Every scenario runs in its own fresh browser context, and the default step timeout is 30 seconds.

## Roadmap

- Add more ZincTM-traced scenarios (target: 18)
- Run the suite on Firefox and WebKit in CI
- Parallel runs and sharding to cut CI time
- Reuse login state (`storageState`) to skip repeated sign-ins
- Run tests in a Docker container (Playwright image)
- Upload failure traces from CI
