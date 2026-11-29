<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
	xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:tei="http://www.tei-c.org/ns/1.0"
	xmlns:reading="urn:slk:reading-map"
	xpath-default-namespace="http://www.tei-c.org/ns/1.0" xmlns="http://www.w3.org/1999/xhtml"
	exclude-result-prefixes="xs tei reading">

	<xsl:import href="tei2html.xsl"/>

	<xsl:key name="reading-pages-by-number" match="text//pb" use="translate(normalize-space(@n), '[]', '')"/>
	<xsl:key name="reading-notes-by-page" match="text//note[@hand = ('#FS1', '#FS2', '#FS3')]"
		use="preceding::pb[1]/@xml:id"/>

	<xsl:variable name="pages" as="element(tei:pb)*" select="$src//text//pb"/>
	<xsl:variable name="materials" as="element(reading:material)+">
		<reading:material hand="#FS1" label="Braune Tinte" dot-offset="-2.7"/>
		<reading:material hand="#FS2" label="Bleistift" dot-offset="0"/>
		<reading:material hand="#FS3" label="Bleistift und Tinte" dot-offset="2.7"/>
	</xsl:variable>
	<xsl:variable name="terms" as="element(reading:term)+">
		<reading:term value="vertical-line" label="Senkrechte Anstreichung"/>
		<reading:term value="marked" label="Markiert"/>
		<reading:term value="u" label="Unterstrichen"/>
		<reading:term value="margin left" label="Linker Rand"/>
		<reading:term value="margin right" label="Rechter Rand"/>
		<reading:term value="margin left right" label="Linker und rechter Rand"/>
		<reading:term value="above" label="Über der Zeile"/>
	</xsl:variable>

	<xsl:variable name="chapterStarts" as="element(reading:chapter)*">
		<xsl:if test="$pages[ancestor::front]">
			<reading:chapter start="{$pages[ancestor::front][1]/@xml:id}" label="Einband und Titelei"/>
		</xsl:if>
		<xsl:for-each select="$slk-div/*:div[starts-with(@filename, 'ku')]">
			<!-- The Methodenlehre starts on the same printed page as the end of § 78. -->
			<xsl:variable name="start" select="if (@filename = 'ku421')
				then id('KU.T2.A2.ML', $src)/preceding::pb[1]
				else (id(*:source/@ref, $src)//pb)[1]"/>
			<xsl:if test="$start">
				<reading:chapter start="{$start/@xml:id}" label="{*:title}" href="{@filename}.html"/>
			</xsl:if>
		</xsl:for-each>
		<xsl:variable name="lastLeaves" select="id('KU.Druckfehler', $src)/following::pb[1]"/>
		<xsl:if test="$lastLeaves">
			<reading:chapter start="{$lastLeaves/@xml:id}" label="Nachsatz und Einband"/>
		</xsl:if>
	</xsl:variable>

	<!-- HTML and Canvas share this coordinate system. -->
	<xsl:variable name="mapWidth" select="800"/>
	<xsl:variable name="mapPadding" select="12"/>
	<xsl:variable name="labelWidth" select="190"/>
	<xsl:variable name="tileWidth" select="10"/>
	<xsl:variable name="tileHeight" select="15"/>
	<xsl:variable name="columnStep" select="13"/>
	<xsl:variable name="rowStep" select="21"/>
	<xsl:variable name="chapterGap" select="15"/>
	<xsl:variable name="firstColumn" select="$mapPadding + $labelWidth + 14"/>
	<xsl:variable name="columns" select="
		($mapWidth - $firstColumn - $mapPadding + $columnStep - $tileWidth) idiv $columnStep"/>

	<xsl:variable name="layout" as="element(reading:layout)">
		<reading:layout>
			<xsl:for-each-group select="$pages" group-starting-with="pb[@xml:id = $chapterStarts/@start]">
				<xsl:variable name="chapter" select="$chapterStarts[@start = current()/@xml:id][1]"/>
				<xsl:variable name="label" select="string(($chapter/@label, 'Buchseiten')[1])"/>
				<xsl:variable name="rows" select="ceiling(count(current-group()) div $columns)"/>
				<xsl:variable name="labelHeight" select="ceiling(string-length($label) div 28) * 15"/>
				<xsl:variable name="pageHeight" select="($rows - 1) * $rowStep + $tileHeight"/>
				<reading:chapter label="{$label}" step="{max(($pageHeight, $labelHeight)) + $chapterGap}">
					<xsl:for-each select="current-group()">
						<xsl:variable name="index" select="position() - 1"/>
						<reading:page id="{@xml:id}" label="{@n}"
							href="{if ($chapter/@href) then concat($chapter/@href, '#', @xml:id)
								else if (@facs) then concat('https://digital.dla-marbach.de/viewer/image/AU00388814/', @facs)
								else ''}"
							x="{$firstColumn + ($index mod $columns) * $columnStep}"
							row="{$index idiv $columns}"/>
					</xsl:for-each>
				</reading:chapter>
			</xsl:for-each-group>
		</reading:layout>
	</xsl:variable>
	<xsl:variable name="mapPages" select="$layout/reading:chapter/reading:page"/>
	<xsl:variable name="mapHeight" select="sum($layout/reading:chapter/@step) + 2 * $mapPadding - $chapterGap"/>

	<xsl:function name="reading:chapter-y" as="xs:double">
		<xsl:param name="chapter" as="element(reading:chapter)"/>
		<xsl:sequence select="$mapPadding + sum($chapter/preceding-sibling::reading:chapter/@step)"/>
	</xsl:function>

	<xsl:function name="reading:page-y" as="xs:double">
		<xsl:param name="page" as="element(reading:page)"/>
		<xsl:sequence select="reading:chapter-y($page/parent::reading:chapter) + number($page/@row) * $rowStep"/>
	</xsl:function>

	<xsl:function name="reading:target-page" as="element(tei:pb)?">
		<xsl:param name="identifier" as="xs:string"/>
		<xsl:variable name="target" select="id($identifier, $src)[1]"/>
		<xsl:choose>
			<xsl:when test="$target/self::pb">
				<xsl:sequence select="$target"/>
			</xsl:when>
			<xsl:when test="$target/ancestor::text">
				<xsl:sequence select="$target/preceding::pb[1]"/>
			</xsl:when>
			<xsl:when test="$target/ancestor::standOff and starts-with($identifier, 'V.')">
				<!-- V.<source>.<destination> points to an excerpt. Use the first page of a range. -->
				<xsl:variable name="token" select="tokenize($identifier, '\.')[3]"/>
				<xsl:variable name="number" select="replace($token, '^([0-9]+|[IVXLCDM]+).*$', '$1')"/>
				<xsl:sequence select="(key('reading-pages-by-number', $number, $src),
					id(concat('p', $number), $src)[self::pb])[1]"/>
			</xsl:when>
		</xsl:choose>
	</xsl:function>

	<xsl:variable name="references" as="element(reading:reference)*">
		<xsl:for-each select="$src//text//ptr[ancestor::note[@hand = $materials/@hand]]">
			<xsl:variable name="note" select="ancestor::note[@hand = $materials/@hand][1]"/>
			<xsl:variable name="from" select="$note/preceding::pb[1]"/>
			<xsl:for-each select="tokenize(normalize-space(@target), '\s+')[starts-with(., '#')]">
				<xsl:variable name="to" select="reading:target-page(substring(., 2))"/>
				<xsl:choose>
					<xsl:when test="$from and $to">
						<reading:reference from="{$from/@xml:id}" to="{$to/@xml:id}"
							label="{$to/@n}" hand="{$note/@hand}"/>
					</xsl:when>
					<xsl:otherwise>
						<xsl:message>Seitenverweis ohne Zuordnung: <xsl:value-of select="."/></xsl:message>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:for-each>
		</xsl:for-each>
	</xsl:variable>

	<xsl:variable name="edges" as="element(reading:edge)*">
		<xsl:for-each-group select="$references" group-by="concat(@from, '|', @to, '|', @hand)">
			<reading:edge from="{@from}" to="{@to}" label="{@label}" hand="{@hand}" count="{count(current-group())}"/>
		</xsl:for-each-group>
	</xsl:variable>

	<xsl:function name="reading:count-label" as="xs:string">
		<xsl:param name="count" as="xs:integer"/>
		<xsl:sequence select="if ($count = 1) then '1 Anmerkung' else concat($count, ' Anmerkungen')"/>
	</xsl:function>

	<xsl:function name="reading:hatch" as="xs:string?">
		<xsl:param name="notes" as="element(tei:note)*"/>
		<xsl:variable name="inks" select="$materials[@hand = $notes/@hand]"/>
		<xsl:variable name="thickness" select="min((2.8, 0.7 + count($notes) * 0.42))"/>
		<xsl:if test="$inks">
			<xsl:variable name="stops" as="xs:string*">
				<xsl:for-each select="$inks">
					<xsl:variable name="start" select="(position() - 1) * 4"/>
					<xsl:variable name="end" select="format-number($start + $thickness, '0.##')"/>
					<xsl:sequence select="concat('var(--', lower-case(substring(@hand, 2)), ') ',
						$start, 'px ', $end, 'px, transparent ', $end, 'px ', $start + 4, 'px')"/>
				</xsl:for-each>
			</xsl:variable>
			<xsl:sequence select="concat('repeating-linear-gradient(135deg, ', string-join($stops, ', '), ')')"/>
		</xsl:if>
	</xsl:function>

	<xsl:function name="reading:translate" as="xs:string">
		<xsl:param name="value" as="xs:string"/>
		<xsl:sequence select="string(($terms[@value = $value]/@label, $value)[1])"/>
	</xsl:function>

	<xsl:template match="/">
		<xsl:result-document indent="no" omit-xml-declaration="yes" method="xhtml"
			byte-order-mark="no" href="distkant.html" encoding="UTF-8">
			<xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html&gt;&#xa;</xsl:text>
			<html lang="de">
				<head>
					<title>Schiller liest Kant – Überblick</title>
					<xsl:sequence select="$frame/*:html/*:head/*:meta"/>
					<xsl:sequence select="$frame/*:html/*:head/*:link"/>
				</head>
				<body>
					<xsl:text>&#xa;</xsl:text>
					<xsl:sequence select="$frame/*:html/*:body/*:header"/>
					<xsl:text>&#xa;</xsl:text>
					<nav>
						<xsl:sequence select="$frame/*:html/*:body/*:nav[@id = 'nav-site']"/>
					</nav>
					<main class="reading-overview">
						<xsl:text>&#xa;</xsl:text>
						<xsl:call-template name="allPages"/>
						<xsl:call-template name="allNotes"/>
					</main>
					<xsl:text>&#xa;</xsl:text>
					<xsl:sequence select="$frame/*:html/*:body/*:footer"/>
					<xsl:text>&#xa;</xsl:text>
					<xsl:sequence select="$frame/*:html/*:body/*:script"/>
				</body>
			</html>
		</xsl:result-document>
	</xsl:template>

	<xsl:template name="allPages">
		<figure class="reading-map">
			<figcaption>
				<h1 id="reading-map-title">Schillers Lektüre im Überblick</h1>
				<p id="reading-map-description">Jedes Rechteck steht für eine Buchseite. Je mehr Anmerkungen, desto kräftiger die Schraffur. Ein Punkt markiert die erste Seite des Verweisziels. Beim Überfahren einer Seite treten ihre Verweise hervor.</p>
				<ul class="reading-map-legend" aria-label="Schreibmaterialien">
					<xsl:for-each select="$materials">
						<li data-hand="{substring(@hand, 2)}"><xsl:value-of select="@label"/></li>
					</xsl:for-each>
				</ul>
			</figcaption>
			<xsl:if test="$mapPages">
				<xsl:call-template name="mapPlot"/>
			</xsl:if>
			<details class="reading-map-index">
				<summary>Seiten und Verweise als Liste</summary>
				<xsl:text>&#xa;</xsl:text>
				<xsl:for-each select="$layout/reading:chapter">
					<section class="reading-map-chapter">
						<h3><xsl:value-of select="@label"/></h3>
						<ul class="reading-map-pages">
							<xsl:text>&#xa;</xsl:text>
							<xsl:for-each select="reading:page">
								<xsl:call-template name="mapPage"/>
							</xsl:for-each>
						</ul>
					</section>
					<xsl:text>&#xa;</xsl:text>
				</xsl:for-each>
			</details>
		</figure>
		<xsl:text>&#xa;</xsl:text>
	</xsl:template>

	<xsl:template name="mapPlot">
		<div class="reading-map-plot" role="group" aria-labelledby="reading-map-title"
			style="--map-width: {$mapWidth}; --map-height: {$mapHeight}; --map-padding: {$mapPadding};
				--map-label-width: {$labelWidth}; --map-tile-width: {$tileWidth}; --map-tile-height: {$tileHeight};">
			<xsl:text>&#xa;</xsl:text>
			<xsl:for-each select="$layout/reading:chapter">
				<span class="reading-map-label" style="--map-y: {reading:chapter-y(.)};">
					<xsl:value-of select="@label"/>
				</span>
				<xsl:text>&#xa;</xsl:text>
				<xsl:for-each select="reading:page">
					<xsl:call-template name="mapTile"/>
				</xsl:for-each>
			</xsl:for-each>
			<canvas id="reading-map-canvas" width="{$mapWidth}" height="{$mapHeight}" hidden="hidden" aria-hidden="true">
				<xsl:text> </xsl:text>
			</canvas>
			<xsl:call-template name="mapPaths"/>
		</div>
		<xsl:text>&#xa;</xsl:text>
	</xsl:template>

	<xsl:template name="mapTile">
		<xsl:variable name="notes" select="key('reading-notes-by-page', @id, $src)"/>
		<xsl:variable name="hatch" select="reading:hatch($notes)"/>
		<xsl:variable name="materialsOnPage" select="$materials[@hand = $notes/@hand]/@label"/>
		<xsl:variable name="targets" select="distinct-values($edges[@from = current()/@id]/@label)"/>
		<xsl:variable name="title" select="string-join((
			concat('Seite ', @label, ' · ', reading:count-label(count($notes))),
			if ($materialsOnPage) then string-join($materialsOnPage, ', ') else (),
			if (exists($targets)) then concat('Verweisziele ', string-join($targets, ', ')) else ()
			), '&#10;')"/>
		<a class="reading-map-tile" data-map-page="{@id}" data-note-count="{count($notes)}"
			tabindex="-1" aria-label="{$title}" title="{$title}"
			style="--map-x: {@x}; --map-y: {reading:page-y(.)};{if ($hatch) then concat(' --map-hatch: ', $hatch, ';') else ''}">
			<xsl:if test="@href ne ''">
				<xsl:attribute name="href" select="@href"/>
			</xsl:if>
			<xsl:text> </xsl:text>
		</a>
		<xsl:text>&#xa;</xsl:text>
	</xsl:template>

	<xsl:template name="mapPaths">
		<template id="reading-map-paths">
			<xsl:text>&#xa;</xsl:text>
			<xsl:for-each select="$edges">
				<xsl:variable name="from" select="$mapPages[@id = current()/@from][1]"/>
				<xsl:variable name="to" select="$mapPages[@id = current()/@to][1]"/>
				<xsl:if test="$from and $to">
					<xsl:variable name="fromY" select="reading:page-y($from)"/>
					<xsl:variable name="toY" select="reading:page-y($to)"/>
					<xsl:variable name="x1" select="number($from/@x) + $tileWidth div 2"/>
					<xsl:variable name="y1" select="$fromY + $tileHeight div 2"/>
					<xsl:variable name="offset" select="number($materials[@hand = current()/@hand]/@dot-offset)"/>
					<xsl:variable name="x2" select="number($to/@x) + $tileWidth div 2 + $offset"/>
					<xsl:variable name="y2" select="$toY + 3"/>
					<xsl:variable name="bend" select="min((36, 9 + abs($x2 - $x1) * 0.12))"/>
					<xsl:variable name="direction" select="if ($fromY lt $toY or ($fromY = $toY and $x1 lt $x2)) then -1 else 1"/>
					<span data-from="{@from}" data-to="{@to}" data-hand="{lower-case(substring(@hand, 2))}"
						data-x="{$x2}" data-y="{$y2}"
						data-path="M {$x1} {$y1} Q {($x1 + $x2) div 2} {($y1 + $y2) div 2 + $direction * $bend} {$x2} {$y2}">
						<xsl:text> </xsl:text>
					</span>
					<xsl:text>&#xa;</xsl:text>
				</xsl:if>
			</xsl:for-each>
		</template>
	</xsl:template>

	<xsl:template name="mapPage">
		<xsl:variable name="notes" select="key('reading-notes-by-page', @id, $src)"/>
		<xsl:variable name="links" select="$edges[@from = current()/@id]"/>
		<li id="reading-page-{@id}">
			<xsl:choose>
				<xsl:when test="@href ne ''">
					<a href="{@href}">S. <xsl:value-of select="@label"/></a>
				</xsl:when>
				<xsl:otherwise>S. <xsl:value-of select="@label"/></xsl:otherwise>
			</xsl:choose>
			<span class="reading-map-page-count">
				<xsl:value-of select="reading:count-label(count($notes))"/>
			</span>
			<xsl:if test="$links">
				<ul class="reading-map-references" aria-label="Verweisziele">
					<xsl:for-each select="$links">
						<li>
							<a href="#reading-page-{@to}">
								<xsl:text>→ S. </xsl:text><xsl:value-of select="@label"/>
							</a>
							<xsl:text> (</xsl:text><xsl:value-of select="$materials[@hand = current()/@hand]/@label"/>
							<xsl:value-of select="if (@count > 1) then concat(', ', @count, ' Verweise') else ''"/>
							<xsl:text>)</xsl:text>
						</li>
					</xsl:for-each>
				</ul>
			</xsl:if>
		</li>
		<xsl:text>&#xa;</xsl:text>
	</xsl:template>

	<xsl:template name="allNotes">
		<section class="reading-note-table">
			<h2>Handschriftliche Anmerkungen</h2>
			<table>
				<tr>
					<th scope="col">Text</th>
					<th scope="col">Stift</th>
					<th scope="col">Gestalt</th>
					<th scope="col">Stelle</th>
					<th scope="col">Bezüge</th>
				</tr>
				<xsl:text>&#xa;</xsl:text>
				<xsl:for-each select="$src//text//note[@resp = '#FS']">
					<tr>
						<td><xsl:value-of select="normalize-space(string-join(text(), ''))"/></td>
						<td><xsl:value-of select="($materials[@hand = current()/@hand]/@label,
							id(substring(@hand, 2), $src)/@medium)[1]"/></td>
						<td><xsl:value-of select="reading:translate(string(@rend))"/></td>
						<td><xsl:value-of select="reading:translate(string(@place))"/></td>
						<td><xsl:value-of select="@target"/></td>
					</tr>
					<xsl:text>&#xa;</xsl:text>
				</xsl:for-each>
			</table>
		</section>
		<xsl:text>&#xa;</xsl:text>
	</xsl:template>

</xsl:stylesheet>
