# a11y-check

A Claude Code skill that scans a web page for accessibility (WCAG 2.1 AA)
problems and explains them in plain language: what is broken, who it affects,
and how to fix it. It runs [pa11y](https://github.com/pa11y/pa11y) with both
the HTML CodeSniffer and axe runners.

## Example report

From a real scan of W3C's deliberately inaccessible
[demo page](https://www.w3.org/WAI/demos/bad/before/home.html), shortened:

> # Accessibility Report — W3C "Before" demo home page
> Standard: WCAG 2.1 AA · Automated scan via pa11y
> **Automated first pass. Not legal advice or a compliance certification.**
>
> ## Summary
> 40 errors, 79 warnings, 2 need a human check (after merging duplicates)
>
> ## Errors
> | Count | Problem | Who it affects | Fix |
> |---|---|---|---|
> | 29 | Images have no `alt` attribute | Screen reader users miss the content | Describe each image; use `alt=""` for decoration |
> | 7 | Image links have no name, e.g. `#home > a` | Screen reader users cannot tell where a link goes | Give the image `alt` text naming the destination |
> | 2 | Text contrast too low, e.g. `<b>Free Penguins</b>` | Low-vision users cannot read it | Darken the text or lighten the background |
> | 1 | `<select>` has no label | Screen reader users do not know what they are choosing | Add a `<label>` |
> | 1 | `<html>` has no `lang` | Screen readers may use the wrong pronunciation | `<html lang="en">` |
>
> ## Needs a human check
> 2 menu links sit on a background image, so contrast could not be measured.
>
> ## What this scan does NOT cover
> Reading order, whether alt text is accurate, and real assistive-technology
> use all need a human.

## Install

```bash
git clone https://github.com/rzimmerman1010/a11y-check.git ~/.claude/skills/a11y-check
```

Requires Node.js 22.13+ or 24+ (for `npx`).

## Use

Ask Claude:

> Run an accessibility check on https://example.com

> Check this HTML file for WCAG problems.

## Limitations

- **Not a compliance certificate.** Automated tools catch only part of WCAG
  issues. In a [UK government test](https://alphagov.github.io/accessibility-tool-audit/)
  of 13 tools, the best found 40% of known barriers.
- **One page at a time**, and no pages behind a login.
- **WCAG 2.2** criteria are not checked.
- **Not legal advice.** Which rules apply to you is a question for a lawyer.

## License

MIT
