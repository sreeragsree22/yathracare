# -*- coding: utf-8 -*-
"""
Generator script to produce Yathra_Care_Backend_Branch_and_Driver_Verification_Architecture.docx
Includes:
- Complete Branch Architecture & Database Storage
- Dynamic Branch Naming & Collision Avoidance
- Driver Verification Documents & Driver API Specification
- Mechanic Step 2 (Specialization, Working Hours & Capacity)
- Mechanic Step 3 (Mechanic Verification Documents)
- Mechanic Profile, Status & Dashboard API Specifications
- All Branch Management Endpoints
- All 15 Service Business Endpoints with Branch Scoping
- Master Route Summary Table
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
    cell.width = Inches(6.8)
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
        set_cell_margins(hdr_cells[i], top=140, bottom=140, left=160, right=160)
        p = hdr_cells[i].paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        for run in p.runs:
            run.font.bold = True
            run.font.size = Pt(9.5)
            run.font.color.rgb = RGBColor(255, 255, 255)
            run.font.name = "Arial"

    for r_idx, row_data in enumerate(data):
        row_cells = table.rows[r_idx + 1].cells
        bg_color = "FFFFFF" if r_idx % 2 == 0 else "F8FAFC"
        for c_idx, cell_value in enumerate(row_data):
            row_cells[c_idx].text = str(cell_value)
            set_cell_background(row_cells[c_idx], bg_color)
            set_cell_margins(row_cells[c_idx], top=100, bottom=100, left=140, right=140)
            p = row_cells[c_idx].paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            for run in p.runs:
                run.font.size = Pt(8.8)
                if cell_value == "Yes":
                    run.font.color.rgb = RGBColor(220, 38, 38)
                    run.font.bold = True
                else:
                    run.font.color.rgb = RGBColor(30, 41, 59)
                run.font.name = "Arial"

    if col_widths:
        for row in table.rows:
            for idx, width in enumerate(col_widths):
                row.cells[idx].width = width

    doc.add_paragraph()
    return table

def build_document():
    doc = Document()

    # Set Margins
    for section in doc.sections:
        section.top_margin = Inches(0.8)
        section.bottom_margin = Inches(0.8)
        section.left_margin = Inches(0.8)
        section.right_margin = Inches(0.8)

    # Document Header
    p_title = doc.add_paragraph()
    p_title.paragraph_format.space_before = Pt(0)
    p_title.paragraph_format.space_after = Pt(4)
    run_title = p_title.add_run("Yathra Care: Backend Branch Architecture, Database Storage & Complete API Specifications")
    run_title.font.name = "Arial"
    run_title.font.size = Pt(20)
    run_title.font.bold = True
    run_title.font.color.rgb = RGBColor(15, 23, 42)

    p_sub = doc.add_paragraph()
    p_sub.paragraph_format.space_after = Pt(16)
    run_sub = p_sub.add_run("Technical Documentation: Multi-Branch Data Isolation, Branch Naming Algorithms, Driver & Mechanic Field Specifications, Verification Documents & Master API Endpoints")
    run_sub.font.name = "Arial"
    run_sub.font.size = Pt(11)
    run_sub.font.color.rgb = RGBColor(100, 116, 139)

    # SECTION 1: Overview
    h1 = doc.add_heading("1. Executive Overview & Multi-Branch Model", level=1)
    h1.paragraph_format.space_before = Pt(12)
    h1.paragraph_format.space_after = Pt(6)

    p1 = doc.add_paragraph(
        "In the Yathra Care platform, a service provider organization can operate multiple physical branches (e.g., Main Branch in Kochi, "
        "Branch 2 in Calicut, Branch 3 in Trivandrum). Each branch can offer the same service (e.g., Workshop or Towing) with completely independent "
        "physical locations, operating hours, mechanics, and contact numbers. The backend architecture guarantees that operations performed on one "
        "branch never overwrite or corrupt the data of another branch."
    )
    p1.paragraph_format.line_spacing = 1.15

    # SECTION 2: Database Schema & Storage
    h2 = doc.add_heading("2. Database Storage Architecture & Tables", level=1)
    h2.paragraph_format.space_before = Pt(14)
    h2.paragraph_format.space_after = Pt(6)

    p2 = doc.add_paragraph(
        "Branch, service, driver, and mechanic data is stored using a normalized relational architecture:"
    )

    headers_tier = ["Layer / Entity", "Table Name", "Primary Keys / Foreign Keys", "Storage Responsibilities"]
    data_tier = [
        [
            "1. Provider Organization",
            "providers",
            "PK: id\nFK: user_id",
            "Stores master legal business name, owner name, global email, account verification status (UNDER_REVIEW, APPROVED)."
        ],
        [
            "2. Physical Branch (Location)",
            "provider_locations",
            "PK: id\nFK: provider_id\nIndexed: branch_id",
            "Stores branch identity: branch_id (e.g. 'branch_1', 'branch_173000'), name, address, landmark, latitude, longitude, contact_number, whatsapp_number, working_days, working_hours, is_primary (1 or 0), enabled_service_category_ids (JSON array)."
        ],
        [
            "3. Branch-Specific Service Records",
            "provider_workshops\nprovider_fuel_businesses\nprovider_taxi_services\nprovider_towing_services\nprovider_ev_chargings\netc. (15 services)",
            "PK: id\nComposite Pair:\n(provider_id, branch_id)",
            "Stores service-specific data strictly scoped to that branch: vehicles supported, brands serviced, rates, fleet vehicles, amenities, service radius, and specific branch contact numbers."
        ],
        [
            "4. Branch & Partner KYC Documents",
            "provider_documents",
            "PK: id\nFK: provider_id\nIndexed: branch_id",
            "Stores verification documents (Aadhar, Driving License, Experience, Technical, Workshop proof) linked to specific branches, drivers, mechanics, or global business profile."
        ],
        [
            "5. Driver Individual Entity",
            "drivers",
            "PK: id\nFK: user_id",
            "Stores standalone driver partner profile, certifications, languages, age, vehicle categories, and live online/offline status."
        ],
        [
            "6. Mechanic Individual Entity",
            "mechanics",
            "PK: id\nFK: user_id",
            "Stores mechanic partner profile, primary specializations, working hours, working distance capacity, vehicle categories, and breakdown alert status."
        ]
    ]
    create_styled_table(doc, headers_tier, data_tier, [Inches(1.5), Inches(1.8), Inches(1.5), Inches(2.0)])

    # SECTION 3: How the Same Service is Handled in Different Branches
    h3 = doc.add_heading("3. Same Services in Different Branches: Execution Workflow", level=1)
    h3.paragraph_format.space_before = Pt(14)
    h3.paragraph_format.space_after = Pt(6)

    p3_points = doc.add_paragraph()
    p3_points.add_run("1. Storage Isolation via Composite Key:\n").bold = True
    p3_points.add_run("   When a provider saves Workshop details for Branch A, the record is inserted with (provider_id=5, branch_id='branch_1'). When saving Workshop details for Branch B, a completely separate row is inserted with (provider_id=5, branch_id='branch_2'). BaseBusinessController executes an updateOrCreate operation:\n")
    p3_points.add_run("   $record = $modelClass::updateOrCreate(['provider_id' => $provider->id, 'branch_id' => $canonicalBranchId], $modelData);\n\n")

    p3_points.add_run("2. Service Enablement Array per Branch:\n").bold = True
    p3_points.add_run("   Each branch record in provider_locations has an enabled_service_category_ids column. If Branch 1 supports ['workshop', 'fuel'] and Branch 2 only supports ['workshop'], the backend isolates catalog queries, reviews, and booking availability per branch.\n\n")

    p3_points.add_run("3. Retrieval & Scoping via Query Parameter:\n").bold = True
    p3_points.add_run("   When fetching service data, the client passes ?branch_id=branch_id. The controller's resolveTargetBranch() resolves the exact location. If branch_id is omitted, it gracefully falls back to the provider's primary branch.")

    # SECTION 4: Analysis of Issues & Backend Corrections
    h4 = doc.add_heading("4. Analysis of Issues & Corrective Logic Implemented", level=1)
    h4.paragraph_format.space_before = Pt(14)
    h4.paragraph_format.space_after = Pt(6)

    headers_fixes = ["Identified Flaw", "Root Cause in Code", "Implemented Backend Correction"]
    data_fixes = [
        [
            "Multiple branches all named 'Main Branch'",
            "Static fallback in BaseBusinessController and ProviderOnboardingController: $loc['name'] ?? 'Main Branch'.",
            "Implemented Dynamic Naming Algorithm: If name is omitted, computes {$business_name} Branch {n}. Primary branch receives {$business_name}."
        ],
        [
            "Branches merging into Main Branch",
            "Nested locations array without an explicit branch_id matched the existing primary branch instead of creating a new branch.",
            "Enforced unique branch ID generation (branch_{timestamp}_{rand}) and distinct insertion for all subsequent branch items."
        ],
        [
            "Branch Creation API rejection",
            "BranchController::store required a mandatory 'name' parameter, preventing auto-derivation from provider profile.",
            "Made 'name' nullable with automated derivation from provider's master business name + sequential count."
        ]
    ]
    create_styled_table(doc, headers_fixes, data_fixes, [Inches(1.8), Inches(2.4), Inches(2.6)])

    # SECTION 5: Driver Service & Driver Verification Documents
    h5 = doc.add_heading("5. Driver Service - Complete Field Specification & Verification", level=1)
    h5.paragraph_format.space_before = Pt(14)
    h5.paragraph_format.space_after = Pt(6)

    doc.add_paragraph(
        "Individual Drivers onboarding onto the Yathra Care platform (or affiliated under an agency/branch) must undergo credential verification. "
        "The Provider App prompts drivers to upload identification & credential documents:"
    )

    doc.add_heading("5.1 Driver Verification Documents (Step 2.2)", level=2)
    headers_driver_docs = ["Document ID", "Document Title", "Required", "Upload Specifications"]
    data_driver_docs = [
        [
            "aadhar",
            "Aadhar Card",
            "Yes",
            "Upload front and back side of Government Aadhar Card (PDF, PNG, JPG <= 5MB)"
        ],
        [
            "license",
            "Driving License",
            "Yes",
            "Upload valid Commercial / Private Driving License"
        ],
        [
            "experience",
            "Experience Certificate",
            "No",
            "Optional proof of previous driving experience or fleet employment"
        ],
        [
            "technical",
            "Technical Certificate",
            "No",
            "Optional defensive driving or automotive certification"
        ],
        [
            "workshop_proof",
            "Workshop / Agency Proof",
            "No",
            "Optional driver agency ID or employment association letter"
        ]
    ]
    create_styled_table(doc, headers_driver_docs, data_driver_docs, [Inches(1.5), Inches(1.8), Inches(1.1), Inches(2.4)])

    doc.add_heading("5.2 Driver Document Upload & Profile APIs", level=2)
    doc.add_paragraph("A. POST /api/onboarding/documents - Upload Driver Verification Documents:")
    add_code_block(doc, """// Request
