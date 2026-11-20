# SFBRN VPAT Report Generator and Amazon Bedrock

Source is `github.com/suriya911/sfbrn-vpat-report-generator` at commit `92cf302`, read on
2026-11-12. Paths are relative to that repo unless they start with `impact-matrix/`.

## Summary

The desktop app sends one prompt per VPAT to the Amazon Bedrock Converse API and files the
model's reply as the procurement verdict. Each reviewer's machine calls Bedrock directly with a
shared API key. The system has no server, queue, database or provisioned AWS resource. The only
cloud dependency is Bedrock model access in one AWS account. When the call fails, a rule in
`src/vpat_reviewer/domain/verdict.py` picks the verdict instead, and the summary panel names
which source decided.

## Request path

Everything up to the Converse call runs on the reviewer's machine.

| Step | Module | What happens |
|---|---|---|
| Parse | `parsing/` | pdfplumber, python-docx or plain text reading produces a `VPATDocument` with one row per WCAG and Section 508 criterion |
| Score | `domain/scoring.py` | `compliance_score` and `get_barriers` count rows against the grading policy in `settings.json` |
| Build record | `service._record_for_prompt` | `to_dict` serializes the review, minus the `assessment` key, so a re-run never reads its own earlier verdict |
| Render prompt | `ai/prompt.render` | The rubric `ai/data/risk_review_prompt.md` gets the record as indented JSON in place of `{{vpat_acr_content}}` |
| Call | `ai/bedrock.invoke` | One `converse` request to `bedrock-runtime` |
| Read reply | `ai/response.parse` | The reply text becomes a `RiskAssessment`, or the parse raises |
| Decide | `ui/gui/app.py::_generate` | A valid category becomes the verdict. Otherwise `classify_report` runs |
| File | `ui/gui/app.py` | The PDF lands in a folder named for the verdict |

`prompt.render` substitutes with `str.replace`, not `str.format`, because the rubric embeds its
output schema as literal JSON braces. A rubric without the placeholder raises
`AssessmentError`. Without that check the model would receive the rubric with no document in it
and still answer.

## The Converse call

`_converse` in `ai/bedrock.py` builds one request.

- **messages.** One user message holding the whole prompt, rubric and vendor JSON together.
  `invoke` accepts a `system` argument, but `BedrockAssessor` never passes one.
- **modelId.** `us.amazon.nova-2-lite-v1:0`, Amazon Nova 2 Lite through its US cross-region
  inference profile.
- **inferenceConfig.** `maxTokens` 4096 and `temperature` 0.2.
- **No tools, no structured output, no prompt caching.** The rubric asks for strict JSON in
  prose, and the parser enforces the schema after the fact.

The boto3 client targets `us-west-2` with a 10 second connect timeout, a 60 second read timeout
and three retries in standard mode. The code builds a new client for every call. A comment
explains the timeouts: without them a hung socket would park the GUI's worker thread at 58% with
no way to cancel.

The `us.` prefix is required. Converse rejects the bare catalog id `amazon.nova-2-lite-v1:0`
for on-demand throughput and asks for an inference profile instead. A cross-region profile lets
Bedrock serve the request from any US region the profile covers, not only `us-west-2`.

On the Cornerstone VPAT the eval measured 9,466 input tokens, 748 output tokens and 6.5 seconds
for Nova 2 Lite. Across five VPATs the estimated cost averaged $0.00066 per document.

## Credentials

`BedrockConfig._resolve_api_key` looks for a Bedrock API key (a bearer token) in this order.

1. Environment variable `AWS_BEARER_TOKEN_BEDROCK`.
2. Environment variable `VPAT_BEDROCK_API_KEY`.
3. The file named by `VPAT_BEDROCK_API_KEY_FILE`, else `bedrock_api_key.txt` beside
   `settings.json` (beside the exe in a frozen build).

With no key, `_client` opens a boto3 session on the named profile in `bedrock_profile`, and
with no profile it falls back to the default AWS credential chain. botocore reads the bearer
token only from the environment, so the context manager `_bearer_token` sets
`AWS_BEARER_TOKEN_BEDROCK` for the length of one call and restores the previous value after.

`settings.json` is tracked in git, and the frozen app writes it beside the exe. The settings
schema has no credential field, and `_resolve_api_key` takes no settings argument, so a key
someone types into `settings.json` by hand is never read. `.gitignore` excludes
`bedrock_api_key.txt` and `*.bedrock.key`.

The code calls the key file "the zero-config path for teammates". In practice the maintainer
copies one key file beside every reviewer's exe. AWS then records every reviewer's calls under
one identity, and removing one reviewer's access means rotating the key for all of them.

## Configuration

