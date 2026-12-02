# -*- coding: utf-8 -*-
"""
Generator script to produce Yathra_Care_Provider_Onboarding_API_Documentation.docx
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
    set_cell_background(cell, "F1F5F9")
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

    # Title
    p_title = doc.add_paragraph()
    p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_title = p_title.add_run("Yathra Care - Provider Onboarding API Documentation")
    r_title.font.name = "Arial"
    r_title.font.size = Pt(20)
    r_title.font.bold = True
    r_title.font.color.rgb = RGBColor(15, 23, 42)

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_sub = p_sub.add_run("Complete Contract Reference: GET, POST, and EDIT (PUT/PATCH) with Request & Response Payloads\nVersion 2.4 | October 2026")
    r_sub.font.name = "Arial"
    r_sub.font.size = Pt(11)
    r_sub.font.italic = True
    r_sub.font.color.rgb = RGBColor(100, 116, 139)

    doc.add_paragraph()

    # Section 1: Overview
    h1 = doc.add_heading("1. Base Configuration & Headers", level=1)
    h1.runs[0].font.name = "Arial"
    h1.runs[0].font.color.rgb = RGBColor(15, 23, 42)

    p_conf = doc.add_paragraph()
    r = p_conf.add_run("Base URL: ")
    r.bold = True
    p_conf.add_run("http://<your-domain-or-ip>/api\n")
    r2 = p_conf.add_run("Default Request Headers:")
    r2.bold = True

    add_code_block(doc, "Authorization: Bearer <provider_sanctum_token>\nAccept: application/json\nContent-Type: application/json")

    # Section 2: Summary Table
    h2 = doc.add_heading("2. Onboarding Endpoints Summary", level=1)
    h2.runs[0].font.name = "Arial"
    h2.runs[0].font.color.rgb = RGBColor(15, 23, 42)

    headers = ["Step / Feature", "Method", "Endpoint", "Description"]
    data = [
        ["1. Business Types", "GET", "/onboarding/business-types", "Get available categories catalog"],
        ["1. Business Types", "POST", "/onboarding/select-business-type", "Select or update business types"],
        ["2. Business Details", "POST", "/onboarding/business-details", "Save per-category contact, hours & branches"],
        ["3. Services & Photos", "GET", "/onboarding/service-catalog", "Fetch services catalog with category mapping"],
        ["3. Services & Photos", "POST", "/onboarding/services-photos", "Save services & upload main/work photos"],
        ["3. Services & Photos", "GET", "/onboarding/services-photos", "Retrieve stored photos & services (?branch_id)"],
        ["4. Staff Availability", "GET", "/onboarding/staff-availability", "Retrieve staff availability counts & allocation"],
        ["4. Staff Availability", "POST", "/onboarding/staff-availability", "Save / update staff availability & roles"],
        ["5. Documents", "POST", "/onboarding/documents", "Upload verification documents (multipart/map)"],
        ["6. Complete / Review", "GET", "/onboarding/complete", "GET entire review package in one call"],
        ["6. Complete / Review", "POST", "/onboarding/complete", "Submit & finalize onboarding (status UNDER_REVIEW)"],
        ["6. Complete / Review", "PUT/PATCH", "/onboarding/complete", "EDIT / batch update all onboarding data"],
    ]
    create_styled_table(doc, headers, data, [Inches(1.5), Inches(0.9), Inches(2.2), Inches(2.4)])

    # Detailed Endpoints
    # 3. Step 1
    h3 = doc.add_heading("3. Step 1: Business Types Selection", level=1)
    doc.add_heading("3.1 GET /api/onboarding/business-types", level=2)
    doc.add_paragraph("Retrieves the full list of selectable business types.")
    add_code_block(doc, """// Request: GET /api/onboarding/business-types
// Body: None