POST /api/onboarding/documents
Headers:
  Authorization: Bearer <SANCTUM_TOKEN>
  Content-Type: multipart/form-data
Body:
  documents[aadhar]: <binary_file>        // Aadhar Card (Mandatory)
  documents[license]: <binary_file>       // Driving License (Mandatory)
  documents[experience]: <binary_file>    // Experience Certificate (Optional)
  documents[technical]: <binary_file>     // Technical Certificate (Optional)

// Response (200 OK)
{
  "success": true,
  "message": "Documents submitted successfully",
  "data": [
    { "id": 101, "document_type": "aadhar", "title": "Aadhar Card", "status": "PENDING" },
    { "id": 102, "document_type": "license", "title": "Driving License", "status": "PENDING" }
  ]
}""")

    doc.add_paragraph("B. POST /api/driver/profile - Save Driver Profile & Operational Categories:")
    add_code_block(doc, """// Request
POST /api/driver/profile
Headers:
  Authorization: Bearer <SANCTUM_TOKEN>
  Content-Type: application/json
Body:
{
  "full_name": "Arun Kumar",
  "mobile_number": "9887534574",
  "email_address": "arunkumar@gmail.com",
  "age": "28",
  "gender": "Male",
  "address": "123, MG Road, Kochi, Kerala-682016",
  "latitude": 9.931233,
  "longitude": 76.267303,
  "id_number": "1234 5678 9012",
  "years_of_experience": "5-10 years",
  "availability": "Full time",
  "languages": ["English", "Malayalam", "Hindi"],
  "brands_experienced": ["Maruti Suzuki", "Hyundai", "Toyota"],
  "vehicle_categories": ["Hatchback", "Sedan", "SUV", "Luxury Cars"],
  "services_offered": ["Local Rides", "Outstation", "Airport Drop", "Cooperate Rides"],
  "safe_and_trusted": true,
  "on_time_service": true,
  "clean_and_hygiene": true,
  "about_me": "Professional car driver with 5+ years of experience in driving all vehicle classes safely.",
  "profile_image_path": "uploads/drivers/profile_101.jpg"
}

