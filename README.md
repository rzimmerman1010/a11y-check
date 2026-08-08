# a11y-check

A Claude Code skill that runs an accessibility / ADA / WCAG 2.1 AA compliance
check against a URL or local HTML file and turns the results into a
plain-language findings report.

It's a thin wrapper around [pa11y](https://github.com/pa11y/pa11y) (HTML
CodeSniffer under the hood) — it doesn't reimplement WCAG rules, it just runs
a trusted, actively maintained engine and explains what it finds.

## Install

Copy this folder into your Claude Code skills directory, e.g.:

```bash
cp -r a11y-check ~/.claude/skills/a11y-check
```

Requires Node.js (for `npx`) — no other setup.

## Use

Ask Claude something like:

> Run an ADA compliance check on https://example.com

> Is my site's checkout page WCAG AA accessible? Here's the HTML file.

Claude will run `scripts/audit.sh`, parse the results, and hand back a report
with errors (likely violations), warnings/notices needing human review, and
what the scan doesn't cover.

## Limitations

Automated accessibility scanning catches somewhere between 30-57% of WCAG
issues depending on the tool and page — see [Deque's coverage
study](https://www.deque.com/automated-accessibility-coverage-report/) (57%,
skewed heavily by color contrast) versus a [UK Government Digital
Service comparison](https://www.gov.uk/government/organisations/government-digital-service)
of 13 tools against a page with 142 known barriers (best tool: 40%). A clean
scan is a good sign, not a legal compliance certification — things like
accurate alt text, logical reading order, and real assistive-tech usability
need manual review.

The default standard, WCAG 2.1 AA, is a legally binding technical standard
only for state/local government sites, under
[DOJ's April 2024 Title II rule](https://www.ada.gov/resources/2024-03-08-web-rule/).
For everyone else, DOJ has no regulation naming a specific standard —
its [general web guidance](https://www.ada.gov/resources/web-guidance/) calls
WCAG "helpful guidance," not a legal requirement, and warns directly:
*"Automated accessibility checkers and overlays... can be helpful tools, but...
need to be used carefully. A 'clean' report does not necessarily mean
everything is accessible."* WCAG 2.1 AA is still the sane default (it's what
courts and settlements reference in practice) — just don't oversell a clean
scan as a compliance guarantee.

## Sources

- [WCAG 2.1 — W3C](https://www.w3.org/TR/WCAG21/)
- [WCAG standards/guidelines overview — W3C](https://www.w3.org/WAI/standards-guidelines/wcag/) — WCAG 2.2 is now the latest version; this tool targets 2.1 because that's what its engine supports and what DOJ's binding rule references
- [DOJ ADA Title II web accessibility rule](https://www.ada.gov/resources/2024-03-08-web-rule/) — binding standard for state/local government sites
- [DOJ general web accessibility guidance](https://www.ada.gov/resources/web-guidance/) — applies to private businesses; no mandated standard
- [pa11y](https://github.com/pa11y/pa11y) / [HTML CodeSniffer](https://github.com/squizlabs/HTML_CodeSniffer)
- [Deque Automated Accessibility Coverage Report](https://www.deque.com/automated-accessibility-coverage-report/)
- [digital.gov accessibility guidance](https://digital.gov/topics/accessibility/) (GSA) — Section 508 for federal agencies; recommends automated + manual testing together
- [U.S. Access Board — Section 508 ICT standards](https://www.access-board.gov/ict/) — Section 508's own technical standard is WCAG 2.0 A/AA, not 2.1
- [HTML_CodeSniffer WCAG 2.1 support discussion](https://github.com/squizlabs/HTML_CodeSniffer/issues/214) — coverage of criteria new to 2.1 (beyond what carried over from 2.0) is not fully confirmed

## License

MIT
