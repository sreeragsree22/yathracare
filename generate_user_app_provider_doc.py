# -*- coding: utf-8 -*-
"""
Generator script to produce Yathra_Care_User_App_Provider_Details_and_APIs.docx
"""

import os
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import parse_xml
from docx.oxml.ns import nsdecls

def set_cell_background(cell, fill_hex):
    tcPr = cell._element.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=100, bottom=100, left=150, right=150):
    tcPr = cell._element.get_or_add_tcPr()
    tcMar = parse_xml(f'<w:tcMar {nsdecls("w")}><w:top w:w="{top}" w:type="dxa"/><w:bottom w:w="{bottom}" w:type="dxa"/><w:left w:w="{left}" w:type="dxa"/><w:right w:w="{right}" w:type="dxa"/></w:tcMar>')
    tcPr.append(tcMar)

def add_code_block(doc, text):
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    cell = table.rows[0].cells[0]
    cell.width = Inches(6.5)
    set_cell_background(cell, "F8FAFC")
    set_cell_margins(cell, top=120, bottom=120, left=160, right=160)
    p = cell.paragraphs[0]
    p.paragraph_format.space_before = Pt(2)
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.line_spacing = 1.15
    run = p.add_run(text)
    run.font.name = "Consolas"
    run.font.size = Pt(8.5)
    run.font.color.rgb = RGBColor(15, 23, 42)
    doc.add_paragraph()