// Response (200 OK)
{
  "success": true,
  "message": "Driver profile updated successfully",
  "data": { "id": 1, "full_name": "Arun Kumar", "is_online": true, "status": "APPROVED" }
}""")

    # SECTION 6: Mechanic Service - Complete Field Specification & Verification
    h6 = doc.add_heading("6. Mechanic Service - Step 2 Specialization & Step 3 Verification", level=1)
    h6.paragraph_format.space_before = Pt(14)
    h6.paragraph_format.space_after = Pt(6)

    doc.add_paragraph(
        "Mechanic onboarding in the Provider App comprises 4 comprehensive steps: "
        "(1) Personal Info, (2) Specialization & Working Hours, (3) Document Upload, and (4) Review & Approval."
    )

    doc.add_heading("6.1 Mechanic Step 2: Specialization, Working Hours & Capacity (Section 3.2)", level=2)
    doc.add_paragraph("Specifies automotive domains, vehicle types handled, service modes, working schedule, and maximum dispatch radius:")

    headers_mech_step2 = ["Field Name", "Type", "Required", "Description & UI Values"]
    data_mech_step2 = [
        [
            "primary_specializations",
            "Array<String>",
            "Yes",
            "Primary skills: ['Car Mechanic', 'Car AC Repair', 'Oil Change', 'Brake Service', 'Tyre Repair'] + Custom items"
        ],
        [
            "vehicle_categories",
            "Array<String>",
            "Yes",
            "Categories: ['Four Wheeler / Car', 'Two Wheeler / Bike', 'Three Wheeler / Auto', 'Commercial Vehicle', 'Heavy Vehicle (Bus / Truck)', 'Electric Vehicle (EV)']"
        ],
        [
            "vehicle_types",
            "Array<String>",
            "Yes",
            "Vehicle body types: ['SUV', 'Sedan', 'Trucks', 'Luxury Cars', 'Vans', 'EV / Electric']"
        ],
        [
            "years_of_experience",
            "String",
            "Yes",
            "Experience level: '1-2 Yrs' | '3-5 Yrs' | '5-10 Yrs' | '10+ Yrs'"
        ],
        [
            "availability",
            "String",
            "Yes",
            "Availability type: 'Full Time' | 'Part Time' | 'On-Demand'"
        ],
        [
            "jobs_completed",
            "Integer",
            "Yes",
            "Historical completed service count (e.g., 500, 1000, 2500)"
        ],
        [
            "brands_experienced",
            "Array<String>",
            "Yes",
            "Brands handled: ['Maruti Suzuki', 'Hyundai', 'Tata', 'Mahindra', 'Toyota', 'Honda'] + Custom items"
        ],
        [
            "service_types",
            "Array<String>",
            "Yes",
            "Service channels: ['Workshop Service', 'Doorstep Service', 'Roadside Assistance']"
        ],
        [
            "working_days",
            "Array<String>",
            "Yes",
            "Operational days: ['Mon', 'Tue', 'Wed', 'Thur', 'Fri', 'Sat', 'Sun']"
        ],
        [
            "start_time",
            "String",
            "Yes",
            "Starting working hour: e.g. '09:00 AM'"
        ],
        [
            "end_time",
            "String",
            "Yes",
            "Ending working hour: e.g. '09:00 PM'"
        ],
        [
            "working_distance",
            "String",
            "Yes",
            "Maximum travel radius for breakdown assistance: '5 Km' | '10 Km' | '15 Km' | '25 Km' | '50 Km'"
        ],
        [
            "certifications",
            "Array<String>",
            "No",
            "Optional certifications: ['ASE Certified', 'EV Certified', 'Bosch Certified'] + Custom additions"
        ]
    ]
    create_styled_table(doc, headers_mech_step2, data_mech_step2, [Inches(1.8), Inches(1.1), Inches(1.0), Inches(2.9)])

    doc.add_heading("6.2 Mechanic Step 3: Mechanic Verification Documents (Section 3.3)", level=2)
    doc.add_paragraph("The Provider App prompts mechanics to upload the following credential documents during Step 3:")

    headers_mech_docs = ["Document ID", "Document Title", "Required", "Upload Specifications"]
    data_mech_docs = [
        [
            "aadhar",
            "Aadhar Card",
            "Yes",
            "Upload front and back side of Government Aadhar Card"
        ],
        [
            "license",
            "Driving License",
            "Yes",
            "Upload driving license (mandatory if owns_vehicle is true)"
        ],
        [
            "experience",
            "Experience Certificate",
            "No",
            "Optional past employment / workshop recommendation certificate"
        ],
        [
            "technical",
            "Technical Certificate",
            "No",
            "Optional technical / mechanical training diploma"
        ],
        [
            "workshop_proof",
            "Workshop Association Proof",
            "No",
            "Optional Workshop ID card or association employment letter"
        ]
    ]
    create_styled_table(doc, headers_mech_docs, data_mech_docs, [Inches(1.5), Inches(1.8), Inches(1.1), Inches(2.4)])

    doc.add_heading("6.3 Mechanic API Endpoints & Request Payloads", level=2)
    doc.add_paragraph("A. POST /api/mechanic/profile - Step 1: Personal Profile:")
    add_code_block(doc, """// Request
