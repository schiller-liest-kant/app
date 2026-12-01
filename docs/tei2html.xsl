<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
	xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:tei="http://www.tei-c.org/ns/1.0"
	xpath-default-namespace="http://www.tei-c.org/ns/1.0" xmlns="http://www.w3.org/1999/xhtml"
	exclude-result-prefixes="xs tei">

	<xsl:variable name="src" select="/"/>
	<xsl:variable name="frame" select="document('frame.html')"/>

	<xsl:variable name="slk-div">
		<xsl:variable name="filename" select="tokenize(document-uri(), '/')[last()]"/>
		<xsl:choose>
			<xsl:when test="$filename = 'slk-edition.xml'">
				<div filename="dokumentation">
					<title>Dokumentation</title>
					<source ref="teiHeader.projectDesc"/>
					<source ref="teiHeader.handDesc"/>
					<source ref="teiHeader.langUsage"/>
					<source ref="teiHeader.editorialDesc"/>
					<source ref="teiHeader.tagsDecl"/>
				</div>
				<div filename="ku007">
					<title>Vorrede</title>
					<source ref="KU.Vorrede"/>
				</div>
				<div filename="ku015">
					<title>Einleitung</title>
					<source ref="KU.Einleitung"/>
				</div>
				<div filename="ku061">
					<title>Inhalt</title>
					<source ref="KU.Inhalt"/>
				</div>
				<div filename="ku065">
					<title>Analytik des Schönen (§§1–22)</title>
					<source ref="KU.T1.Titel"/>
					<source ref="KU.T1.A1.Titel"/>
					<source ref="KU.T1.A1.B1"/>
				</div>
				<div filename="ku135">
					<title>Analytik des Erhabenen (§§23–29)</title>
					<source ref="KU.T1.A1.B2"/>
				</div>
				<div filename="ku191">
					<title>Deduction der ästhetischen Urtheile (§§30–54)</title>
					<source ref="KU.T1.A1.B3"/>
				</div>
				<div filename="ku290">
					<title>Dialectik der ästhetischen Urtheilskraft (§§55–60)</title>
					<source ref="KU.T1.A2"/>
				</div>
				<div filename="ku323">
					<title>Analytik der teleologischen Urtheilskraft (§§61–68)</title>
					<source ref="KU.T2.Titel"/>
					<source ref="KU.T2.61"/>
					<source ref="KU.T2.A1"/>
				</div>
				<div filename="ku369">
					<title>Dialectik der teleologischen Urtheilskraft (§§69–78)</title>
					<source ref="KU.T2.A2"/>
				</div>
				<div filename="ku421">
					<title>Methodenlehre der teleologischen Urtheilskraft (§§79–91)</title>
					<source ref="KU.T2.A2"/>
				</div>
				<div filename="ku539">
					<title>Druckfehler</title>
					<source ref="KU.Druckfehler"/>
				</div>
			</xsl:when>
			<xsl:when test="$filename = 'slk-praefatio.xml'">
				<div filename="praefatio">
					<title>Schillers Kant-Studien</title>
					<source ref="Praefatio"/>
				</div>
			</xsl:when>
			<xsl:when test="$filename = 'slk-site.xml'">
				<div filename="index">
					<title>Schillers Kant-Studien</title>
					<source ref="index"/>
				</div>
				<div filename="impressum">
					<title>Impressum</title>
					<source ref="impressum"/>
				</div>
				<div filename="datenschutz">
					<title>Datenschutzerklärung</title>
					<source ref="datenschutz"/>
				</div>
				<div filename="copyright">
					<title>Urheberrecht und Lizenzen</title>
					<source ref="copyright"/>
				</div>
			</xsl:when>
		</xsl:choose>
	</xsl:variable>

	<xsl:template match="/">
		<xsl:for-each select="$slk-div/*:div">
			<xsl:result-document indent="no" omit-xml-declaration="yes" method="xhtml" byte-order-mark="no"
				href="{@filename}.html" encoding="UTF-8">
				<xsl:text disable-output-escaping="yes">&lt;!DOCTYPE html&gt;&#xa;</xsl:text>
				<html xmlns="http://www.w3.org/1999/xhtml">
					<head>
						<title>Schiller liest Kant - <xsl:value-of select="*:title"/></title>
						<xsl:sequence select="$frame/*:html/*:head/*:meta"/>
						<xsl:sequence select="$frame/*:html/*:head/*:link"/>
					</head>
					<body>
						<xsl:text>&#xa;</xsl:text>
						<xsl:sequence select="$frame/*:html/*:body/*:header"/>
						<xsl:text>&#xa;</xsl:text>
						<nav>
							<!-- site navigation -->
							<xsl:sequence select="$frame/*:html/*:body/*:nav[@id = 'nav-site']"/>
							<xsl:text>&#xa;</xsl:text>
							<!-- edition navigation -->
							<xsl:if test="starts-with(@filename, 'ku')">
								<xsl:sequence select="$frame/*:html/*:body/*:nav[@id = 'nav-edition']"/>
								<xsl:text>&#xa;</xsl:text>
							</xsl:if>
							<!-- subnavigation -->
							<xsl:if test="*:source//id(@ref, $src)//*:label">
								<nav id="nav-page">
									<label>Untergliederung</label>
									<div>
										<xsl:for-each select="*:source">
											<xsl:for-each select="id(@ref, $src)//*:label">
												<a href="#{ancestor::div[1]/@xml:id}">
													<xsl:for-each select="text()[not(parent::pc)]">
														<xsl:value-of select="normalize-space(.)"/>
													</xsl:for-each>
												</a>
												<xsl:text>&#xa;</xsl:text>
											</xsl:for-each>
										</xsl:for-each>
									</div>
								</nav>
							</xsl:if>
						</nav>
						<main>
							<xsl:for-each select="*:source">
								<xsl:apply-templates select="id(@ref, $src)"/>
							</xsl:for-each>
							<xsl:if test="@filename = 'index'">
								<aside> </aside>
							</xsl:if>
						</main>
						<xsl:text>&#xa;</xsl:text>
						<xsl:sequence select="$frame/*:html/*:body/*:footer"/>
						<xsl:text>&#xa;</xsl:text>
						<xsl:sequence select="$frame/*:html/*:body/*:script"/>
					</body>
				</html>
			</xsl:result-document>
		</xsl:for-each>
	</xsl:template>

	<!-- TEI elements -->

	<xsl:template match="div">
		<!-- flatten divisions (milestone-like) -->
		<xsl:if test="@xml:id">
			<a id="{@xml:id}" class="tei-div-start"/>
		</xsl:if>
		<div>
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:apply-templates/>
		</div>
	</xsl:template>

	<!-- TEI block elements -->

	<xsl:template match="head">
		<!-- heading -->
		<!-- @type = divTitle or divArgument -->
		<xsl:element name="h{count(ancestor::div)}">
			<xsl:attribute name="class" select="
					concat('tei-head', if (@rend) then
						' '
					else
						'', @rend)"/>
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:apply-templates/>
		</xsl:element>
	</xsl:template>

	<xsl:template match="projectDesc">
		<div id="projectDesc">
			<h2>Projektbeschreibung</h2>
			<xsl:apply-templates/>
		</div>
	</xsl:template>

	<xsl:template match="handDesc">
		<div id="handDesc">
			<h2>Handschriftliche Eintragungen</h2>
			<xsl:apply-templates/>
		</div>
	</xsl:template>

	<xsl:template match="handNote">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="langUsage">
		<div id="langUsage">
			<h2>Sprache</h2>
			<xsl:apply-templates/>
		</div>
	</xsl:template>

	<xsl:template match="editorialDecl">
		<div id="editorialDecl">
			<h2>Editionsrichtlinien</h2>
			<xsl:apply-templates/>
		</div>
	</xsl:template>

	<xsl:template match="segmentation">
		<h3>Segmentierung</h3>
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="interpretation">
		<h3>Interpretation</h3>
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="correction">
		<h3>Korrekturen</h3>
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="normalization">
		<h3>Normalisierung</h3>
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="hyphenation">
		<h3>Hyphenisierung</h3>
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="tagsDecl">
		<div id="tagsDecl">
			<h2>TEI-Tagging</h2>
			<xsl:apply-templates/>
		</div>
	</xsl:template>

	<xsl:template match="namespace">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="tagUsage">
		<xsl:apply-templates/>
	</xsl:template>

	<xsl:template match="desc">
		<p>
			<xsl:apply-templates/>
		</p>
	</xsl:template>

	<xsl:template match="list/head">
		<li class="headList">
			<xsl:apply-templates/>
		</li>
	</xsl:template>

	<xsl:template match="gi | att | val | rendition">
		<code>
			<xsl:apply-templates/>
		</code>
	</xsl:template>

	<xsl:template match="metamark">
		<!-- generic metamark -->
		<!-- @target (footnotes) -->
		<!-- @place (handwritten) -->
		<!-- @rend (handwritten) -->
		<span class="tei-metamark{if(@rend)then' 'else''}{@rend}">
			<xsl:if test="@target">
				<xsl:attribute name="data-target" select="@target"/>
			</xsl:if>
			<xsl:if test="@place">
				<xsl:attribute name="data-place" select="@place"/>
			</xsl:if>
			<xsl:apply-templates/>
		</span>
	</xsl:template>

	<xsl:template match="metamark[@function and @rend]">
		<!-- only horizontal separators -->
		<!-- @function -->
		<!-- @rend -->
		<hr class="tei-metamark{if(@rend)then' 'else''}{@rend}">
			<xsl:if test="@function">
				<xsl:attribute name="data-function" select="@function"/>
			</xsl:if>
			<xsl:apply-templates/>
		</hr>
	</xsl:template>
	
	<xsl:template match="label">
		<!-- marks numbering of a heading -->
		<!-- @rend in a few cases (antiqua) -->
		<span class="tei-label{if(@rend)then' 'else''}{@rend}">
			<xsl:apply-templates/>
		</span>
	</xsl:template>

	<xsl:template match="label" mode="getNote">
		<xsl:value-of select="*[local-name() != 'pc']"/>
	</xsl:template>

	<xsl:template match="title">
		<!-- marks title of a heading -->
		<!-- @type=argument -->
		<span class="tei-title">
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:apply-templates/>
		</span>
	</xsl:template>

	<xsl:template match="p">
		<!-- paragraph -->
		<!-- @xml:id in a few cases (A.*) -->
		<p class="tei-p{if(@rend)then' 'else''}{@rend}">
			<xsl:if test="@xml:id">
				<xsl:attribute name="id" select="@xml:id"/>
			</xsl:if>
			<xsl:apply-templates/>
		</p>
	</xsl:template>

	<xsl:template match="quote">
		<!-- quote (used for block quote) -->
		<!-- @xml:id in a few cases (A.*) -->
		<p class="tei-quote">
			<xsl:if test="@xml:id">
				<xsl:attribute name="id" select="@xml:id"/>
			</xsl:if>
			<xsl:apply-templates/>
		</p>
	</xsl:template>

	<!-- for bibliography in the introduction -->
	<xsl:template match="bibl">
		<p class="tei-bibl">
			<xsl:apply-templates/>
		</p>
	</xsl:template>

	<!-- KU: table p. 61; overview -->

	<xsl:template match="table">
		<table class="tei-table{if(@rend)then' 'else''}{@rend}">
			<xsl:apply-templates/>
		</table>
	</xsl:template>

	<xsl:template match="row">
		<!-- no attributes -->
		<tr>
			<xsl:apply-templates/>
		</tr>
	</xsl:template>

	<xsl:template match="cell">
		<!-- no attributes -->
		<td>
			<xsl:apply-templates/>
		</td>
	</xsl:template>

	<!-- KU: table of contents, errata; introduction -->

	<xsl:template match="list">
		<!-- no attributes -->
		<ul>
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:apply-templates/>
		</ul>
	</xsl:template>

	<xsl:template match="item">
		<li>
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:apply-templates/>
		</li>
	</xsl:template>

	<!-- TEI page/line elements -->

	<xsl:template match="pb">
		<!-- beginning of page -->
		<!-- @xml:id available -->
		<!-- @n page number as indicated -->
		<!-- @facs corresponds to library images -->
		<!-- @resp indicates transcriber -->
		<span class="tei-pb{if(@rend)then' 'else''}{@rend}">
			<xsl:attribute name="id" select="@xml:id"/>
			<xsl:attribute name="data-resp" select="@resp"/>
			<a href="https://digital.dla-marbach.de/viewer/image/AU00388814/{@facs}" target="_blank">
				<xsl:value-of select="@n"/>
				<img
					src="https://digital.dla-marbach.de/viewer/api/v1/records/AU00388814/files/images/AU00388814_0{@facs}.tif/full/240,/0/default.jpg"
					alt="Seite {@n} (DLA Marbach, Scan Nr. {@facs})" loading="lazy"
					title="Seite {@n} (DLA Marbach, Scan Nr. {@facs})"/>
			</a>
		</span>
	</xsl:template>

	<xsl:template match="lb">
		<!-- beginning of line -->
		<!-- @n contains line number on page (not yet) -->
		<!-- @rend=noBr indicates no line break (at beginning of layout block) -->
		<xsl:if test="not(@rend = 'noBr')">
			<br/>
		</xsl:if>
		<span class="tei-lb">
			<xsl:if test="@n">
				<xsl:attribute name="data-n" select="@n"/>
			</xsl:if>
		</span>
	</xsl:template>

	<xsl:template match="pc">
		<!-- contains hyphens -->
		<!-- @inter marks strong hyphens (a few cases) -->
		<!-- keep only content for html version -->
		<xsl:apply-templates/>
	</xsl:template>

	<!-- TEI inline elements -->

	<xsl:template match="hi">
		<!-- highlighted text -->
		<!-- @rend (always) -->
		<!-- @resp (only handwritten) -->
		<!-- @hand (only handwritten -->
		<!-- @xml:lang (rare) -->
		<!-- @xml:id (rare) -->
		<span class="tei-hi{if(@rend)then' 'else''}{@rend}">
			<xsl:if test="@xml:id">
				<xsl:attribute name="id" select="@xml:id"/>
			</xsl:if>
			<xsl:if test="@resp">
				<xsl:attribute name="data-resp" select="@resp"/>
			</xsl:if>
			<xsl:if test="@hand">
				<xsl:attribute name="data-hand" select="@hand"/>
			</xsl:if>
			<xsl:if test="@xml:lang">
				<xsl:attribute name="data-lang" select="@lang"/>
			</xsl:if>
			<xsl:apply-templates/>
		</span>
	</xsl:template>

	<xsl:template match="sic">
		<!-- unusual spelling -->
		<!-- no attributes -->
		<span class="tei-transcriptional">
			<span class="tei-sic">
				<xsl:apply-templates/>
			</span>
		</span>
	</xsl:template>

	<xsl:template match="corr">
		<!-- corrected spelling -->
		<!-- no attributes -->
		<span class="tei-transcriptional">
			<span class="tei-corr">
				<xsl:apply-templates/>
			</span>
		</span>
	</xsl:template>

	<xsl:template match="supplied">
		<!-- supplied characters -->
		<!-- @resp = editor (evtl. noch dta ergänzen) -->
		<span class="tei-transcriptional">
			<span class="tei-supplied">
				<xsl:if test="@resp">
					<xsl:attribute name="data-resp" select="@resp"/>
				</xsl:if>
				<xsl:apply-templates/>
			</span>
		</span>
	</xsl:template>

	<xsl:template match="surplus">
		<!-- surplus characters -->
		<!-- aktuell nur 2x verwendet bei etwas großen wortabständen -->
		<span class="tei-transcriptional">
			<span class="tei-surplus">
				<xsl:apply-templates/>
			</span>
		</span>
	</xsl:template>

	<xsl:template match="unclear">
		<!-- unlear reading -->
		<!-- no attributes -->
		<span class="tei-unclear">
			<xsl:apply-templates/>
		</span>
	</xsl:template>

	<xsl:template match="damage">
		<!-- damaged text -->
		<!-- no attributes -->
		<span class="tei-damage">
			<xsl:apply-templates/>
		</span>
	</xsl:template>

	<xsl:template match="add">
		<!-- @type = used if it is a correction (could be replaced by @corresp?) -->
		<!-- @resp = manchmal #ns?? -->
		<!-- @hand = pencils -->
		<!-- @place = above, margin etc. -->
		<!-- @corresp = link to errata page -->
		<!-- @xml:id -->
		<ins class="tei-add">
			<xsl:if test="@xml:id">
				<xsl:attribute name="id" select="@xml:id"/>
			</xsl:if>
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:if test="@resp">
				<xsl:attribute name="data-resp" select="@resp"/>
			</xsl:if>
			<xsl:if test="@hand">
				<xsl:attribute name="data-hand" select="@hand"/>
			</xsl:if>
			<xsl:if test="@place">
				<xsl:attribute name="data-place" select="@place"/>
			</xsl:if>
			<xsl:if test="@corresp">
				<xsl:attribute name="data-corresp" select="@corresp"/>
			</xsl:if>
			<xsl:apply-templates/>
		</ins>
	</xsl:template>

	<xsl:template match="del">
		<!-- @type = used if it is a correction (could be replaced by @corresp?) *todo*-->
		<!-- @resp -->
		<!-- @hand -->
		<!-- @corresp = link to errata page -->
		<!-- @rend = co (?)-->
		<del class="tei-del{if(@rend)then' 'else''}{@rend}">
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:if test="@resp">
				<xsl:attribute name="data-resp" select="@resp"/>
			</xsl:if>
			<xsl:if test="@hand">
				<xsl:attribute name="data-hand" select="@hand"/>
			</xsl:if>
			<xsl:if test="@corresp">
				<xsl:attribute name="data-corresp" select="@corresp"/>
			</xsl:if>
			<xsl:apply-templates/>
		</del>
	</xsl:template>

	<xsl:template match="delSpan">
		<!-- kommt nur 1x vor - evtl. anders lösen? *todo* -->
		<span class="tei-delSpan">
			<xsl:apply-templates/>
		</span>
	</xsl:template>

	<xsl:template match="anchor">
		<!-- @xml:id -->
		<!-- no children -->
		<span class="tei-anchor">
			<xsl:if test="@xml:id">
				<xsl:attribute name="id" select="@xml:id"/>
			</xsl:if>
		</span>
	</xsl:template>

	<xsl:template match="subst">
		<!-- @hand -->
		<!-- @resp -->
		<!-- @corresp -->
		<span class="tei-subst">
			<xsl:if test="@resp">
				<xsl:attribute name="data-resp" select="@resp"/>
			</xsl:if>
			<xsl:if test="@hand">
				<xsl:attribute name="data-hand" select="@hand"/>
			</xsl:if>
			<xsl:if test="@corresp">
				<xsl:attribute name="data-corresp" select="@corresp"/>
			</xsl:if>
			<xsl:apply-templates/>
		</span>
	</xsl:template>


	<!-- TEI annotation elements -->

	<xsl:template match="note" mode="#all">
		<span class="tei-note{if(@rend)then' 'else''}{@rend}">
			<xsl:if test="@resp">
				<xsl:attribute name="data-resp" select="@resp"/>
			</xsl:if>
			<xsl:if test="@hand">
				<xsl:attribute name="data-hand" select="@hand"/>
			</xsl:if>
			<xsl:if test="@target">
				<xsl:attribute name="data-target" select="@target"/>
			</xsl:if>
			<xsl:if test="@n">
				<xsl:attribute name="data-n" select="@n"/>
			</xsl:if>
			<xsl:if test="@place">
				<xsl:attribute name="data-place" select="@place"/>
			</xsl:if>
			<xsl:if test="@next">
				<xsl:attribute name="data-next" select="@next"/>
			</xsl:if>
			<xsl:if test="@prev">
				<xsl:attribute name="data-prev" select="@prev"/>
			</xsl:if>
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:if test="@anchored">
				<xsl:attribute name="data-anchored" select="@anchored"/>
			</xsl:if>
			<xsl:apply-templates/>
		</span>
	</xsl:template>

	<xsl:template match="note[descendant::ptr]"/>

	<xsl:template match="standOff/note">
		<xsl:text>&#xa;</xsl:text>
		<span class="tei-note">
			<xsl:if test="@resp">
				<xsl:attribute name="data-resp" select="@resp"/>
			</xsl:if>
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:apply-templates/>
		</span>
		<xsl:text>&#xa;</xsl:text>
	</xsl:template>

	<xsl:template match="milestone[@spanTo]">
		<!-- no children -->
		<xsl:text>&#xa;</xsl:text>
		<span class="tei-milestone">
			<xsl:if test="@xml:id">
				<xsl:attribute name="id" select="@xml:id"/>
			</xsl:if>
			<xsl:if test="@unit">
				<xsl:attribute name="data-unit" select="@unit"/>
			</xsl:if>
			<xsl:if test="@resp">
				<xsl:attribute name="data-resp" select="@resp"/>
			</xsl:if>
			<xsl:attribute name="data-spanTo" select="@spanTo"/>
			<xsl:apply-templates select="//note[substring(@target, 2) = current()/@xml:id]" mode="getNote"/>
		</span>
	</xsl:template>

	<xsl:template match="milestone[not(@spanTo)]">
		<!-- no children -->
		<xsl:text>&#xa;</xsl:text>
		<span class="tei-milestone">
			<xsl:if test="@xml:id">
				<xsl:attribute name="id" select="@xml:id"/>
			</xsl:if>
			<xsl:if test="@unit">
				<xsl:attribute name="data-unit" select="@unit"/>
			</xsl:if>
		</span>
	</xsl:template>

	<xsl:template match="ptr">
		<!-- @target -->
		<span class="tei-ptr" data-target="{@target}">
			<xsl:apply-templates select="id(substring(current()/@target, 2))"/>
		</span>
	</xsl:template>

	<xsl:template match="ref">
		<!-- @target -->
		<a class="tei-ref" href="{@target}">
			<xsl:apply-templates/>
		</a>
	</xsl:template>

	<xsl:template match="name">
		<!-- @type -->
		<!-- @ref -->
		<!-- tagging ist noch zu überarbeiten -->
		<span class="tei-name">
			<xsl:if test="@type">
				<xsl:attribute name="data-type" select="@type"/>
			</xsl:if>
			<xsl:if test="@ref">
				<xsl:attribute name="data-ref" select="@ref"/>
			</xsl:if>
			<xsl:apply-templates/>
		</span>
	</xsl:template>


	<!-- XML Identity transform -->
	<xsl:template match="@* | node()">
		<xsl:copy>
			<xsl:apply-templates select="@* | node()"/>
		</xsl:copy>
	</xsl:template>

</xsl:stylesheet>