def create_styled_table(doc, headers, data, col_widths=None):
    table = doc.add_table(rows=len(data) + 1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False

    hdr_cells = table.rows[0].cells
    for i, header_text in enumerate(headers):
        hdr_cells[i].text = header_text
        set_cell_background(hdr_cells[i], "0F172A")
        set_cell_margins(hdr_cells[i], top=140, bottom=140, left=180, right=180)
        p = hdr_cells[i].paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        for run in p.runs:
            run.font.bold = True
            run.font.size = Pt(9.5)
            run.font.color.rgb = RGBColor(255, 255, 255)
            run.font.name = "Arial"

    for r_idx, row_data in enumerate(data):
        row_cells = table.rows[r_idx + 1].cells
        bg_color = "F8FAFC" if r_idx % 2 == 1 else "FFFFFF"
        for c_idx, cell_value in enumerate(row_data):
            row_cells[c_idx].text = str(cell_value)
            set_cell_background(row_cells[c_idx], bg_color)
            set_cell_margins(row_cells[c_idx], top=100, bottom=100, left=150, right=150)
            p = row_cells[c_idx].paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            for run in p.runs:
                run.font.size = Pt(9.0)
                run.font.color.rgb = RGBColor(30, 41, 59)
                run.font.name = "Arial"

    if col_widths:
        for row in table.rows:
            for idx, width in enumerate(col_widths):
                row.cells[idx].width = width

    doc.add_paragraph()

def build_doc():
    doc = Document()

    for section in doc.sections:
        section.top_margin = Inches(0.8)
        section.bottom_margin = Inches(0.8)
        section.left_margin = Inches(0.8)
        section.right_margin = Inches(0.8)

    # Document Header
    p_title = doc.add_paragraph()
    p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_title = p_title.add_run("Yathra Care User Application\nProvider Details & Discovery API Specification")
    r_title.font.name = "Arial"
    r_title.font.size = Pt(20)
    r_title.font.bold = True
    r_title.font.color.rgb = RGBColor(15, 23, 42)

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_sub = p_sub.add_run("Complete UI Data Analysis, GET & POST API Contracts, and Request/Response Specifications\nTarget: Flutter User App (yathracare-user) & Laravel API Backend (yathra_care)\nDate: October 2026")
    r_sub.font.name = "Arial"
    r_sub.font.size = Pt(11)
    r_sub.font.italic = True
    r_sub.font.color.rgb = RGBColor(100, 116, 139)

    doc.add_paragraph()

    # SECTION 1: Architectural Analysis
    h1 = doc.add_heading("1. Analysis of User App Provider Details UI & Requirements", level=1)
    h1.runs[0].font.name = "Arial"
    h1.runs[0].font.color.rgb = RGBColor(15, 23, 42)

    p_desc = doc.add_paragraph(
        "Based on deep inspection of the Flutter User App codebase (features/workshops, features/towing, "
        "features/rentals, features/mechanics, features/drivers, features/fuel, features/ev_charging, etc.), "
        "the User App displays rich provider and branch profiles across multiple key sections:"
    )

    p_points = doc.add_paragraph()
    p_points.add_run("1. Provider Identity & Verification: ").bold = True
    p_points.add_run("Provider name, business logo, verification badge (is_verified), emergency tag, and 24x7 badge.\n")
    p_points.add_run("2. Dynamic Banner & Photos Gallery: ").bold = True
    p_points.add_run("Main business facade photo and a carousel list of high-resolution workshop/work photos.\n")
    p_points.add_run("3. Ratings, Total Reviews & Social Proof: ").bold = True
    p_points.add_run("Average rating (out of 5.0 or 10.0), total review count, customer count ('250+ Customers'), and star breakdown bar graphs (5★ to 1★).\n")
    p_points.add_run("4. Location, Geo-Distance & ETA: ").bold = True
    p_points.add_run("Exact branch address, distance in kilometers ('1.8 km away'), and estimated arrival time ('15-20 mins').\n")
    p_points.add_run("5. Interactive Action Triggers: ").bold = True
    p_points.add_run("Call button (opens dialer), Directions button (opens Google Maps with lat/lng), and WhatsApp chat button.\n")
    p_points.add_run("6. Services Offered & Vehicle Supported: ").bold = True
    p_points.add_run("List of catalog services with custom SVG icons (e.g. AC Repair, Engine, Battery, Towing), and supported vehicle types (Two-Wheeler, Four-Wheeler, Commercial, Heavy).\n")
    p_points.add_run("7. Supported Brand Logos: ").bold = True
    p_points.add_run("Brand icons grid (Suzuki, Tata, Honda, Toyota, BMW, Hyundai, etc.).\n")
    p_points.add_run("8. Operational Timings & Payment: ").bold = True
    p_points.add_run("Working days ('Mon - Sat'), working hours ('08:00 AM - 08:00 PM'), open/closed status indicator, and accepted payment modes (UPI, Cash, Card).\n")
    p_points.add_run("9. Customer Reviews & Submission: ").bold = True
    p_points.add_run("Recent customer reviews preview, full paginated reviews list, and Write Review POST submission.")

    # SECTION 2: Master API Summary Matrix
    doc.add_heading("2. Master User App Provider API Matrix (GET & POST)", level=1)
    headers = ["Service Category", "Method", "API Endpoint", "Description"]
    data = [
        # Discovery APIs
        ["Global Services", "GET", "/api/services/categories", "Fetch root service categories for home & search"],
        ["Workshops", "GET", "/api/user/workshops", "Discover nearby workshops with filters & lat/lng"],
        ["Workshops", "GET", "/api/user/workshops/{id}", "Get full workshop profile, photos, services, timings"],
        ["Mechanics", "GET", "/api/user/mechanics", "Discover individual mechanics with specialization & status"],
        ["Mechanics", "GET", "/api/user/mechanics/{id}", "Get mechanic profile, experience, skills, ratings"],
        ["Towing", "GET", "/api/user/towing", "List emergency towing services with vehicle pricing matrix"],
        ["Rentals", "GET", "/api/user/rentals/providers", "List rental vehicle hubs, available cars/bikes & rates"],
        ["Fuel Delivery", "GET", "/api/user/fuel/stations", "Find fuel delivery stations and on-demand tankers"],
        ["EV Charging", "GET", "/api/user/ev-charging", "Locate charging hubs, port types (CCS2/Type 2) & status"],
        ["Doorstep / Care", "GET", "/api/user/vehicle-care", "Find vehicle wash, detailing & doorstep service hubs"],
        ["Drivers", "GET", "/api/user/drivers", "List licensed on-demand & permanent drivers"],
        # User Action & Review APIs (POST)
        ["Customer Reviews", "GET", "/api/providers/{providerId}/reviews", "Paginated reviews list and rating breakdown"],
        ["Customer Reviews", "POST", "/api/providers/{providerId}/reviews", "Submit a review & rating for a provider"],
        ["SOS Emergency", "POST", "/api/user/sos/alert", "Broadcast GPS SOS to nearest emergency providers"],
        ["Booking / Contact", "POST", "/api/user/bookings/create", "Book appointment or request doorstep service"],
    ]
    create_styled_table(doc, headers, data, [Inches(1.5), Inches(0.9), Inches(2.2), Inches(2.4)])

    # SECTION 3: Detailed GET APIs Specifications
    doc.add_heading("3. Detailed GET API Specifications (Provider Discovery & Details)", level=1)

    # 3.1 Workshops List
    doc.add_heading("3.1 GET /api/user/workshops (Nearby Workshops Discovery)", level=2)
    doc.add_paragraph("Used by: FindWorkshopScreen to show list and map view of workshops sorted by proximity.")
    add_code_block(doc, """// Request: GET /api/user/workshops?latitude=9.9816&longitude=76.2999&radius=15&vehicle_type=car&category=All&search=manoda
// Query Parameters:
// - latitude (float, optional): User current latitude
// - longitude (float, optional): User current longitude
// - radius (int, optional): Search radius in KM (Default: 10)
// - vehicle_type (string, optional): 'car', 'bike', 'commercial'
// - category (string, optional): 'Tyre', 'Electrical', 'AC', 'Battery', 'All'
// - search (string, optional): Search keyword

// Response 200 OK:
{
  "success": true,
  "data": [
    {
      "id": "branch_1792757021_504",
      "provider_id": 30,
      "name": "Manoda Auto Service",
      "image_path": "http://localhost/storage/provider_photos/main/workshop_main.jpg",
      "is_verified": true,
      "rating": 4.8,
      "review_count": 128,
      "is_open": true,
      "services_offered": "General Service, Engine Repair, Tyre Service, Electrical",
      "location_text": "Vengode, TVM, Kerala - 695015",
      "latitude": 9.9816,
      "longitude": 76.2999,
      "distance_km": 2.4,
      "distance_text": "2.4 km away",
      "eta_text": "15-20 mins",
      "phone_number": "+919876543210",
      "whatsapp_number": "+919876543210",
      "starting_price": 499.0
    }
  ]
}""")

    # 3.2 Workshop Details
    doc.add_heading("3.2 GET /api/user/workshops/{id} (Single Workshop Detail Profile)", level=2)
    doc.add_paragraph("Used by: WorkshopDetailsScreen to render full details, gallery banners, brands, staff count, and working hours.")
    add_code_block(doc, """// Request: GET /api/user/workshops/branch_1792757021_504
// Path Parameter:
// - id (string/int): Branch ID or Provider ID

// Response 200 OK:
{
  "success": true,
  "data": {
    "id": "branch_1792757021_504",
    "provider_id": 30,
    "name": "Manoda Auto Service",
    "owner_name": "John Doe",
    "is_verified": true,
    "rating": 4.8,
    "review_count": 128,
    "customer_count_text": "250+ Customers",
    "is_open": true,
    "photos": [
      "http://localhost/storage/provider_photos/main/workshop_main.jpg",
      "http://localhost/storage/provider_photos/work/photo_1.jpg",
      "http://localhost/storage/provider_photos/work/photo_2.jpg"
    ],
    "services_offered": [
      {
        "id": 1,
        "title": "AC Repair",
        "description": "Comprehensive AC diagnosis & cooling gas refill",
        "icon_svg": "assets/icons/ac.svg",
        "price": 899.0
      },
      {
        "id": 2,
        "title": "Engine Repair",
        "description": "Full engine scan, timing belt, and overhaul",
        "icon_svg": "assets/icons/engine.svg",
        "price": 1499.0
      }
    ],
    "vehicle_categories": [
      "Two Wheeler / Bike",
      "Four Wheeler / Car",
      "Commercial Vehicle"
    ],
    "brands_supported": [
      {"name": "Suzuki", "logo": "assets/icons/suzuki.png"},
      {"name": "Tata", "logo": "assets/icons/tata.png"},
      {"name": "Honda", "logo": "assets/icons/honda.png"},
      {"name": "Toyota", "logo": "assets/icons/toyota.png"},
      {"name": "BMW", "logo": "assets/icons/bmw.png"}
    ],
    "about": "Manoda Auto Service is a trusted multi-brand workshop. We provide authorized repairs with certified technicians and genuine spare parts.",
    "working_days": "Mon - Sun",
    "working_hours": "08:00 AM - 08:00 PM",
    "payment_methods": "UPI, Cash, Card",
    "technicians_count": 8,
    "experience_years": 5,
    "location": {
      "address": "123 MG Road, Vengode, Trivandrum, Kerala",
      "city": "Trivandrum",
      "pincode": "695015",
      "latitude": 9.9816,
      "longitude": 76.2999
    },
    "contact": {
      "phone": "+919876543210",
      "whatsapp": "+919876543210",
      "email": "contact@manodaauto.com"
    },
    "ratings_breakdown": {
      "5_star": 0.96,
      "4_star": 0.03,
      "3_star": 0.01,
      "2_star": 0.00,
      "1_star": 0.00
    }
  }
}""")

    # 3.3 Towing Services
    doc.add_heading("3.3 GET /api/user/towing (Emergency Towing & Roadside Recovery)", level=2)
    doc.add_paragraph("Used by: TowingServiceDetailsScreen with dynamic vehicle pricing matrix (Sedan, SUV, Luxury, Heavy).")
    add_code_block(doc, """// Request: GET /api/user/towing?latitude=8.5241&longitude=76.9366
// Response 200 OK:
{
  "success": true,
  "data": [
    {
      "id": "tow_1",
      "provider_id": 35,
      "name": "FastTow Services",
      "image_path": "http://localhost/storage/provider_photos/main/towing_main.jpg",
      "rating": 4.9,
      "review_count": 240,
      "distance_text": "1.8 km Away",
      "location_text": "Athani Lane, Venjaramoodu, Kerala - 695015",
      "phone_number": "+919847583920",
      "is_available": true,
      "is_24x7": true,
      "service_area": "15km",
      "starting_price": 799.0,
      "vehicle_prices": {
        "Hatchback": 799.0,
        "Sedan": 999.0,
        "SUV": 1299.0,
        "Luxury": 1699.0,
        "Heavy Vehicle": 1899.0
      },
      "services_offered": ["Car Towing", "Bike Recovery", "Accident Recovery"],
      "trust_badges": ["24/7 Live Support", "Cash/Card/UPI", "No Hidden Charges"],
      "highlights": ["Certified Drivers", "GPS Live Tracking", "Transparent Pricing"]
    }
  ]
}""")

    # 3.4 Mechanics List & Profile
    doc.add_heading("3.4 GET /api/user/mechanics (On-Demand Roadside Mechanics)", level=2)
    doc.add_paragraph("Used by: FindMechanicScreen and MechanicProfileScreen for real-time technician discovery.")
    add_code_block(doc, """// Request: GET /api/user/mechanics?latitude=8.5241&longitude=76.9366&specialization=Engine
// Response 200 OK:
{
  "success": true,
  "data": [
    {
      "id": "m1",
      "name": "Rohit Shankar",
      "photo_path": "http://localhost/storage/avatars/mechanic_rohit.jpg",
      "rating": 4.8,
      "review_count": 128,
      "experience_years": 6,
      "jobs_completed": 150,
      "specialization": "Engine Repair, AC, Tyre",
      "skills_list": ["Engine Repair", "AC", "Tyre Repair", "Electrical"],
      "is_available": true,
      "eta_text": "15-20 mins",
      "distance_text": "2.4 km away",
      "phone_number": "+919876543210"
    }
  ]
}""")

    # 3.5 Customer Reviews List
    doc.add_heading("3.5 GET /api/providers/{providerId}/reviews (Customer Ratings & Reviews)", level=2)
    doc.add_paragraph("Used by: CustomerReviewsScreen and YourReviewsScreen.")
    add_code_block(doc, """// Request: GET /api/providers/30/reviews?page=1
// Path Parameter: providerId (e.g., 30)

// Response 200 OK:
{
  "success": true,
  "data": {
    "provider_id": 30,
    "business_name": "Manoda Auto Service",
    "average_rating": 4.8,
    "total_reviews": 128,
    "reviews": [
      {
        "id": 14,
        "customer_name": "Alex Thomas",
        "rating": 5,
        "review_text": "The service was excellent and the staff were polite and helpful.",
        "created_at": "2026-10-20T10:15:30Z",
        "booking_reference": "BK-98214"
      }
    ],
    "pagination": {
      "current_page": 1,
      "last_page": 9,
      "per_page": 15,
      "total": 128
    }
  }
}""")

    # SECTION 4: Detailed POST APIs Specifications
    doc.add_heading("4. Detailed POST API Specifications (User Actions & Transactions)", level=1)

    # 4.1 Submit Review POST
    doc.add_heading("4.1 POST /api/providers/{providerId}/reviews (Submit Review)", level=2)
    doc.add_paragraph("Used by: WriteReviewCardWidget to post a verified customer review.")
    add_code_block(doc, """// Endpoint: POST /api/providers/{providerId}/reviews
// Headers:
Authorization: Bearer <user_token>
Content-Type: application/json
Accept: application/json

// Request Body:
{
  "rating": 5,
  "review_text": "Super fast roadside assistance! Replaced my punctured tyre in under 20 minutes.",
  "customer_name": "Arjun Kumar",
  "booking_reference": "BK-98214"
}

// Validation Rules:
// - rating: required | integer | min:1 | max:10
// - review_text: nullable | string | max:1000
// - customer_name: nullable | string | max:255
// - booking_reference: nullable | string (duplicate check enforced per booking)

// Response 201 Created:
{
  "success": true,
  "message": "Thank you for submitting your review.",
  "data": {
    "id": 15,
    "provider_id": 30,
    "rating": 5,
    "review_text": "Super fast roadside assistance! Replaced my punctured tyre in under 20 minutes.",
    "customer_name": "Arjun Kumar",
    "booking_reference": "BK-98214",
    "created_at": "2026-10-30T10:20:00Z",
    "provider_average_rating": 4.82,
    "provider_total_reviews": 129
  }
}""")

    # 4.2 SOS Emergency Alert POST
    doc.add_heading("4.2 POST /api/user/sos/alert (Trigger Live SOS Emergency Broadcast)", level=2)
    doc.add_paragraph("Used by: SosEmergencyScreen to broadcast vehicle breakdown or accident alert to nearby verified towing & ambulance providers.")
    add_code_block(doc, """// Endpoint: POST /api/user/sos/alert
// Headers:
Authorization: Bearer <user_token>
Content-Type: application/json

// Request Body:
{
  "latitude": 9.9816,
  "longitude": 76.2999,
  "location_address": "Near Technopark Phase 3, Kazhakkoottam, Kerala",
  "emergency_type": "accident", // Options: 'accident', 'breakdown', 'medical', 'puncture'
  "vehicle_details": {
    "vehicle_number": "KL-01-CB-2024",
    "model": "Hyundai i20",
    "vehicle_type": "car"
  },
  "emergency_contact_notified": true
}

// Response 200 OK:
{
  "success": true,
  "message": "SOS emergency alert dispatched successfully to 4 nearest verified providers and emergency services.",
  "data": {
    "alert_id": "SOS-987213",
    "status": "DISPATCHED",
    "notified_providers_count": 4,
    "nearest_provider": {
      "name": "FastTow 24/7 Recovery",
      "distance_km": 1.2,
      "eta_mins": 10,
      "phone": "+919847583920"
    }
  }
}""")

    # 4.3 Create Booking POST
    doc.add_heading("4.3 POST /api/user/bookings/create (Book Service / Request Assistance)", level=2)
    doc.add_paragraph("Used by: Service detail screens when user schedules service, doorstep inspection, or emergency booking.")
    add_code_block(doc, """// Endpoint: POST /api/user/bookings/create
// Headers:
Authorization: Bearer <user_token>
Content-Type: application/json

// Request Body:
{
  "provider_id": 30,
  "branch_id": "branch_1792757021_504",
  "service_category": "workshop",
  "service_ids": [1, 2],
  "booking_date": "2026-11-02",
  "booking_time_slot": "10:00 AM - 12:00 PM",
  "service_mode": "doorstep", // Options: 'doorstep', 'pickup', 'visit_center'
  "customer_name": "Arjun Kumar",
  "customer_phone": "+919769843721",
  "vehicle_number": "KL-01-CB-2024",
  "vehicle_model": "Swift Dzire 2022",
  "delivery_address": "Nellikkal House, Opposite Service Bank, Trivandrum, Kerala",
  "customer_notes": "Please check AC compressor strange whistling noise."
}

// Response 201 Created:
{
  "success": true,
  "message": "Booking submitted successfully.",
  "data": {
    "booking_id": "BK-109283",
    "provider_name": "Manoda Auto Service",
    "scheduled_date": "2026-11-02",
    "time_slot": "10:00 AM - 12:00 PM",
    "status": "PENDING_CONFIRMATION",
    "estimated_cost": 2398.0
  }
}""")

    # SECTION 5: Backend Implementation Mapping
    doc.add_heading("5. Database Mapping & Backend Implementation Notes", level=1)
    doc.add_paragraph(
        "To satisfy the User App's live display requirements, the backend connects the following core entities:\n"
        "• providers & provider_locations: Supplies business name, contact numbers, WhatsApp link, verified status, and GPS coordinates.\n"
        "• provider_services & services: Delivers individual services with icons, titles, and category relations.\n"
        "• provider_photos: Supplies the public URLs for main exterior photo and work galleries via asset('storage/...').\n"
        "• provider_ratings: Feeds live customer star reviews, ratings breakdown, and verified testimonials.\n"
        "• staff_availability: Feeds technician counts and specialist qualifications displayed in UI feature boxes."
    )

    out_file = r"c:\xampp\htdocs\yathra_care_main\Yathra_Care_User_App_Provider_Details_and_APIs.docx"
    doc.save(out_file)
    print(f"Successfully generated: {out_file}")

if __name__ == "__main__":
    build_doc()