POST /api/mechanic/profile
Headers:
  Authorization: Bearer <SANCTUM_TOKEN>
  Content-Type: application/json
Body:
{
  "full_name": "Asif",
  "contact_number": "9876543211",
  "whatsapp_number": "9876543211",
  "work_area_name": "Kakkanad, Kochi",
  "email_address": "asif@example.com",
  "gender": "Male",
  "address": "123, MG Road, Kochi, Kerala- 682016",
  "latitude": 9.9816,
  "longitude": 76.2999,
  "id_type": "Aadhaar Card",
  "id_number": "1234 5678 9012",
  "languages": ["English", "Malayalam", "Hindi"],
  "owns_vehicle": true,
  "about_me": "Experienced auto mechanic with 7+ years of experience in engine diagnostics & roadside repair.",
  "profile_image_path": "uploads/mechanics/asif_photo.jpg"
}

// Response (200 OK)
{
  "success": true,
  "message": "Mechanic profile updated successfully",
  "data": {
    "id": 1,
    "full_name": "Asif",
    "work_area_name": "Kakkanad, Kochi",
    "is_online": true,
    "status": "APPROVED"
  }
}""")

    doc.add_paragraph("B. POST /api/mechanic/specialization - Step 2: Specialization, Working Hours & Capacity (Dedicated Endpoint):")
    add_code_block(doc, """// Request (Dedicated endpoint for Step 2 Specialization)