// Response 200 OK:
{
  "success": true,
  "data": [
    {
      "id": "workshop",
      "title": "Workshop",
      "description": "Auto Repair & Maintenance",
      "image_path": "assets/images/workshop.png"
    },
    {
      "id": "towing",
      "title": "Towing Service",
      "description": "Emergency Towing & Recovery",
      "image_path": "assets/images/towing.png"
    }
  ]
}""")

    doc.add_heading("3.2 POST /api/onboarding/select-business-type", level=2)
    doc.add_paragraph("Sets or updates the business types for the authenticated provider account.")
    add_code_block(doc, """// Request: POST /api/onboarding/select-business-type
{
  "business_types": [
    "workshop",
    "towing"
  ]
}

// Response 200 OK:
{
  "success": true,
  "message": "Business type selection updated successfully",
  "data": {
    "id": 30,
    "user_id": 30,
    "business_types": ["workshop", "towing"],
    "status": "DRAFT"
  }
}""")

    # 4. Step 2
    doc.add_heading("4. Step 2: Business Details & Branches", level=1)
    doc.add_heading("4.1 POST /api/onboarding/business-details", level=2)
    doc.add_paragraph("Saves or edits the operational profile, contact details, working hours, and branch locations.")
    add_code_block(doc, """// Request: POST /api/onboarding/business-details
{
  "branch_1:workshop": {
    "business_name": "Speedy Motors Kochi",
    "owner_name": "John Doe",
    "email": "contact@speedymotors.com",
    "phone_number": "9876543210",
    "whatsapp_number": "9876543210",
    "contact_numbers": ["9876543210"],
    "whatsapp_numbers": ["9876543210"],
    "service_area": "Ernakulam District",
    "working_days": "Mon - Sat",
    "working_hours": "09:00 AM - 08:00 PM",
    "is_24x7_available": false,
    "locations": [
      {
        "id": "branch_1792757021_504",
        "branch_name": "Kochi Main Branch",
        "address": "123 MG Road, Ernakulam, Kerala",
        "city": "Kochi",
        "state": "Kerala",
        "pincode": "682016",
        "latitude": 9.9816,
        "longitude": 76.2999,
        "phone": "9876543210",
        "email": "kochi@speedymotors.com",
        "is_primary": true
      }
    ]
  }
}

// Response 200 OK:
{
  "success": true,
  "message": "Business details saved successfully",
  "data": {
    "provider": {
      "id": 30,
      "business_name": "Speedy Motors Kochi",
      "owner_name": "John Doe",
      "email": "contact@speedymotors.com"
    },
    "branches": [
      {
        "id": "branch_1792757021_504",
        "branch_name": "Kochi Main Branch",
        "address": "123 MG Road, Ernakulam, Kerala",
        "city": "Kochi",
        "is_primary": true
      }
    ]
  }
}""")

    # 5. Step 3
    doc.add_heading("5. Step 3: Services & Photos", level=1)
    doc.add_heading("5.1 GET /api/onboarding/service-catalog", level=2)
    doc.add_paragraph("Fetches the service catalog categorized by business type.")
    add_code_block(doc, """// Request: GET /api/onboarding/service-catalog
// Response 200 OK:
{
  "success": true,
  "data": [
    {
      "id": "1",
      "name": "Workshop",
      "services": [
        {
          "id": "1",
          "title": "AC Repair",
          "description": "Comprehensive AC diagnosis and coolant refill",
          "icon_svg_path": "assets/icons/ac.svg",
          "category_id": "workshop"
        }
      ]
    }
  ]
}""")

    doc.add_heading("5.2 POST /api/onboarding/services-photos", level=2)
    doc.add_paragraph("Saves selected services and business photos. Resolves numeric IDs or slug keys automatically without null service_id.")
    add_code_block(doc, """// Request: POST /api/onboarding/services-photos
// Accepts JSON or multipart/form-data
{
  "branch_id": "branch_1792757021_504",
  "category_id": "workshop",
  "selected_services": [
    {
      "id": 1,
      "title": "AC Repair",
      "category_id": "workshop"
    },
    {
      "id": "w_engine",
      "title": "Engine Repair",
      "category_id": "workshop"
    }
  ],
  "main_photos": {
    "branch_1792757021_504:workshop": "provider_photos/main/workshop_main.jpg"
  },
  "work_photos": {
    "branch_1792757021_504:workshop": [
      "provider_photos/work/photo_1.jpg",
      "provider_photos/work/photo_2.jpg"
    ]
  }
}

