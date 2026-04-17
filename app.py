from flask import Flask, render_template, request, Response
import xml.etree.ElementTree as ET
from xml.dom import minidom
import os

app = Flask(__name__)

# Helper function to get the absolute path for XML/XSL
def get_file_path(filename):
    return os.path.join(os.path.dirname(__file__), filename)

@app.route('/')
def index():
    xml_path = get_file_path('transport.xml')
    try:
        tree = ET.parse(xml_path)
        root = tree.getroot()
    except Exception as e:
        return f"<h1>Error loading XML file: {e}</h1>", 500

    # Dictionary to store station names by their ID
    stations = {}
    for station in root.findall('.//stations/station'):
        stations[station.get('id')] = station.get('name')

    all_trips = []
    
    # Extract lists for dropdowns
    stations_list = sorted(list(stations.values()))
    types_list = sorted(list(set([t.get('type') for t in root.findall('.//trips/trip')])))

    # --- ElementTree Statistics Calculations ---
    type_counts = {}
    line_stats = []

    for line in root.findall('.//lines/line'):
        l_code = line.get('code')
        l_dep_city = stations.get(line.get('departure'), 'Unknown')
        l_arr_city = stations.get(line.get('arrival'), 'Unknown')
        
        cheapest_trip = None
        cheapest_price = float('inf')
        most_expensive_trip = None
        most_expensive_price = float('-inf')

        for trip in line.findall('.//trips/trip'):
            t_code = trip.get('code')
            t_type = trip.get('type')
            
            # Count the number of trips per train type
            type_counts[t_type] = type_counts.get(t_type, 0) + 1
            
            # Find cheapest / most expensive trip inside this line
            for ticket_class in trip.findall('class'):
                price = float(ticket_class.get('price'))
                
                if price < cheapest_price:
                    cheapest_price = price
                    cheapest_trip = t_code
                
                if price > most_expensive_price:
                    most_expensive_price = price
                    most_expensive_trip = t_code
                    
        if cheapest_price != float('inf'):
            line_stats.append({
                'line_code': l_code,
                'route': f"{l_dep_city} ? {l_arr_city}",
                'cheapest_trip': cheapest_trip,
                'cheapest_price': cheapest_price,
                'expensive_trip': most_expensive_trip,
                'expensive_price': most_expensive_price
            })

    # Get the search query and filters from the URL (if any)
    search_query = request.args.get('search', '').strip().upper()
    filter_dep = request.args.get('departure', '')
    filter_arr = request.args.get('arrival', '')
    filter_type = request.args.get('type', '')
    filter_price = request.args.get('max_price', '').strip()
    
    try:
        max_price_val = float(filter_price) if filter_price else None
    except ValueError:
        max_price_val = None

    # Iterate through all lines
    for line in root.findall('.//lines/line'):
        departure_city = stations.get(line.get('departure'), 'Unknown')
        arrival_city = stations.get(line.get('arrival'), 'Unknown')

        for trip in line.findall('.//trips/trip'):
            trip_code = trip.get('code')
            trip_type = trip.get('type')
            
            # Use partial matching for search
            if search_query and search_query not in trip_code.upper():
                continue
            if filter_dep and filter_dep != departure_city:
                continue
            if filter_arr and filter_arr != arrival_city:
                continue
            if filter_type and filter_type != trip_type:
                continue

            classes = []
            min_price_in_trip = float('inf')
            
            for ticket_class in trip.findall('class'):
                price_val = float(ticket_class.get('price'))
                if price_val < min_price_in_trip:
                    min_price_in_trip = price_val
                
                classes.append({
                    'type': ticket_class.get('type'),
                    'price': ticket_class.get('price')
                })
                
            # Filter by max price
            if max_price_val is not None and min_price_in_trip > max_price_val:
                continue

            # We want to display only the classes that are within the max_price if max_price is set
            if max_price_val is not None:
                filtered_classes = [c for c in classes if float(c['price']) <= max_price_val]
            else:
                filtered_classes = classes

            trip_data = {
                'line_code': line.get('code'),
                'departure_city': departure_city,
                'arrival_city': arrival_city,
                'trip_code': trip_code,
                'type': trip.get('type'),
                'schedule_departure': trip.find('schedule').get('departure'),
                'schedule_arrival': trip.find('schedule').get('arrival'),
                'days': trip.find('days').text,
                'classes': filtered_classes
            }

            all_trips.append(trip_data)

    return render_template(
        'index.html', 
        trips=all_trips, 
        search_query=search_query,
        stations_list=stations_list,
        types_list=types_list,
        filter_dep=filter_dep,
        filter_arr=filter_arr,
        filter_type=filter_type,
        filter_price=filter_price,
        type_counts=type_counts,
        line_stats=line_stats
    )

@app.route('/trip/<trip_code>')
def trip_details(trip_code):
    xml_path = get_file_path('transport.xml')
    try:
        doc = minidom.parse(xml_path)
    except Exception as e:
        return f"<h1>Error loading XML file: {e}</h1>", 500

    stations = {}
    for station in doc.getElementsByTagName('station'):
        stations[station.getAttribute('id')] = station.getAttribute('name')

    trip_info = None

    for line in doc.getElementsByTagName('line'):
        line_code = line.getAttribute('code')
        departure_city = stations.get(line.getAttribute('departure'), 'Unknown')
        arrival_city = stations.get(line.getAttribute('arrival'), 'Unknown')

        for trip in line.getElementsByTagName('trip'):
            if trip.getAttribute('code').upper() == trip_code.upper():
                
                schedule_nodes = trip.getElementsByTagName('schedule')
                if not schedule_nodes: continue
                schedule_node = schedule_nodes[0]
                
                days_nodes = trip.getElementsByTagName('days')
                days_text = ""
                if days_nodes and days_nodes[0].firstChild:
                    days_text = days_nodes[0].firstChild.nodeValue

                trip_info = {
                    'line_code': line_code,
                    'departure_city': departure_city,
                    'arrival_city': arrival_city,
                    'trip_code': trip.getAttribute('code'),
                    'type': trip.getAttribute('type'),
                    'schedule_departure': schedule_node.getAttribute('departure'),
                    'schedule_arrival': schedule_node.getAttribute('arrival'),
                    'days': days_text,
                    'classes': []
                }

                for ticket_class in trip.getElementsByTagName('class'):
                    trip_info['classes'].append({
                        'type': ticket_class.getAttribute('type'),
                        'price': ticket_class.getAttribute('price')
                    })
                break 
            
        if trip_info:
            break

    return render_template('trip_details.html', trip=trip_info)

# Serve raw XML so XSLT works natively in browser over HTTP
@app.route('/raw')
def serve_xml():
    xml_path = get_file_path('transport.xml')
    try:
        with open(xml_path, 'r', encoding='utf-8') as f:
            xml_data = f.read()
        return Response(xml_data, mimetype='application/xml')
    except Exception as e:
        return f"XML not found: {e}", 404

# Serve the XSLT file to the browser
@app.route('/trains.xsl')
def serve_xsl():
    xsl_path = get_file_path('trains.xsl')
    try:
        with open(xsl_path, 'r', encoding='utf-8') as f:
            xsl_data = f.read()
        return Response(xsl_data, mimetype='application/xml')
    except Exception as e:
        return f"XSLT not found: {e}", 404

if __name__ == '__main__':
    app.run(debug=True)
