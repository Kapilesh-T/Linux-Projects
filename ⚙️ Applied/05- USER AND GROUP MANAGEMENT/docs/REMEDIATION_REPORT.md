# Project 05 — Remediation and security audit

## Verdict

Ready for learner review and a publication branch, **not unconditionally release-ready**. The final code passed the executed regression and isolated lifecycle checks. No known critical or high-priority implementation defect remains in the tested scope. This is not a vulnerability-free certification. ShellCheck, hosted GitHub Actions, full Ubuntu/Kali testing, and learner assessment remain gates. No commit, push, PR or GitHub profile modification was made.

## Baseline and implementation

The previously reviewed project was copied to `/tmp/linux05-baseline` before edits. The original reviewed archive was left intact. The remediation retains the original command names, Bash implementation, dry-run behavior, MIT license and author attribution. No fabricated commits, author metadata, release dates or claims of independent human development were added.

| Finding | Remediation | Evidence |
| --- | --- | --- |
| Dense handlers, SC2015 around earlier lines 71/83 | Expanded main dispatch, explicit numeric policy checks and command failure branches | Source inspection; syntax and regression pass; ShellCheck rerun blocked |
| Incorrect local/nonlocal errors | Count selected rows, handle file I/O separately, distinguish missing NSS key vs local absence vs duplicate vs malformed vs mismatch | Fixture assertions and command tests |
| IDs accepted with unsafe arithmetic forms | Canonical decimal bounds 0–4294967294, positive minimum, reject malformed settings; selected IDs validated before arithmetic | Malformed, out-of-range and alias tests |
| Duplicate IDs hidden in NSS/local data | Compare keyed numeric lookup with local row; count selected ID in both local and enumerable NSS records | Duplicate UID/GID and hidden local aliases |
| Removal accepted for nonexistent memberships | Validate user and group, refuse primary target, compare exact local member token; reject nonmember and duplicate adds | Regression and real lifecycle |
| Ambiguous name policy | 5–31 ASCII chars; trailing hyphen no longer accepted | Boundary and invalid-input tests |
| Implicit side effects | Refuse cross-database name collision and userdel with same-name group or visible local supplementary memberships; check local and NSS primary GID usage before groupdel; request empty supplementary groups on useradd | Regression and isolated lifecycle; config-dependent side effects remain |
| Mocked parser tests | Real parser/ID functions exercised against fixture files and temporary copies; mock only NSS/commands | 89 checks per privilege context |
| Unverified real lifecycle | Added explicit disposable-only test; ran real shadow tools in synthetic Debian chroot with separate namespaces | 20 checks passed; outer six account files unchanged |
| Unpinned CI | Pin checkout SHA, read-only permissions, no persisted token, timeouts, syntax/lint/unit plus Debian/Ubuntu/Kali container jobs | Checkout SHA verified via GitHub commit lookup; workflow not run |
| Documentation/attribution | Consolidated prior review, current results, limitations and learning guide; preserve AI disclosure | File-by-file review |

## File-by-file changes

| Path | Change |
| --- | --- |
| `bin/usergroup.sh` | Existing utility refactored, error handling and membership/deletion guards hardened; fixed paths, input and root checks retained. |
| `tests/test.sh` | Preserved original behavioral tests, adjusted changed expectations, added real fixture parser cases, boundary and fail-closed tests. |
| `tests/fixtures/passwd`, `group`, `login.defs` | New synthetic records, no real account data or secrets. |
| `tests/integration.sh` | New disposable-only real lifecycle check, refuses unacknowledged or non-root runs; leaves failed environments for disposal rather than blind cleanup. |
| `.github/workflows/ci.yml` | Standalone CI definition; root-level relocation/adaptation required in portfolio repository. |
| `README.md` | Updated actual command syntax, name policy, usage, compatibility evidence, test steps, scope, license and disclosure. |
| `SECURITY.md` | Threat model, safeguards, residual risks and reporting setup. |
| `CHANGELOG.md` | Consolidated previous review findings, plus this remediation; unreleased. |
| `LEARNING_GUIDE.md` | Beginner/Tanglish function walkthrough, language and Linux concepts, exercises, 20 interview questions. |
| `docs/TEST_RESULTS.md` | Sanitized execution evidence and compatibility matrix. |
| `docs/REMEDIATION_REPORT.md` | This audit, scorecard and publication checklist. |
| `LICENSE`, `.gitignore` | Preserved unchanged. |
| `REVIEW.md`, `test-results.txt` | Superseded by current reports and changelog; originals retained in baseline. |

