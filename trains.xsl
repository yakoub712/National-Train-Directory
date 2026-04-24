<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:output method="html" encoding="UTF-8" indent="yes"/>

    <xsl:template match="/">
        <html>
            <head>
                <title>Railway Transport Schedule</title>
                <link rel="stylesheet" href="/static/xsl_style.css"/>
            </head>
            <body>
                <h1>National Train Schedule</h1>
                
                
                <xsl:for-each select="transport/lines/line">
                    
                    
                    <xsl:variable name="depId" select="@departure"/>
                    <xsl:variable name="arrId" select="@arrival"/>
                    
                    
                    <xsl:variable name="depCity" select="/transport/stations/station[@id=$depId]/@name"/>
                    <xsl:variable name="arrCity" select="/transport/stations/station[@id=$arrId]/@name"/>
                    
                    <div class="line-container">
                        <h2>Line <xsl:value-of select="@code"/>: <xsl:value-of select="$depCity"/> To <xsl:value-of select="$arrCity"/></h2>
                        
                        <table>
                            <thead>
                                <tr>
                                    <th>Trip Code</th>
                                    <th>Train Type</th>
                                    <th>Departure Schedule</th>
                                    <th>Arrival Schedule</th>
                                    <th>Operating Days</th>
                                    <th>Classes &amp; Prices</th>
                                </tr>
                            </thead>
                            <tbody>
                                
                                <xsl:for-each select="trips/trip">
                                    <tr>
                                        <td><strong><xsl:value-of select="@code"/></strong></td>
                                        <td><xsl:value-of select="@type"/></td>
                                        <td><xsl:value-of select="schedule/@departure"/></td>
                                        <td><xsl:value-of select="schedule/@arrival"/></td>
                                        <td><xsl:value-of select="days"/></td>
                                        <td>
                                            <div class="class-info">
                                                
                                                <xsl:for-each select="class">
                                                    <span>
                                                        <xsl:attribute name="class">
                                                            <xsl:choose>
                                                                <xsl:when test="@type = 'VIP'">class-badge vip</xsl:when>
                                                                <xsl:otherwise>class-badge</xsl:otherwise>
                                                            </xsl:choose>
                                                        </xsl:attribute>
                                                        <xsl:value-of select="@type"/> - <xsl:value-of select="@price"/> DZD
                                                    </span>
                                                </xsl:for-each>
                                            </div>
                                        </td>
                                    </tr>
                                </xsl:for-each>
                            </tbody>
                        </table>
                    </div>
                </xsl:for-each>
                
            </body>
        </html>
    </xsl:template>
</xsl:stylesheet>
