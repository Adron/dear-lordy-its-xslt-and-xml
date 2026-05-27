# XSLT Example — Book Catalog

This repo is a self-contained introduction to XSLT 1.0. It contains a small XML data file and an XSL stylesheet that transforms it into a styled HTML page. Running the transform is a single command — no build tool or runtime dependency beyond `xsltproc`, which ships with macOS and most Linux distributions.

## What is XSLT?

XSLT (Extensible Stylesheet Language Transformations) is a declarative language for transforming XML documents into other formats — HTML, plain text, or different XML shapes. A stylesheet describes *templates* that match nodes in the source tree; the XSLT processor walks the tree and fires the matching templates to build the output.

The two main XSLT versions are:

- **XSLT 1.0** (1999, W3C) — universally supported, used here. Processor: `xsltproc`.
- **XSLT 2.0/3.0** — far more powerful (grouping, sequences, functions) but requires a heavier processor such as Saxon.

## Files

```
books.xml      Source XML data
books.xsl      XSLT 1.0 stylesheet
output.html    Generated HTML (produced by running the transform)
```

### books.xml — source data

The XML document is a `<catalog>` of `<book>` elements. Each book carries:

| Node | Kind | Description |
|---|---|---|
| `id` | attribute | Unique identifier (`b1`, `b2`, …) |
| `available` | attribute | `"true"` or `"false"` — stock status |
| `<title>` | element | Book title |
| `<author>` | element (repeating) | One element per author; a book can have multiple |
| `<year>` | element | Publication year |
| `<price currency="USD">` | element + attribute | Price with a currency code attribute |
| `<genre>` | element | Subject category |
| `<description>` | element | Short synopsis |

The processing instruction on line 2 (`<?xml-stylesheet …?>`) lets a browser apply the stylesheet directly when the XML file is opened — no command needed.

```xml
<?xml-stylesheet type="text/xsl" href="books.xsl"?>
```

### books.xsl — the stylesheet

The stylesheet is an XSLT 1.0 document. It contains two templates and demonstrates the core features of the language.

#### Root template — `match="/"`

Matches the document root and builds the full HTML page skeleton: `<html>`, `<head>`, embedded CSS, and `<body>`. Before delegating to individual book templates it outputs a summary line using the XPath `count()` function:

```xml
<xsl:value-of select="count(catalog/book)"/> books total —
<xsl:value-of select="count(catalog/book[@available='true'])"/> available
```

It then fires `<xsl:apply-templates>` with a `<xsl:sort>` instruction to process every `<book>` in ascending year order:

```xml
<xsl:apply-templates select="catalog/book">
  <xsl:sort select="year" data-type="number" order="ascending"/>
</xsl:apply-templates>
```

#### Book template — `match="book"`

Handles one `<book>` element at a time. Key techniques used inside this template:

**`<xsl:variable>`** — stores a computed string once to avoid repeating a condition:

```xml
<xsl:variable name="availClass">
  <xsl:choose>
    <xsl:when test="@available='true'">book available</xsl:when>
    <xsl:otherwise>book unavailable</xsl:otherwise>
  </xsl:choose>
</xsl:variable>
```

**Attribute Value Templates (AVT)** — embeds an XPath expression directly in an XML attribute using `{}` syntax, so the value is computed at runtime:

```xml
<div class="{$availClass}">
```

**`<xsl:choose>` / `<xsl:when>` / `<xsl:otherwise>`** — XSLT's if/else construct. Used for the availability badge and to map currency codes to symbols:

```xml
<xsl:choose>
  <xsl:when test="price/@currency='USD'">$</xsl:when>
  <xsl:when test="price/@currency='EUR'">€</xsl:when>
  <xsl:otherwise><xsl:value-of select="price/@currency"/></xsl:otherwise>
</xsl:choose>
```

**`<xsl:for-each>` with `position()` and `last()`** — iterates the multiple `<author>` children and inserts a comma separator between them (but not after the last one):

```xml
<xsl:for-each select="author">
  <xsl:value-of select="."/>
  <xsl:if test="position() != last()">, </xsl:if>
</xsl:for-each>
```

### output.html — generated result

The file produced by the transform. It contains a full HTML page with four book cards sorted oldest-to-newest (1994 → 1996 → 1999 → 2008). Books with `available="false"` render with a red "Out of Stock" badge and reduced opacity.

## Running the transform

**macOS / Linux — `xsltproc`** (no installation needed on macOS):

```bash
xsltproc books.xsl books.xml > output.html
open output.html          # macOS
xdg-open output.html      # Linux
```

**Cross-platform — Saxon** (XSLT 2.0/3.0 processor, requires Java):

```bash
java -jar saxon-he.jar -s:books.xml -xsl:books.xsl -o:output.html
```

**Browser** — open `books.xml` directly in Firefox or Safari; the `<?xml-stylesheet?>` processing instruction causes the browser to apply `books.xsl` automatically. Chrome blocks local XSL processing by default due to security restrictions.

## XSLT concepts quick reference

| Construct | What it does |
|---|---|
| `<xsl:template match="…">` | Declares a rule that fires when the XPath pattern matches a node |
| `<xsl:apply-templates>` | Hands off matched nodes to their own templates |
| `<xsl:for-each>` | Loops over a node-set |
| `<xsl:sort>` | Sorts nodes before processing |
| `<xsl:value-of select="…">` | Outputs the string value of an XPath expression |
| `<xsl:variable>` | Binds a name to a value (immutable within its scope) |
| `<xsl:choose>` | Conditional branching |
| `<xsl:if>` | Single-branch conditional |
| `<xsl:attribute>` | Dynamically constructs an attribute on the output element |
| `{expr}` AVT | Evaluates an XPath expression inside an attribute value |
| `count(…)` | XPath function — returns the number of nodes in a set |
| `position()` / `last()` | XPath functions — current loop index and total count |
| `@attrName` | XPath axis — selects an attribute node |