POST /api/mechanic/specialization
Headers:
  Authorization: Bearer <SANCTUM_TOKEN>
  Content-Type: application/json
Body:
{
  "primary_specializations": ["Car Mechanic", "Car AC Repair", "Brake Service"],
  "vehicle_categories": ["Four Wheeler / Car", "Two Wheeler / Bike", "Electric Vehicle (EV)"],
  "vehicle_types": ["SUV", "Sedan", "EV / Electric"],
  "years_of_experience": "5-10 Yrs",
  "availability": "Full Time",
  "jobs_completed": 500,
  "brands_experienced": ["Maruti Suzuki", "Hyundai", "Tata", "Toyota"],
  "service_types": ["Workshop Service", "Doorstep Service", "Roadside Assistance"],
  "working_days": ["Mon", "Tue", "Wed", "Thur", "Fri", "Sat"],
  "start_time": "09:00 AM",
  "end_time": "09:00 PM",
  "working_distance": "15 Km",
  "certifications": ["ASE Certified", "EV Certified"]
}

// Response (200 OK)
{
  "success": true,
  "message": "Mechanic specialization updated successfully",
  "data": {
    "mechanic_id": 1,
    "specialization_data": {
      "primary_specializations": ["Car Mechanic", "Car AC Repair", "Brake Service"],
      "vehicle_categories": ["Four Wheeler / Car", "Two Wheeler / Bike", "Electric Vehicle (EV)"],
      "vehicle_types": ["SUV", "Sedan", "EV / Electric"],
      "years_of_experience": "5-10 Yrs",
      "availability": "Full Time",
      "jobs_completed": 500,
      "brands_experienced": ["Maruti Suzuki", "Hyundai", "Tata", "Toyota"],
      "service_types": ["Workshop Service", "Doorstep Service", "Roadside Assistance"],
      "working_days": ["Mon", "Tue", "Wed", "Thur", "Fri", "Sat"],
      "start_time": "09:00 AM",
      "end_time": "09:00 PM",
      "working_distance": "15 Km",
      "certifications": ["ASE Certified", "EV Certified"]
    }
  }
}""")

    doc.add_paragraph("C. POST /api/onboarding/documents - Step 3: Upload Mechanic Verification Documents:")
    add_code_block(doc, """// Request
