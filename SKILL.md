---
name: a11y-check
description: Run an accessibility / ADA / WCAG compliance check against a live URL or local HTML file and produce a plain-language findings report. Use whenever the user asks for an "accessibility audit", "ADA compliance check", "WCAG check", "a11y scan", wants to know if their site is accessible, or asks "is my site accessible". Also trigger on requests to check color contrast, alt text, keyboard navigation, screen reader support, or form labeling at a page level. Requires Node.js 22.13+ or 24+ (npx) and internet access if the target is a live URL.
---

# Accessibility / ADA / WCAG Compliance Check

Runs [pa11y](https://github.com/pa11y/pa11y) — a maintained, widely-used automated
accessibility engine built on HTML CodeSniffer — against a URL or local HTML file
(running both its HTML CodeSniffer and axe runners), then translates the raw output into a findings report a non-specialist can act on.

Do not hand-write accessibility rules. pa11y's engine, HTML CodeSniffer,
originated as a WCAG 2.0 checker and reliably covers the criteria that
carried over unchanged into WCAG 2.1 (alt text, labeling, contrast,
language attributes, etc. — most of what you'll see flagged). Its coverage
of criteria *newly added* in 2.1 (reflow, orientation, input purpose, and
similar) is partial and automatable-checks-only — many WCAG success
criteria of any version simply can't be verified by a script and need a
human. Your job is to run the tool and explain the results honestly,
including what it can't see, not to re-derive WCAG rules by hand.

## Steps

1. **Get the target.** Ask for a URL (e.g. `https://example.com/pricing`) or a
   local HTML file path if the user hasn't given one.

2. **Run the audit.**
   ```
   scripts/audit.sh <url-or-file> [WCAG2A|WCAG2AA|WCAG2AAA]
   ```
   The path is relative to this skill's folder, not the user's project.
   Default standard is `WCAG2AA` (WCAG 2.1 AA). Use `WCAG2AAA` only if the user
   asks. WCAG 2.2-only criteria are not checked; say so if the user needs them.
   Do not tell the user what the law requires of them. If they ask, point them
   to https://www.ada.gov/resources/web-guidance/ and to a lawyer.

   Exit codes: `0` = no issues, `2` = issues found (normal, not a crash),
   `1` = the scan could not run (report the error, not "no issues").

3. **Parse the JSON output.** Each issue has `type` (`error` | `warning` |
   `notice`), `runner` (`htmlcs` | `axe`), `code` (htmlcs: WCAG criterion, e.g.
   `WCAG2AA.Principle1.Guideline1_1.1_1_1.H37`; axe: rule id, e.g. `image-alt`), `message`, `context` (the
   offending HTML snippet), `selector`, and `runnerExtras`.

   **`runnerExtras.needsFurtherReview: true` means unproven**, even when `type`
   is `error` (common for text over images, gradients or transparency). Do not
   count these as errors. Report them under "Needs a human check". The one
   exception: if the other runner reports the same element and problem as an
   `error` with a measured result, it is a confirmed error.
   Each item is counted in one bucket only: a warning about an element and
   problem already under "Needs a human check" is not counted again. The
   summary gives one warnings total, including best-practice ones.

   Both runners often report the same defect. Merge issues that share an
   element and a problem **before** counting, so totals are not inflated.
   Counting rules:
   - Count affected elements, not problem types.
   - A link with an unnamed image is one error (the link), even though the
     `img` is reported separately.
   - If one runner says error and the other warning, count one error.
   - Mouse-over and mouse-out findings on one element are one warning.
   - A different problem on the same element counts separately; never fold a
     warning into an unrelated error.
   - Anything you noticed that the scan did not report goes under a separate
     "Not from the scan" label and is never counted.
   - In the report, group identical problems and show example selectors.
   axe `best-practice` rules are not WCAG failures; list them as warnings.
   Notices are not requested. `WCAG2AAA` affects only the htmlcs runner.

4. **Write the report** using this structure:

   ```markdown
   # Accessibility Report — <target>
   Standard: WCAG 2.1 AA · Automated scan via pa11y
   **Automated first pass. Not legal advice or a compliance certification.**

   ## Summary
   - X errors, Y warnings, Z need a human check (after merging duplicates)

   ## Errors (fix these — likely WCAG violations)
   For each: what's wrong, the element (`selector` + trimmed `context`), why it
   matters for real users (e.g. "screen reader users can't tell this button's
   purpose"), and the concrete fix.

   ## Needs a human check
   Items the scanner could not measure. Say how to check each (for contrast:
   a color picker on the worst spot behind the text). Not confirmed failures.

   ## Warnings
   Brief list — lower priority, often needs human judgment (pa11y flags these
   for review rather than asserting a violation).

   ## What this scan does NOT cover
   Independent studies put automated coverage at roughly 30-57% of WCAG
   issues depending on the tool and page (Deque's 2,000-audit study found
   57%, but that's skewed by color contrast which automation nails almost
   perfectly; a UK Government Digital Service test of 13 tools against one
   page with 142 known barriers found the best tool caught 40%, axe caught
   29% and HTML CodeSniffer 20% — see Sources below). Meaningful reading order, whether alt text is
   actually *accurate*, and real assistive-tech usability all need manual
   review. This report is a strong first pass, not a legal compliance
   certification.
   ```

5. **Never claim a site is "ADA compliant" or legally safe.** Report findings
   and severity. A clean automated scan does not mean a page is accessible;
   suggest a manual audit by an accessibility professional.

## Notes

- If `npx` isn't available, tell the user to install Node.js — this is the
  only dependency.
- If the target requires login/auth, pa11y can't reach protected content;
  say so rather than reporting a false "no issues found".
- For a whole site rather than one page, tell the user pa11y also ships
  `pa11y-ci` for multi-URL sweeps — out of scope for this single-page skill,
  but worth mentioning if they ask.

## Sources

- [WCAG 2.1](https://www.w3.org/TR/WCAG21/)
- [DOJ web accessibility guidance](https://www.ada.gov/resources/web-guidance/)
- [pa11y](https://github.com/pa11y/pa11y)
- [UK Government Digital Service tool audit](https://alphagov.github.io/accessibility-tool-audit/)
- [Deque coverage report](https://www.deque.com/automated-accessibility-coverage-report/)
