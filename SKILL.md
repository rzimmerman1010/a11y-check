---
name: a11y-check
description: Run an accessibility / ADA / WCAG compliance check against a live URL or local HTML file and produce a plain-language findings report. Use whenever the user asks for an "accessibility audit", "ADA compliance check", "WCAG check", "a11y scan", wants to know if their site is accessible, is preparing for an accessibility lawsuit/complaint response, or asks "is my site ADA compliant". Also trigger on requests to check color contrast, alt text, keyboard navigation, screen reader support, or form labeling at a page level. Requires Node.js (npx) and internet access if the target is a live URL.
---

# Accessibility / ADA / WCAG Compliance Check

Runs [pa11y](https://github.com/pa11y/pa11y) — a maintained, widely-used automated
accessibility engine built on HTML CodeSniffer — against a URL or local HTML file,
then translates the raw output into a findings report a non-specialist can act on.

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
   Default standard is `WCAG2AA`. Note what this default does and doesn't
   rest on legally:
   - For **state/local government sites**, DOJ's April 2024 Title II rule
     makes WCAG 2.1 AA a binding technical standard (50 success criteria).
   - For **everyone else** (private businesses under Title III — most users
     of this skill), DOJ has no regulation specifying a technical standard.
     Its own general guidance says WCAG is "helpful guidance," not a legal
     requirement — businesses have flexibility in *how* they meet the ADA's
     nondiscrimination/effective-communication mandate. WCAG 2.1 AA is still
     the right default here because it's the de facto standard courts and
     settlements reference, just don't frame it as "the law requires this."
   Only use `WCAG2AAA` if the user explicitly asks for the stricter level.

   One more version note: W3C's current standard is actually **WCAG 2.2**
   (2.1 was superseded in 2023) and W3C recommends targeting the latest.
   This skill still defaults to `WCAG2AA` (2.1) on purpose — it's what
   pa11y's engine actually supports checking against (2.2 support is an
   open item upstream), and it matches DOJ's binding standard where one
   applies. If the user specifically needs 2.2-only success criteria
   checked, tell them this tool won't catch those and they'll need a
   newer engine or manual review for that subset.

3. **Parse the JSON output.** Each issue has `type` (`error` | `warning` |
   `notice`), `code` (WCAG success criterion, e.g.
   `WCAG2AA.Principle1.Guideline1_1.1_1_1.H37`), `message`, `context` (the
   offending HTML snippet), and `selector`.

4. **Write the report** using this structure:

   ```markdown
   # Accessibility Report — <target>
   Standard: WCAG 2.1 AA · Automated scan via pa11y

   ## Summary
   - X errors, Y warnings, Z notices

   ## Errors (fix these — likely WCAG violations)
   For each: what's wrong, the element (`selector` + trimmed `context`), why it
   matters for real users (e.g. "screen reader users can't tell this button's
   purpose"), and the concrete fix.

   ## Warnings / Notices
   Brief list — lower priority, often needs human judgment (pa11y flags these
   for review rather than asserting a violation).

   ## What this scan does NOT cover
   Independent studies put automated coverage at roughly 30-57% of WCAG
   issues depending on the tool and page (Deque's 2,000-audit study found
   57%, but that's skewed by color contrast which automation nails almost
   perfectly; a UK Government Digital Service test of 13 tools against one
   page with 142 known barriers found the best tool caught 40%, axe caught
   29% — see Sources below). Meaningful reading order, whether alt text is
   actually *accurate*, and real assistive-tech usability all need manual
   review. This report is a strong first pass, not a legal compliance
   certification.
   ```

5. **Never claim "ADA compliant" as a certification.** ADA compliance is a
   legal determination, not a tool output. Report findings and severity;
   if the user asks "are we compliant", say what the scan found and that a
   clean automated scan reduces risk but isn't a legal guarantee — suggest a
   manual audit or accessibility professional for anything litigation-adjacent.
   DOJ's own guidance backs this up directly: "Automated accessibility
   checkers and overlays... can be helpful tools, but... need to be used
   carefully. A 'clean' report does not necessarily mean everything is
   accessible." (ada.gov/resources/web-guidance/)

## Notes

- If `npx` isn't available, tell the user to install Node.js — this is the
  only dependency.
- If the target requires login/auth, pa11y can't reach protected content;
  say so rather than reporting a false "no issues found".
- For a whole site rather than one page, tell the user pa11y also ships
  `pa11y-ci` for multi-URL sweeps — out of scope for this single-page skill,
  but worth mentioning if they ask.
- If the target is a **federal agency** site, the relevant standard is
  **Section 508** (Rehabilitation Act), a separate track from ADA Title
  II/III. Section 508's own technical standard (the 2017 Refresh) is
  **WCAG 2.0 Level A/AA**, not 2.1 — if the user specifically wants a
  Section 508 check, run `WCAG2AA` anyway (2.0's criteria are a subset of
  2.1's, so a 2.1 AA pass covers 2.0 AA) but note the version distinction
  rather than claiming a 2.1-flavored scan *is* a 508 check. GSA's guidance
  also stresses combining automated and manual testing, not automated alone.

## Sources

- [WCAG 2.1 — W3C official spec](https://www.w3.org/TR/WCAG21/)
- [WCAG standards/guidelines overview — W3C](https://www.w3.org/WAI/standards-guidelines/wcag/) — confirms 2.2 is now the latest version (2.1 no longer current), full backward compatibility between versions
- [DOJ ADA Title II web accessibility rule fact sheet](https://www.ada.gov/resources/2024-03-08-web-rule/) — adopts WCAG 2.1 AA as a binding standard, but only for state/local government sites
- [Federal Register: DOJ final rule text](https://www.federalregister.gov/documents/2024/04/24/2024-07758/nondiscrimination-on-the-basis-of-disability-accessibility-of-web-information-and-services-of-state)
- [DOJ general web accessibility guidance](https://www.ada.gov/resources/web-guidance/) — applies to everyone else (Title II/III broadly); no mandated technical standard, WCAG framed as "helpful guidance," and explicit warning that a clean automated-checker report doesn't mean a site is accessible
- [pa11y](https://github.com/pa11y/pa11y) / [HTML CodeSniffer](https://github.com/squizlabs/HTML_CodeSniffer) — the engine and ruleset this skill runs
- [Deque Automated Accessibility Coverage Report](https://www.deque.com/automated-accessibility-coverage-report/) — 57% coverage figure, skewed by color contrast
- Coverage figures also referenced from a UK Government Digital Service comparison of 13 automated checkers against a page with 142 known barriers (best tool 40%, axe 29%)
- [digital.gov accessibility guidance](https://digital.gov/topics/accessibility/) (GSA) — Section 508 for federal agencies; explicitly recommends automated + manual testing together
- [U.S. Access Board — Section 508 ICT standards](https://www.access-board.gov/ict/) — Section 508's own technical standard is WCAG 2.0 A/AA, not 2.1
- [HTML_CodeSniffer WCAG 2.1 support discussion](https://github.com/squizlabs/HTML_CodeSniffer/issues/214) — coverage of criteria new to 2.1 (beyond what carried over from 2.0) is not fully confirmed
