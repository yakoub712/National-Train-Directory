<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:output method="html" encoding="UTF-8" indent="yes"/>

    <xsl:template match="/">
        <html>
            <head>
                <title>Railway Transport Schedule</title>
                <style>
                    body { 
                        font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
                        background-color: #f4f7f6; 
                        color: #333; 
                        margin: 0; 
                        padding: 20px; 
                    }
                    h1 { 
                        text-align: center; 
                        color: #2c3e50; 
                        border-bottom: 2px solid #3498db; 
                        padding-bottom: 10px; 
                    }
                    .line-container { 
                        background: #fff; 
                        margin: 20px auto; 
                        padding: 20px 30px; 
                        border-radius: 8px; 
                        box-shadow: 0 4px 6px rgba(0,0,0,0.1); 
                        max-width: 1000px; 
                    }
                    h2 { 
                        color: #2980b9; 
                        margin-top: 0; 
                        border-bottom: 1px solid #eee;
                        padding-bottom: 10px;
                    }
                    table { 
                        width: 100%; 
                        border-collapse: collapse; 
                        margin-top: 15px; 
                    }
                    th, td { 
                        padding: 12px; 
                        text-align: center; 
                        border-bottom: 1px solid #ddd; 
                    }
                    th { 
                        background-color: #3498db; 
                        color: white; 
                        text-transform: uppercase; 
                        font-size: 14px; 
                    }
                    tr:hover { 
                        background-color: #f1f1f1; 
                    }
                    .class-info { 
                        display: flex; 
                        flex-direction: column; 
                        align-items: center;
                        gap: 6px; 
                    }
                    .class-badge { 
                        background: #e8f4f8; 
                        border: 1px solid #bce8f1; 
                        padding: 4px 8px; 
                        border-radius: 4px; 
                        font-size: 13px; 
                        font-weight: 500;
                        min-width: 120px;
                    }
                    .vip { 
                        background: #fcf8e3; 
                        border-color: #faebcc; 
                        color: #8a6d3b; 
                    }
                </style>
            </head>
            <body>
                <h1>National Train Schedule</h1>
                
                <!-- Loop through each line -->
                <xsl:for-each select="transport/lines/line">
                    
                    <!-- Store Departure and Arrival Station IDs -->
                    <xsl:variable name="depId" select="@departure"/>
                    <xsl:variable name="arrId" select="@arrival"/>
                    
                    <!-- Fetch the names of the stations by matching IDs with the station list -->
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
                                <!-- Loop through trips for the current line -->
                                <xsl:for-each select="trips/trip">
                                    <tr>
                                        <td><strong><xsl:value-of select="@code"/></strong></td>
                                        <td><xsl:value-of select="@type"/></td>
                                        <td><xsl:value-of select="schedule/@departure"/></td>
                                        <td><xsl:value-of select="schedule/@arrival"/></td>
                                        <td><xsl:value-of select="days"/></td>
                                        <td>
                                            <div class="class-info">
                                                <!-- Loop through all classes available for this specific trip -->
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
