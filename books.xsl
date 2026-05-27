<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

  <xsl:output method="html" version="5.0" encoding="UTF-8" indent="yes"/>

  <!-- Root template: wraps the whole page -->
  <xsl:template match="/">
    <html lang="en">
      <head>
        <meta charset="UTF-8"/>
        <title>Book Catalog</title>
        <style>
          body { font-family: sans-serif; max-width: 800px; margin: 2rem auto; color: #222; }
          h1   { border-bottom: 2px solid #444; padding-bottom: 0.4rem; }
          .book { border: 1px solid #ccc; border-radius: 6px; padding: 1rem; margin: 1rem 0; }
          .book.unavailable { opacity: 0.55; }
          .title   { font-size: 1.2rem; font-weight: bold; }
          .authors { color: #555; font-style: italic; }
          .meta    { font-size: 0.85rem; color: #666; margin-top: 0.4rem; }
          .badge   { display: inline-block; padding: 2px 8px; border-radius: 4px;
                     font-size: 0.75rem; font-weight: bold; }
          .available   { background: #d4edda; color: #155724; }
          .unavailable { background: #f8d7da; color: #721c24; }
        </style>
      </head>
      <body>
        <h1>Book Catalog</h1>

        <!-- Summary: total books and count available -->
        <p>
          <xsl:value-of select="count(catalog/book)"/> books total —
          <xsl:value-of select="count(catalog/book[@available='true'])"/> available
        </p>

        <!-- Iterate over every book element -->
        <xsl:apply-templates select="catalog/book">
          <!-- Sort by year, oldest first -->
          <xsl:sort select="year" data-type="number" order="ascending"/>
        </xsl:apply-templates>
      </body>
    </html>
  </xsl:template>

  <!-- Template for a single <book> -->
  <xsl:template match="book">
    <!-- Conditional CSS class based on @available attribute -->
    <xsl:variable name="availClass">
      <xsl:choose>
        <xsl:when test="@available='true'">book available</xsl:when>
        <xsl:otherwise>book unavailable</xsl:otherwise>
      </xsl:choose>
    </xsl:variable>

    <div class="{$availClass}">
      <div class="title">
        <xsl:value-of select="title"/>
        <xsl:text> </xsl:text>
        <!-- Availability badge -->
        <span>
          <xsl:attribute name="class">
            <xsl:choose>
              <xsl:when test="@available='true'">badge available</xsl:when>
              <xsl:otherwise>badge unavailable</xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
          <xsl:choose>
            <xsl:when test="@available='true'">In Stock</xsl:when>
            <xsl:otherwise>Out of Stock</xsl:otherwise>
          </xsl:choose>
        </span>
      </div>

      <!-- Authors: join multiple <author> nodes with commas -->
      <div class="authors">
        <xsl:for-each select="author">
          <xsl:value-of select="."/>
          <xsl:if test="position() != last()">, </xsl:if>
        </xsl:for-each>
      </div>

      <div class="meta">
        <xsl:value-of select="genre"/> ·
        <xsl:value-of select="year"/> ·
        <!-- Format price with currency symbol -->
        <xsl:choose>
          <xsl:when test="price/@currency='USD'">$</xsl:when>
          <xsl:when test="price/@currency='EUR'">€</xsl:when>
          <xsl:otherwise><xsl:value-of select="price/@currency"/></xsl:otherwise>
        </xsl:choose>
        <xsl:value-of select="price"/>
      </div>

      <p><xsl:value-of select="description"/></p>
    </div>
  </xsl:template>

</xsl:stylesheet>