| Setting | Default | Environment override |
|---|---|---|
| `use_ai` | `true` | none |
| `bedrock_region` | `us-west-2` | `VPAT_BEDROCK_REGION` |
| `bedrock_model_id` | `us.amazon.nova-2-lite-v1:0` | `VPAT_BEDROCK_MODEL_ID` |
| `bedrock_profile` | empty | `VPAT_BEDROCK_PROFILE` |
| `bedrock_max_tokens` | 4096 | none |
| `bedrock_temperature` | 0.2 | none |

Defaults live in `IDENTITY_DEFAULTS` in `config/settings.py`. The model id also appears as
`DEFAULT_MODEL_ID` in `ai/bedrock.py`, because `config/` may not import `ai/`, and a test pins
the two values together.

## Reading the reply

`response.parse` looks for a JSON object in three places in turn, among them the whole reply, a
fenced code block and the span from the first `{` to the last `}`. It then validates every
field and raises on any failure. The module's rule is "reject, never repair".

- **category.** Must equal one of the five verdicts, ignoring case. A comment records the bug
  this replaced. A substring match read the reply "Not GTG" as Good to Go.
- **Not Assessed.** Rejected as input, because that value is the app's own marker for "no model
  judged this document".
- **confidence.** A number from 0 to 1. A value of 1.7 raises instead of clamping to 1.0, and a
  boolean `true` raises instead of counting as 1.0.
- **risk_level.** One of Low, Medium, High, Critical or Unknown.
- **needs_human_review.** A boolean, true when absent.
- **Keys the rubric does not define.** Dropped.

The five verdicts are defined once, in `CATEGORIES` in `domain/verdict.py`.

- Good to Go
- Minor Issue
- Needs Manual Review
- Need TAAP
- Deny

Token usage comes from the Converse envelope (`usage.inputTokens`, `usage.outputTokens`,
`metrics.latencyMs`) and never from the reply text. A missing usage block records `None`
rather than zeros, so the log never states a measurement nobody took.

## Fallback

`service.assess_result` never raises. A transport failure, an auth failure or an unreadable
reply records a `Not Assessed` assessment with the error text. The GUI then calls
`classify_report(score, impact_level, barriers, access, threshold)`, a seven-line rule over the
compliance score, the impact level, the barrier count and the reviewer's access-impact answer.
`_verdict_source` labels the result "Amazon Bedrock" or "Deterministic rules" in the summary
panel.

The `ai/bedrock.py` comments list one failure the fallback hides. A wrong model id makes every
Converse call fail, and every report then comes from the rule with only a status-line note. The
`--selftest` check does not catch a wrong id. The comment names one real review with
`verdict_source` equal to `ai` in the audit log as the proof the model answered.

Only the GUI calls Bedrock. The CLI never does and writes `verdict_source` as `offline`.
`service.review()` and `make_demo.py` stay offline because `assess_result` requires the caller
to pass an assessor and has no default.

## Local records

The app writes everything to `~/Downloads/VPAT Reviewer Files` on the reviewer's machine.

| Record | Contents |
|---|---|
| `AI Prompts/<product>_<timestamp>.txt` | The exact prompt sent, headed with the time and model id |
| `AI Responses/<product>_<timestamp>.json` | `assessment.to_dict()` plus region, including the raw reply, model id, error and token usage |
| `vpat_review_log.csv` | One row per review with the source file's SHA-256, score, barriers, verdict, `verdict_source`, model id, tokens and latency |
| A copy of the VPAT | The input file, renamed with the date |
| The report PDF | Filed under the folder for its verdict |

`audit/csv_log.py` prefixes any cell starting with `=`, `+`, `-` or `@` with an apostrophe,
because vendor product names reach the CSV and Excel would run a formula. `VPAT_AUDIT_LOG_PATH`
or the `audit_log_path` setting can move the log to a shared drive. Otherwise each machine keeps
its own log, and no central record of Bedrock use exists.

## Packaging, self-test and CI

`pyproject.toml` declares `boto3>=1.34`. The PyInstaller spec `vpat_reviewer.spec` collects
package submodules and data files, so botocore's service model for `bedrock-runtime` ships
inside the exe. The rubric ships as package data, since the frozen exe has no `docs/` folder.
`build_exe.bat` produces `dist/VPAT_Reviewer.exe`, and `installer.iss` wraps that exe in an Inno
Setup installer.

The self-test in `diagnostics.py` includes check `ai_adapter_ready`. That check builds a
`bedrock-runtime` client to prove botocore's data files are bundled. It makes no network call
and never checks a credential.

GitHub Actions (`.github/workflows/ci.yml`) runs on every push and pull request on Ubuntu with
Python 3.10, 3.11 and 3.12. Each job runs ruff, mypy and pytest with coverage.
`tests/ai/test_bedrock.py` covers the adapter. No CI job calls Bedrock, and no CI job builds the
exe.