POST /api/onboarding/documents
Headers:
  Authorization: Bearer <SANCTUM_TOKEN>
  Content-Type: multipart/form-data
Body:
  documents[aadhar]: <binary_file>          // Aadhar Card (Mandatory)
  documents[license]: <binary_file>         // Driving License (Mandatory if owns_vehicle=true)
  documents[experience]: <binary_file>      // Experience Certificate (Optional)
  documents[technical]: <binary_file>       // Technical Diploma (Optional)
  documents[workshop_proof]: <binary_file>  // Workshop ID / Proof (Optional)

// Response (200 OK)
{
  "success": true,
  "message": "Documents submitted successfully",
  "data": [
    { "id": 201, "document_type": "aadhar", "title": "Aadhar Card", "status": "PENDING" },
    { "id": 202, "document_type": "license", "title": "Driving License", "status": "PENDING" },
    { "id": 203, "document_type": "technical", "title": "Technical Certificate", "status": "PENDING" }
  ]
}""")

    doc.add_paragraph("D. POST /api/mechanic/status - Toggle Online Availability for Breakdown Alerts:")
    add_code_block(doc, """// Request
POST /api/mechanic/status
Headers:
  Authorization: Bearer <SANCTUM_TOKEN>
  Content-Type: application/json
Body:
{
  "is_online": true    // true = Receiving live breakdown alerts, false = Offline
}

// Response (200 OK)
{
  "success": true,
  "message": "Status updated successfully",
  "data": { "is_online": true }
}""")

    doc.add_paragraph("E. GET /api/mechanic/dashboard - Live Service Dashboard:")
    add_code_block(doc, """// Request
GET /api/mechanic/dashboard
Headers:
  Authorization: Bearer <SANCTUM_TOKEN>

// Response (200 OK)
{
  "success": true,
  "data": {
    "mechanic_name": "Asif",
    "is_online": true,
    "new_jobs_count": 4,
    "accepted_jobs_count": 1,
    "completed_requests_count": 6,
    "new_service_requests": [
      {
        "id": "req_1",
        "customer_name": "Ravi Kumar",
        "distance": "1.2 km",
        "car_model": "Honda City",
        "service_type": "Tyre Repair",
        "estimated_time": "10-15 mins"
      }
    ],
    "current_job": {
      "id": "job_1",
      "customer_name": "Priya Nair",
      "car_model": "Maruti Swift",
      "service_type": "Battery Jumpstart",
      "phone_number": "9876543210",
      "address": "MG Road, Kochi"
    },
    "rewards_summary": {
      "current_rating": 4.6,
      "target_rating": 4.8,
      "needed_reviews": 6,
      "wallet_balance": 750,
      "monthly_completed": 19,
      "monthly_target": 25
    }
  }
}""")

    # SECTION 7: Core Branch Management APIs
    h7 = doc.add_heading("7. Branch Management API Endpoints", level=1)
    h7.paragraph_format.space_before = Pt(14)
    h7.paragraph_format.space_after = Pt(6)

    doc.add_heading("7.1 GET /api/provider/branches - List All Branches", level=2)
    add_code_block(doc, """// Request
GET /api/provider/branches
Headers:
  Authorization: Bearer <SANCTUM_TOKEN>

// Response (200 OK)
{
  "success": true,
  "message": "Branches retrieved successfully",
  "data": [
    {
      "id": "branch_1",
      "name": "Speedy Motors Main Branch",
      "address": "123 MG Road, Kochi",
      "is_primary": true,
      "enabled_service_category_ids": ["workshop", "fuel", "towing"],
      "is_document_verified": true
    },
    {
      "id": "branch_calicut_02",
      "name": "Speedy Motors Calicut Branch",
      "address": "Beach Road, Calicut",
      "is_primary": false,
      "enabled_service_category_ids": ["workshop"],
      "is_document_verified": false
    }
  ]
}""")

    doc.add_heading("7.2 POST /api/provider/branches - Create New Branch", level=2)
    add_code_block(doc, """// Request
POST /api/provider/branches
Headers:
  Authorization: Bearer <SANCTUM_TOKEN>
  Content-Type: application/json
