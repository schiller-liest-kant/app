<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
	xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:tei="http://www.tei-c.org/ns/1.0"
	xpath-default-namespace="http://www.tei-c.org/ns/1.0" xmlns="http://www.w3.org/1999/xhtml"
	exclude-result-prefixes="xs tei">

	<xsl:variable name="src" select="/"/>
	<xsl:variable name="frame" select="document('frame.html')"/>

	<xsl:template match="/">
		<xsl:result-document indent="no" omit-xml-declaration="yes" method="xhtml"
			byte-order-mark="no" href="distkant.html" encoding="UTF-8">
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
						<xsl:sequence select="$frame/*:html/*:body/*:nav[@id = 'nav-site']"/>
					</nav>
					<main>
						<div>
							<xsl:call-template name="allPages"/>
						</div>
						<div>
							<xsl:call-template name="allNotes"/>
						</div>
					</main>
					<xsl:text>&#xa;</xsl:text>
					<xsl:sequence select="$frame/*:html/*:body/*:footer"/>
					<xsl:text>&#xa;</xsl:text>
					<xsl:sequence select="$frame/*:html/*:body/*:script"/>
				</body>
			</html>
		</xsl:result-document>
	</xsl:template>

	<!-- TEI elements -->

	<xsl:template match="note[@resp='#FS']" mode="collect-notes">
		<xsl:copy-of select="."/>
		<xsl:apply-templates select="following-sibling::*[1][self::note[@resp='#FS']]" mode="collect-notes"/>
	</xsl:template>

	<xsl:template name="allPages">
		<xsl:for-each select="//pb">
			<xsl:variable name="pageNotes">
				<xsl:apply-templates select="following-sibling::*[1][self::note[@resp='#FS']]"
					mode="collect-notes"/>
			</xsl:variable>
			<xsl:element name="span">
				<xsl:attribute name="title" select="@n"/>
				<xsl:attribute name="class">
					<xsl:choose>
						<xsl:when test="$pageNotes/note[@hand = '#FS3']">
							<xsl:text>notesFS3</xsl:text>
						</xsl:when>
						<xsl:when test="$pageNotes/note[@hand = '#FS1']">
							<xsl:text>notesFS1</xsl:text>
						</xsl:when>
						<xsl:when test="$pageNotes/note[@hand = '#FS2']">
							<xsl:text>notesFS2</xsl:text>
						</xsl:when>
						<xsl:otherwise>
							<xsl:text>notesFS0</xsl:text>
						</xsl:otherwise>
					</xsl:choose>
				</xsl:attribute>
				<xsl:variable select="count($pageNotes/note)" name="countNote"/>
				<xsl:choose>
					<xsl:when test="$countNote = 0">
						<xsl:text>█</xsl:text>
					</xsl:when>
					<xsl:when test="$countNote = 1">
						<xsl:text>▓</xsl:text>
					</xsl:when>
					<xsl:when test="$countNote = 2">
						<xsl:text>▒</xsl:text>
					</xsl:when>
					<xsl:otherwise>
						<xsl:text>░</xsl:text>
					</xsl:otherwise>
				</xsl:choose>
			</xsl:element>
			<xsl:if test="number(@facs) mod 2 = 1">
				<xsl:text> </xsl:text>
			</xsl:if>
			<xsl:if test="number(@facs) mod 40 = 39">
				<br/>
				<xsl:text>&#xa;</xsl:text>
			</xsl:if>
		</xsl:for-each>
	</xsl:template>

	<xsl:template name="allNotes">
		<table>
			<th>Text</th>
			<th>Stift</th>
			<th>Gestalt</th>
			<th>Stelle</th>
			<th>Bezüge</th>
			<xsl:for-each select="//text//note[@resp = '#FS']">
				<tr>
					<td>
						<xsl:value-of select="text()"/>
					</td>
					<td>
						<xsl:value-of select="id(substring(@hand, 2))/@medium"/>
					</td>
					<td>
						<xsl:value-of select="@rend"/>
					</td>
					<td>
						<xsl:value-of select="@place"/>
					</td>
					<td>
						<xsl:value-of select="@target"/>
					</td>
				</tr>
			</xsl:for-each>
		</table>
	</xsl:template>

</xsl:stylesheet>