## Post-remediation security audit

| Risk | Control / result | Residual risk |
| --- | --- | --- |
| Command injection / option injection | ASCII lab-name pattern, exact arg count, quoted `"$@"`, no eval, fixed PATH; invalid input tests passed | Trusted Bash/startup environment and tools required; not a sandbox for hostile root |
| Unintentional mutation | Dry-run default, explicit `--apply` first and root; both group/user dry-run absence checked | Operator can still target an existing lab-like identity; flag is not authorization beyond root |
| System account modification | ID minima and nonzero UID/GID; noninteractive user shell; valid lab primary group | Existing privileged lab-named identities possible; prefix not proof of ownership |
| Ambiguous local or remote identities | Match canonical local records with NSS, numeric and name lookups, duplicate counts | NSS incomplete enumeration/provider failure and races remain; not global proof |
| Group membership / accidental deletion | Exact supplementary membership, primary guard, same-name guard, local primary usage and member checks | gshadow administrator fields, remote effective access and hidden configuration not fully inspected |
| Account creation | Lock marker, nologin, no created home, no private group, empty requested supplementary memberships | Password lock is not all authentication disabled; default hooks, spool and other state may differ |
| Race conditions | Re-read relevant records, fail on detected inconsistencies, use shadow tools instead of direct writes | No atomic check-and-mutate, no global lock/transaction; script-private lock would not serialize outside actors. Use single-operator isolated lab. |
| Rollback / data ownership | No `userdel -r`, no automatic blind cleanup; snapshot recommended | Partial command failure, orphaned files, subordinate ID changes, account hooks possible |
| Sensitive data | No shadow queries in normal CLI; test checks synthetic shadow boolean without printing record | Real system user lists are potentially sensitive; sanitize before sharing |
| Supply chain | Checkout action pinned to immutable SHA, checkout credentials not persisted; CI read-only permissions | Container image tags and distro packages are mutable; pin image digests if reproducible CI is later required. CI and ShellCheck not executed here. |

No known critical/high defects were found after the final executed checks in the stated trust model. Residual risks are real and not waived for production use. This is not a full system security audit or proof of all possible behavior.

## Before-and-after engineering scorecard

Scores are reviewer judgments, not benchmark measurements or hiring probabilities. Baselines supplied by the user are retained. Confidence refers to strength of evidence for the final assessment, not certainty about authorship.

| Category | Original | Final | Difference | Evidence and remaining deduction | Confidence |
| --- | ---: | ---: | ---: | --- | --- |
| Code quality | 78 | 88 | +10 | Explicit checks and clear argument handling; ShellCheck unavailable | Medium |
| Readability | 62 | 88 | +26 | Expanded handlers, clear names, targeted comments; parser/NSS logic remains nontrivial | Medium-high |
| Maintainability | 66 | 87 | +21 | Small single-script architecture, fixtures, changelog; several coupled checks remain | Medium |
| Functional correctness | 80 | 93 | +13 | 178 regression checks + 20 lifecycle checks; full distro/NSS/config coverage absent | High for tested scope |
| Security | 82 | 88 | +6 | Fail-closed checks, name/ID/membership guards, locked creation; TOCTOU/NSS/ownership limitations and lint gap | Medium |
| Documentation | 85 | 94 | +9 | Actual syntax, explicit limits, reproducible commands, honest disclosure; independent documentation usability review pending | Medium-high |
| Architecture | 72 | 86 | +14 | Simple CLI and test separation; no transactions, deliberate educational scope | Medium |
| Testing | 70 | 89 | +19 | Real parser fixtures, two privilege contexts, isolated mutation; missing static and multi-distro execution, not full coverage | High for recorded checks |
| Originality | 45 | 45 | 0 | Improved task-specific implementation, but independent learner contributions not demonstrated | Low |
| Developer understanding | Not measurable | Not measured | N/A | Exercises/interview assessment required | N/A |
| GitHub readiness | 60 | 84 | +24 | Pin/CI/docs ready; hosted checks and integration with existing repo pending | Medium |
| Recruiter confidence | 55 | 72 | +17 | Stronger evidence, scope and transparent project explanation; learner ownership not assessed | Low-medium |
| AI-pattern resemblance | 45 | 38 | -7 | Less generic docs and clearer code; still AI-assisted, subjective style heuristic only | Low |