Body:
{
  "id": "branch_calicut_02",                      // Optional custom ID (auto-generated if omitted)
  "name": "Speedy Motors Calicut Branch",          // Optional (auto-defaults to '{Business Name} Branch N')
  "address": "Bypass Road, Calicut, Kerala",       // Required
  "landmark": "Near HiLITE Mall",                  // Optional
  "latitude": 11.2487,                             // Optional
  "longitude": 75.8336,                            // Optional
  "contact_number": "9447123456",                  // Optional
  "whatsapp_number": "9447123456",                 // Optional
  "working_days": "Mon-Sat",                       // Optional
  "working_hours": "08:30 AM - 07:00 PM",          // Optional
  "is_primary": false,                             // Optional
  "enabled_service_category_ids": ["workshop"]     // Optional
}

// Response (201 Created)
{
  "success": true,
  "message": "Branch created successfully",
  "data": {
    "id": "branch_calicut_02",
    "name": "Speedy Motors Calicut Branch",
    "address": "Bypass Road, Calicut, Kerala",
    "is_primary": false,
    "enabled_service_category_ids": ["workshop"]
  }
}""")

    # SECTION 8: Master Route Summary Table
    h8 = doc.add_heading("8. Master API Route Summary Table", level=1)
    h8.paragraph_format.space_before = Pt(14)
    h8.paragraph_format.space_after = Pt(6)

    headers_master_routes = ["Module", "Method", "API Endpoint", "Parameters / Scoping", "Description"]
    data_master_routes = [
        ["Driver Verification", "POST", "/api/onboarding/documents", "documents[aadhar], documents[license]", "Upload driver identification and verification documents"],
        ["Driver Profile", "GET", "/api/driver/profile", "User Token", "Retrieve personal and vehicle categories profile"],
        ["Driver Profile", "POST", "/api/driver/profile", "User Token", "Save / update personal profile and service classes"],
        ["Driver Status", "POST", "/api/driver/status", "is_online", "Toggle live trip availability status"],
        ["Driver Dashboard", "GET", "/api/driver/dashboard", "User Token", "Fetch trip metrics, earnings, and ratings"],
        ["Mechanic Step 1: Profile", "POST", "/api/mechanic/profile", "full_name, contact, address, id_number", "Step 1: Save mechanic personal information & credentials"],
        ["Mechanic Step 2: Specialization", "POST", "/api/mechanic/specialization", "primary_specializations, vehicle_categories, working_days, distance", "Step 2: Save automotive specialization, working hours & service distance"],
        ["Mechanic Step 3: Documents", "POST", "/api/onboarding/documents", "documents[aadhar, license, tech]", "Step 3: Upload mechanic verification credentials (Aadhar, License, Certificate)"],
        ["Mechanic Status", "POST", "/api/mechanic/status", "is_online", "Toggle mechanic availability for breakdown alerts"],
        ["Mechanic Dashboard", "GET", "/api/mechanic/dashboard", "User Token", "Fetch live service requests, active job & rewards"],
        ["Branch Listing", "GET", "/api/provider/branches", "Provider Token", "List all provider branches with primary flag"],
        ["Branch Creation", "POST", "/api/provider/branches", "id, name, address", "Create new branch with independent business name"],
        ["Branch Promotion", "POST", "/api/provider/branches/{id}/primary", "Path: id", "Promote branch to primary status"],
        ["Branch Deletion", "DELETE", "/api/provider/branches/{id}", "Path: id", "Delete sub-branch"],
        ["Workshop Service", "POST", "/api/workshop/business-details", "Body: branch_id", "Save branch workshop configuration"],
        ["Workshop Service", "GET", "/api/workshop/business-details", "Query: ?branch_id={id}", "Fetch branch workshop configuration"]
    ]
    create_styled_table(doc, headers_master_routes, data_master_routes, [Inches(1.5), Inches(0.8), Inches(2.1), Inches(1.5), Inches(1.9)])

    # Output file
    output_filename = "Yathra_Care_Backend_Branch_Driver_Mechanic_Complete_Architecture.docx"
    doc.save(output_filename)
    print(f"Document successfully created: {output_filename}")
    try:
        doc.save("Yathra_Care_Backend_Branch_Handling_and_Storage_Architecture.docx")
        print("Also updated Yathra_Care_Backend_Branch_Handling_and_Storage_Architecture.docx")
    except Exception as e:
        print(f"Original file is currently open in Word: {e}")

if __name__ == "__main__":
    build_document()