// Response 200 OK:
{
  "success": true,
  "message": "Services and photos submitted successfully",
  "data": {
    "provider_id": 30,
    "branch_id": "branch_1792757021_504",
    "main_photos": {
      "branch_1792757021_504:workshop": {
        "path": "provider_photos/main/xyz.jpg",
        "url": "http://localhost/storage/provider_photos/main/xyz.jpg"
      }
    },
    "work_photos": {
      "branch_1792757021_504:workshop": [
        {
          "path": "provider_photos/work/abc.jpg",
          "url": "http://localhost/storage/provider_photos/work/abc.jpg"
        }
      ]
    },
    "services": [
      {
        "id": 6,
        "provider_id": 30,
        "service_id": 1,
        "category_id": "workshop",
        "is_active": true,
        "service": {
          "id": 1,
          "name": "AC Repair",
          "slug": "ac-repair"
        }
      }
    ]
  }
}""")

    # 6. Step 4
    doc.add_heading("6. Step 4: Staff Availability", level=1)
    doc.add_heading("6.1 GET /api/onboarding/staff-availability", level=2)
    add_code_block(doc, """// Request: GET /api/onboarding/staff-availability
// Response 200 OK:
{
  "success": true,
  "message": "Staff and availability retrieved successfully",
  "data": {
    "staff_availability": {
      "workshop": {
        "category_id": "workshop",
        "category_title": "Workshop",
        "primary_role": "Mechanics",
        "secondary_role": "Supervisors",
        "primary_count": 4,
        "secondary_count": 2,
        "is_24x7_available": true
      }
    }
  }
}""")

    doc.add_heading("6.2 POST /api/onboarding/staff-availability", level=2)
    add_code_block(doc, """// Request: POST /api/onboarding/staff-availability
{
  "staff_availability": {
    "workshop": {
      "category_id": "workshop",
      "category_title": "Workshop",
      "primary_role": "Mechanics",
      "secondary_role": "Supervisors",
      "primary_count": 5,
      "secondary_count": 2,
      "is_24x7_available": true,
      "assigned_staff": [
        {
          "id": "st_1",
          "name": "John",
          "role": "Master Mechanic",
          "contact": "9876543210"
        }
      ],
      "branch_staff_allocation": {
        "branch_1792757021_504": 7
      }
    }
  }
}

// Response 200 OK:
{
  "success": true,
  "message": "Staff and availability submitted successfully",
  "data": {
    "staff_availability": { ... }
  }
}""")

    # 7. Step 5
    doc.add_heading("7. Step 5: Verification Documents", level=1)
    doc.add_heading("7.1 POST /api/onboarding/documents", level=2)
    doc.add_paragraph("Uploads business documents like Trade License, ID cards, and ownership certificates.")
    add_code_block(doc, """// Request: POST /api/onboarding/documents
// Headers: Content-Type: multipart/form-data
// Form fields:
branch_id: branch_1792757021_504
documents[trade_license]: <Binary File>
documents[workshop_proof]: <Binary File>

// Response 200 OK:
{
  "success": true,
  "message": "Documents submitted successfully",
  "data": [
    {
      "id": 1,
      "provider_id": 30,
      "branch_id": "branch_1792757021_504",
      "document_type": "trade_license",
      "title": "Trade License",
      "file_path": "provider_documents/abc.pdf",
      "original_filename": "license_2026.pdf",
      "status": "PENDING"
    }
  ]
}""")

    # 8. Step 6: Onboarding Complete & Edit
    doc.add_heading("8. Step 6: Review, Edit, and Final Submission", level=1)
    
    doc.add_heading("8.1 GET /api/onboarding/complete", level=2)
    doc.add_paragraph("Retrieves the entire onboarding review profile including provider details, branches, services, photos, staff, and documents.")
    add_code_block(doc, """// Request: GET /api/onboarding/complete