Targets of 90+ are not automatically awarded. No numerical score is a probability of AI authorship. The lower resemblance estimate is a subjective style observation, not an evasion goal or evidence of human authorship. Recruiter confidence is illustrative, not a prediction of hiring decisions.

## Authenticity and independent ownership

The revised project avoids generic marketing language and enterprise abstractions, keeps the core command wrapper small, and explains nontrivial parsing and testing in a separate guide. The existing AI-assisted development disclosure is retained. The learner must independently review, run, modify and explain the project. Do not claim independent authorship or understanding before that work.

## Publication checklist

- [ ] Read and explain `bin/usergroup.sh`, complete independent exercises and answer the 20 questions.
- [ ] Run `bash -n`, `shellcheck -x bin/*.sh tests/*.sh` and regression tests on a supported disposable Linux environment; fix and retest actual lint findings.
- [ ] Run disposable integration tests on Kali/Ubuntu, record actual versions and outcomes; keep untested environments marked unverified.
- [ ] Inspect the ZIP and verify SHA-256; no personal data or credentials.
- [ ] Confirm destination `Kapilesh-T/Linux-Projects`, proposed `⚙️ Applied/05- USER AND GROUP MANAGEMENT` path and existing naming convention.
- [ ] Create a normal review branch/PR only after explicit approval; preserve existing projects and CI. Adapt workflow to repository root and project working directory, including Docker mount path. Do not overwrite existing workflow.
- [ ] Review actual diff, update README index and planned-project list, preserve AI disclosure and license.
- [ ] Enable private vulnerability reporting or configure a genuine private channel.
- [ ] Observe actual hosted CI results and fix failures before merge; do not claim unexecuted CI passed.
- [ ] After merge only, update profile README accurately and record verified completion.

## Final publication recommendation

Conditional approval for review branch after learner review; do not mark fully verified or merge until the remaining lint/CI gates are satisfied. No GitHub changes were authorized by this task.

## References checked

- Debian shadow tools: https://manpages.debian.org/trixie/passwd/useradd.8.en.html (flags and policy behavior); local installed tool help was inspected for useradd, userdel, groupadd, gpasswd.
- GitHub checkout immutable commit: https://github.com/actions/checkout/commit/11bd71901bbe5b1630ceea73d27597364c9af683 (verified commit via GitHub connector; v4.2.2 reference corroborated by public workflow examples). No remote execution performed.

## Repository packaging follow-up

The standalone CI definition was relocated to `.github/workflows/usergroup-ci.yml` at the repository root. Its shell steps use the Project 05 directory as their working directory. The existing root `bash-ci.yml` is not included or replaced. The historical scorecard remains an assessment from the earlier remediation, not a new CI result.

## Publication follow-up — 8 December 2026

The preceding report describes the original local remediation, including the then-unexecuted hosted checks. The source was subsequently integrated on a review branch. The hosted workflow identified three test lint findings, which were corrected without weakening assertions. [Successful CI](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/48011398016) confirms ShellCheck, 89 unprivileged regression checks and 89 regression plus 20 lifecycle checks in each Debian 13, Ubuntu 24.04 and Kali rolling container. This supersedes the earlier hosted-verification blockers, but not the remaining security limitations or unmeasured learner understanding. No claim of perfect security or independent authorship is made.