## Model selection

`docs/model_eval/` holds the evidence behind the choice of Nova 2 Lite. On 2026-07-15 the
maintainer sent the same prompt through Converse to 67 models on the Cornerstone VPAT, then to
59 models across five VPATs (295 runs).

| Model | Avg quality | Matched consensus | Est. cost per doc |
|---|---:|---:|---:|
| Claude Sonnet 4.5 | 94.1 | 4 of 5 | $0.05883 |
| Kimi K2.5 | 89.5 | 4 of 5 | $0.00793 |
| Nova 2 Lite | 84.9 | 5 of 5 | $0.00066 |
| Claude Haiku 4.5 | 86.6 | 2 of 5 | $0.02378 |

The repo states its own limits on these numbers.

- The maintainer entered the prices by hand, because Bedrock has no pricing API.
- Consensus is the most common verdict among the models, not a hand-labelled answer.
- Quality is a score over JSON validity, depth and agreement, not a human read.
- The eval predates the current rubric.
- On a later five-document run against the current rubric, Nova was the most lenient of three
  models. It returned Minor Issue on Atrium and Canvas where Opus 4.6 returned Needs Manual
  Review.

The driver scripts for the eval are not in the repo.

## AWS footprint

A working install needs an AWS account with Bedrock available in `us-west-2`, model access to
Nova 2 Lite through the US inference profile, and either a Bedrock API key or an IAM identity
allowed to invoke that profile. The repo provisions none of these. It holds no IAM policy, no
infrastructure-as-code and no setup script for the account side, so whoever owns the AWS
account sets up access by hand.

## Gaps and inconsistencies

- **requirements.txt contradicts the app.** Its header reads "all processing is local; no API
  keys, no cloud", and it omits boto3. An install from that file has no boto3, so `_client`
  raises and every report falls back to the rule. The `pyproject.toml` description still reads
  "Offline, single-machine".
- **The eval README is stale.** It names `ai/review.py::build_prompt` and `parse_ai_reply`,
  which no longer exist. The functions now are `ai/prompt.render` and `ai/response.parse`. It
  also calls Claude Haiku 4.5 the current default.
- **Rubric and vendor text share one message.** No system prompt separates the instructions
  from the VPAT remarks. The rubric's instruction to treat remarks as data is the only defense
  against a remark that tries to steer the verdict. The parser's category check limits what
  such a remark could produce to one of the five verdicts.
- **The API enforces no output schema.** Converse supports tool use, which would force the
  JSON shape. The app relies on the parser rejecting a bad reply instead, and each rejection
  becomes a silent fallback to the rule.
- **One shared key.** See Credentials.
- **settings.json carries personal values.** The committed file sets `reviewer_name` to
  "Daniel Fontaine", `reviewer_title` to "Bad ASS!" and `org_contact` to `fontaine@sfsu.edu`.
  The file ships beside the exe, so these become the defaults on every install built from the
  repo.

## Comparison with impact-matrix/vpat-analysis

The two systems give the model opposite jobs. In the generator the model decides the verdict,
and code checks only that the reply is well formed. In `impact-matrix/vpat-analysis/`, Claude
extracts facts and code decides. Haiku transcribes the ACR rows, and Sonnet labels each remark
with the quote it rests on. Then `apply_rules.js` runs the report checks, and `acrLevel` in
`impact-matrix/review-matrix.js` sets the evidence level. The analyst confirms severity and
accepts or overrides each check. The vpat-analysis README gives the reason: "A wrong label
shows up next to its quote, where the analyst can see it. A wrong grade would not."

| | Report generator | impact-matrix/vpat-analysis |
|---|---|---|
| Provider | Amazon Bedrock Converse | Anthropic API direct |
| Models | Nova 2 Lite | Haiku 5.5 (parse), Sonnet 5.5 (label), Opus 5.5 (single-pass mode) |
| What the model returns | A verdict, risk level, confidence and reasons | Transcribed rows and quoted remark labels |
| What decides the outcome | The model, or `classify_report` on failure | `apply_rules.js` and `acrLevel` |
| Outcome vocabulary | Five verdicts | The matrix final decisions and routes |
| Document reading | Local pdfplumber, text JSON sent to the model | PDF pages sent to Claude, checked against the text layer |
| Output schema | Requested in prose, validated after | Enforced by structured outputs |
| Credential | Bedrock API key or AWS profile | `ANTHROPIC_API_KEY`, `ant auth login`, or `impact-matrix/.claude-env` |
| Cost per document | About $0.0007 | $0.05 to $0.20 in two-pass mode |
