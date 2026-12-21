# Assets

## Logo

The logo is a `1590 × 760` SVG with the same 12 paths in both variants; only the
colours change, so the letterforms stay identical.

| File | Background | Wordmark | Tagline | Used for |
| --- | --- | --- | --- | --- |
| `logo.svg` | `#FAFAFA` | `#0E7FB8` | `#333333` | Light backgrounds (default) |
| `logo-dark.svg` | `#0D1117` | `#3BA9E0` | `#E6EDF3` | Dark backgrounds (`prefers-color-scheme: dark`) |

Contrast of the wordmark against its background is about 4.2:1 in the light
variant and 7.1:1 in the dark variant; the tagline is above 12:1 in both.

`README.md` picks the variant with a `<picture>` element:

```html
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
  <img src="assets/logo.svg" alt="LeaVenTex — an open-source Lean 4 to LaTeX converter" width="820">
</picture>
```

To regenerate the dark variant from `logo.svg`, replace the three colours above
and leave everything else untouched:

```sh
sed -e 's/#FAFAFA/#0D1117/g' -e 's/#333333/#E6EDF3/g' -e 's/#0E7FB8/#3BA9E0/g' \
  assets/logo.svg > assets/logo-dark.svg
```

Keep the two files in sync when the logo is redrawn.