// Headers: Authorization: Bearer <token>
// Response 200 OK:
{
  "success": true,
  "message": "Onboarding details retrieved successfully",
  "data": {
    "provider": {
      "id": 30,
      "business_name": "Speedy Motors Kochi",
      "owner_name": "John Doe",
      "status": "UNDER_REVIEW",
      "rejection_reason": null
    },
    "business_types": ["workshop", "towing"],
    "branches": [ ... ],
    "business_details": { ... },
    "services": [ ... ],
    "main_photos": { ... },
    "work_photos": { ... },
    "all_main_photos": { ... },
    "all_work_photos": { ... },
    "staff_details": { ... },
    "staff_availability": { ... },
    "staff": { ... },
    "documents": [ ... ]
  }
}""")

    doc.add_heading("8.2 POST /api/onboarding/complete", level=2)
    doc.add_paragraph("Finalizes the onboarding process, verifies minimum requirements, sets primary branch, and transitions status to UNDER_REVIEW.")
    add_code_block(doc, """// Request: POST /api/onboarding/complete
// Headers: Authorization: Bearer <token>
// Body: {} (Empty JSON or no body)

// Response 200 OK:
{
  "success": true,
  "message": "Onboarding completed successfully",
  "data": {
    "provider": {
      "id": 30,
      "business_name": "Speedy Motors Kochi",
      "owner_name": "John Doe",
      "status": "UNDER_REVIEW",
      "rejection_reason": null
    },
    "business_types": ["workshop", "towing"],
    "branches": [ ... ],
    "business_details": { ... },
    "services": [ ... ],
    "main_photos": { ... },
    "work_photos": { ... },
    "staff_details": { ... },
    "staff_availability": { ... },
    "staff": { ... },
    "documents": [ ... ]
  }
}""")

    doc.add_heading("8.3 PUT / PATCH /api/onboarding/complete", level=2)
    doc.add_paragraph("Edits and updates any part of the onboarding application (business details, services, staff, business types) in one single call.")
    add_code_block(doc, """// Request: PUT or PATCH /api/onboarding/complete
// Headers: Authorization: Bearer <token>, Content-Type: application/json
{
  "business_name": "Speedy Motors Kochi Ltd",
  "owner_name": "John Doe",
  "email": "john@speedymotors.com",
  "business_types": [
    "workshop",
    "towing"
  ],
  "business_details": {
    "workshop": {
      "business_name": "Speedy Motors Kochi Ltd",
      "owner_name": "John Doe",
      "address": "123 MG Road, Ernakulam, Kerala"
    }
  },
  "selected_services": [
    {
      "id": 1,
      "category_id": "workshop"
    },
    {
      "id": "w_engine",
      "title": "Engine Repair",
      "category_id": "workshop"
    }
  ],
  "staff_details": {
    "workshop": {
      "category_id": "workshop",
      "primary_role": "Mechanics",
      "secondary_role": "Supervisors",
      "primary_count": 6,
      "secondary_count": 3,
      "is_24x7_available": true
    }
  }
}

// Response 200 OK:
{
  "success": true,
  "message": "Onboarding details updated successfully",
  "data": {
    "provider": {
      "id": 30,
      "business_name": "Speedy Motors Kochi Ltd",
      "owner_name": "John Doe",
      "status": "UNDER_REVIEW"
    },
    "business_types": ["workshop", "towing"],
    "branches": [ ... ],
    "business_details": { ... },
    "services": [ ... ],
    "main_photos": { ... },
    "work_photos": { ... },
    "staff_details": { ... },
    "documents": [ ... ]
  }
}""")

    out_file = r"c:\xampp\htdocs\yathra_care_main\Yathra_Care_Provider_Onboarding_API_Documentation.docx"
    doc.save(out_file)
    print(f"Successfully generated: {out_file}")

if __name__ == "__main__":
    build_doc()
