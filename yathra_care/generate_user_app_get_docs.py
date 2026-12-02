import os
import json
import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

def set_cell_background(cell, fill_hex):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), fill_hex)
    tcPr.append(shd)

def set_cell_margins(cell, top=100, bottom=100, left=150, right=150):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = OxmlElement('w:tcMar')
    for m, val in [('top', top), ('bottom', bottom), ('left', left), ('right', right)]:
        node = OxmlElement(f'w:{m}')
        node.set(qn('w:w'), str(val))
        node.set(qn('w:type'), 'dxa')
        tcMar.append(node)
    tcPr.append(tcMar)

def set_table_borders(table, color="D3D3D3", sz="4", val="single"):
    tblPr = table._tbl.tblPr
    tblBorders = OxmlElement('w:tblBorders')
    for border_name in ['top', 'left', 'bottom', 'right', 'insideH']:
        border = OxmlElement(f'w:{border_name}')
        border.set(qn('w:val'), val)
        border.set(qn('w:sz'), sz)
        border.set(qn('w:space'), '0')
        border.set(qn('w:color'), color)
        tblBorders.append(border)
    border = OxmlElement('w:insideV')
    border.set(qn('w:val'), 'none')
    tblBorders.append(border)
    tblPr.append(tblBorders)

def create_document():
    doc = docx.Document()
    
    # Page Margins (1 inch all around)
    for section in doc.sections:
        section.top_margin = Inches(1.0)
        section.bottom_margin = Inches(1.0)
        section.left_margin = Inches(1.0)
        section.right_margin = Inches(1.0)
        
    # Styles Setup
    styles = doc.styles
    normal_style = styles['Normal']
    normal_style.font.name = 'Calibri'
    normal_style.font.size = Pt(10.5)
    normal_style.font.color.rgb = RGBColor(0x33, 0x33, 0x33)
    normal_style.paragraph_format.line_spacing = 1.15
    normal_style.paragraph_format.space_after = Pt(4)
    
    # Custom Palette
    NAVY = RGBColor(0x1A, 0x36, 0x5D)
    SLATE = RGBColor(0x2B, 0x6C, 0xB0)
    DARK_GRAY = RGBColor(0x2D, 0x37, 0x48)
    CRIMSON = RGBColor(0x9B, 0x2C, 0x2C)
    
    # ------------------ COVER / TITLE SECTION ------------------
    title_p = doc.add_paragraph()
    title_p.paragraph_format.space_before = Pt(24)
    title_p.paragraph_format.space_after = Pt(8)
    title_run = title_p.add_run("Yathra Care User Application\nGET API Specification & Contract Documentation")
    title_run.font.name = 'Calibri'
    title_run.font.size = Pt(24)
    title_run.font.bold = True
    title_run.font.color.rgb = NAVY

    sub_p = doc.add_paragraph()
    sub_p.paragraph_format.space_after = Pt(18)
    sub_run = sub_p.add_run("Complete Backend Source Code Audit & Integration Guide for Flutter User App (yatracare-user)")
    sub_run.font.size = Pt(13)
    sub_run.font.italic = True
    sub_run.font.color.rgb = SLATE

    # Metadata Table
    meta_table = doc.add_table(rows=5, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta_data = [
        ("Project Target:", "Flutter User App (yatracare-user)"),
        ("Backend Implementation:", "Laravel API Backend (yathra_care)"),
        ("Specification Scope:", "GET Endpoints Only (Parameters, Response JSONs & Data Contracts)"),
        ("Audit Verification Date:", "October 2026"),
        ("Document Status:", "Complete Architectural Audit & Specification")
    ]
    for i, (k, v) in enumerate(meta_data):
        row = meta_table.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.2)
        c1.width = Inches(4.3)
        c0.paragraphs[0].text = k
        c0.paragraphs[0].runs[0].font.bold = True
        c0.paragraphs[0].runs[0].font.color.rgb = NAVY
        c1.paragraphs[0].text = v
        set_cell_background(c0, "F7FAFC")
        set_cell_background(c1, "FFFFFF")
        set_cell_margins(c0, top=60, bottom=60, left=100, right=100)
        set_cell_margins(c1, top=60, bottom=60, left=100, right=100)
    set_table_borders(meta_table, color="CBD5E0")

    doc.add_paragraph().paragraph_format.space_after = Pt(14)
    doc.add_page_break()

    # ------------------ EXECUTIVE SUMMARY ------------------
    h1 = doc.add_heading(level=1)
    r = h1.add_run("1. Executive Summary & Architecture Audit")
    r.font.color.rgb = NAVY
    r.font.bold = True
    
    p = doc.add_paragraph(
        "This specification provides a definitive, source-verified contract of GET APIs for the development and "
        "integration of the Yathra Care User Application (yatracare-user). Both the Flutter user application codebase "
        "and the Laravel API backend (yathra_care) were thoroughly audited to determine exactly which GET endpoints "
        "are implemented and which endpoints remain required but unbuilt."
    )
    
    p = doc.add_paragraph(
        "Key Findings from Complete Codebase Inspection:\n"
        "• All 19 user-facing service modules in the Flutter user app (Workshops, Fuel, Taxi, Doorstep, Towing, "
        "Service Station, EV Charging, Vehicle Detailing, Pollution Check, Marketplace, Vehicle Scrap, Ambulance, "
        "Rentals, Tyre Repair, Vehicle Care, Parking, Accessories, Drivers, Mechanics) currently rely on local mock datasets "
        "defined in their respective data repositories (e.g., WorkshopRepository.getMockWorkshops()).\n"
        "• In the Laravel backend, service data is stored via dedicated domain models (WorkshopBusinessDetail, FuelBusinessDetail, "
        "RentalBusinessDetail, etc.) linked to Provider and Branch entities.\n"
        "• The backend currently provides complete business-details GET endpoints for each service under the provider/admin scope "
        "(e.g., /api/{service}/business-details), as well as Service Categories and Provider Reviews endpoints.\n"
        "• Public discovery endpoints (e.g. searching nearby workshops or listing available rental cars based on user coordinates) "
        "are currently absent from the backend routes and represent the missing architectural tier documented in Section B."
    )

    doc.add_heading(level=2).add_run("Document Structure").font.color.rgb = SLATE
    p = doc.add_paragraph(
        "• Section A — Existing GET APIs: Documents every verified GET route currently registered in Laravel routes/api.php, "
        "including exact path/query parameters, headers, sample requests, verified response JSON structures, field data types, "
        "error responses, and Flutter user-app integration mappings.\n"
        "• Section B — Required GET APIs Missing From Backend: Formally defines all 21 proposed GET endpoints required by the "
        "Flutter user app screens to replace local mock data with live backend discovery and customer interactions."
    )

    doc.add_page_break()

    # ------------------ SECTION A: EXISTING GET APIS ------------------
    sec_a_h = doc.add_heading(level=1)
    sec_a_run = sec_a_h.add_run("Section A — Existing GET APIs in Backend")
    sec_a_run.font.color.rgb = NAVY
    sec_a_run.font.bold = True

    p = doc.add_paragraph(
        "The following GET APIs have been audited and verified directly against the Laravel backend source code "
        "(routes/api.php, Controllers, Models, and Database Migrations). All endpoints are listed with their exact contract specifications."
    )

    # Function to add formatted API block
    def add_api_documentation(api_num, name, endpoint, auth, path_params, query_params, headers, sample_url, 
                              success_code, response_json, response_params, error_responses, flutter_mapping):
        h2 = doc.add_heading(level=2)
        h2_run = h2.add_run(f"A.{api_num} {name}")
        h2_run.font.color.rgb = NAVY
        h2_run.font.bold = True

        # API Quick Overview Table
        t = doc.add_table(rows=4, cols=2)
        t.alignment = WD_TABLE_ALIGNMENT.CENTER
        rows_data = [
            ("Endpoint Route", endpoint),
            ("HTTP Method", "GET"),
            ("Authentication", auth),
            ("Target Flutter Screen / Feature", flutter_mapping.get("screen", "N/A"))
        ]
        for idx, (label, val) in enumerate(rows_data):
            c0, c1 = t.rows[idx].cells[0], t.rows[idx].cells[1]
            c0.width = Inches(2.0)
            c1.width = Inches(4.5)
            c0.paragraphs[0].text = label
            c0.paragraphs[0].runs[0].font.bold = True
            c0.paragraphs[0].runs[0].font.color.rgb = NAVY
            c1.paragraphs[0].text = val
            set_cell_background(c0, "F7FAFC")
            set_cell_background(c1, "FFFFFF")
            set_cell_margins(c0, top=40, bottom=40, left=80, right=80)
            set_cell_margins(c1, top=40, bottom=40, left=80, right=80)
        set_table_borders(t, color="E2E8F0")

        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(8)

        # Path Parameters
        h3 = doc.add_heading(level=3)
        h3.add_run("Path Parameters").font.color.rgb = SLATE
        if not path_params:
            doc.add_paragraph("None")
        else:
            pt = doc.add_table(rows=len(path_params)+1, cols=3)
            pt.alignment = WD_TABLE_ALIGNMENT.CENTER
            headers_p = ["Parameter", "Data Type", "Description"]
            for c_idx, h_text in enumerate(headers_p):
                c = pt.rows[0].cells[c_idx]
                c.paragraphs[0].text = h_text
                c.paragraphs[0].runs[0].font.bold = True
                set_cell_background(c, "EDF2F7")
            for r_idx, param in enumerate(path_params):
                row = pt.rows[r_idx+1]
                for c_idx, val in enumerate(param):
                    row.cells[c_idx].paragraphs[0].text = val
            set_table_borders(pt, color="CBD5E0")

        # Query Parameters
        h3 = doc.add_heading(level=3)
        h3.add_run("Query Parameters").font.color.rgb = SLATE
        if not query_params:
            doc.add_paragraph("None")
        else:
            qt = doc.add_table(rows=len(query_params)+1, cols=4)
            qt.alignment = WD_TABLE_ALIGNMENT.CENTER
            headers_q = ["Parameter", "Type", "Required", "Description"]
            for c_idx, h_text in enumerate(headers_q):
                c = qt.rows[0].cells[c_idx]
                c.paragraphs[0].text = h_text
                c.paragraphs[0].runs[0].font.bold = True
                set_cell_background(c, "EDF2F7")
            for r_idx, param in enumerate(query_params):
                row = qt.rows[r_idx+1]
                for c_idx, val in enumerate(param):
                    row.cells[c_idx].paragraphs[0].text = val
            set_table_borders(qt, color="CBD5E0")

        # Headers
        h3 = doc.add_heading(level=3)
        h3.add_run("Request Headers").font.color.rgb = SLATE
        ht = doc.add_table(rows=len(headers)+1, cols=3)
        ht.alignment = WD_TABLE_ALIGNMENT.CENTER
        headers_h = ["Header Key", "Expected Value", "Description"]
        for c_idx, h_text in enumerate(headers_h):
            c = ht.rows[0].cells[c_idx]
            c.paragraphs[0].text = h_text
            c.paragraphs[0].runs[0].font.bold = True
            set_cell_background(c, "EDF2F7")
        for r_idx, param in enumerate(headers):
            row = ht.rows[r_idx+1]
            for c_idx, val in enumerate(param):
                row.cells[c_idx].paragraphs[0].text = val
        set_table_borders(ht, color="CBD5E0")

        # Sample Request
        h3 = doc.add_heading(level=3)
        h3.add_run("Sample Request").font.color.rgb = SLATE
        samp_p = doc.add_paragraph()
        samp_p.paragraph_format.left_indent = Inches(0.2)
        samp_run = samp_p.add_run(f"GET {sample_url}")
        samp_run.font.name = "Consolas"
        samp_run.font.size = Pt(9.5)
        samp_run.font.bold = True
        samp_run.font.color.rgb = NAVY

        # Success Response
        h3 = doc.add_heading(level=3)
        h3.add_run(f"Success Response (HTTP {success_code})").font.color.rgb = SLATE
        res_p = doc.add_paragraph()
        res_p.paragraph_format.left_indent = Inches(0.2)
        res_run = res_p.add_run(response_json)
        res_run.font.name = "Consolas"
        res_run.font.size = Pt(8.5)
        res_run.font.color.rgb = DARK_GRAY

        # Response Parameters Table
        h3 = doc.add_heading(level=3)
        h3.add_run("Response Field Specifications").font.color.rgb = SLATE
        rpt = doc.add_table(rows=len(response_params)+1, cols=3)
        rpt.alignment = WD_TABLE_ALIGNMENT.CENTER
        headers_rp = ["JSON Field Key", "Data Type", "Description / Constraints"]
        for c_idx, h_text in enumerate(headers_rp):
            c = rpt.rows[0].cells[c_idx]
            c.paragraphs[0].text = h_text
            c.paragraphs[0].runs[0].font.bold = True
            set_cell_background(c, "EDF2F7")
        for r_idx, param in enumerate(response_params):
            row = rpt.rows[r_idx+1]
            for c_idx, val in enumerate(param):
                row.cells[c_idx].paragraphs[0].text = val
                if c_idx == 0:
                    row.cells[c_idx].paragraphs[0].runs[0].font.name = "Consolas"
                    row.cells[c_idx].paragraphs[0].runs[0].font.size = Pt(9)
        set_table_borders(rpt, color="CBD5E0")

        # Error Responses
        h3 = doc.add_heading(level=3)
        h3.add_run("Error Responses").font.color.rgb = SLATE
        for err in error_responses:
            err_p = doc.add_paragraph()
            err_p.paragraph_format.left_indent = Inches(0.2)
            e_title = err_p.add_run(f"• HTTP {err['code']} - {err['title']}:\n")
            e_title.font.bold = True
            e_title.font.color.rgb = CRIMSON
            e_code = err_p.add_run(err['json'])
            e_code.font.name = "Consolas"
            e_code.font.size = Pt(8.5)

        # Flutter Mapping
        h3 = doc.add_heading(level=3)
        h3.add_run("Flutter User App Mapping").font.color.rgb = SLATE
        fmt = doc.add_table(rows=4, cols=2)
        fmt.alignment = WD_TABLE_ALIGNMENT.CENTER
        m_rows = [
            ("Target Screen / View", flutter_mapping.get("screen", "N/A")),
            ("Data Repository", flutter_mapping.get("repo", "N/A")),
            ("Model / Entity", flutter_mapping.get("model", "N/A")),
            ("Integration Status", flutter_mapping.get("status", "Uses Mock Data"))
        ]
        for idx, (label, val) in enumerate(m_rows):
            c0, c1 = fmt.rows[idx].cells[0], fmt.rows[idx].cells[1]
            c0.width = Inches(2.0)
            c1.width = Inches(4.5)
            c0.paragraphs[0].text = label
            c0.paragraphs[0].runs[0].font.bold = True
            c0.paragraphs[0].runs[0].font.color.rgb = NAVY
            c1.paragraphs[0].text = val
            set_cell_background(c0, "F7FAFC")
            set_cell_background(c1, "FFFFFF")
            set_cell_margins(c0, top=40, bottom=40, left=80, right=80)
            set_cell_margins(c1, top=40, bottom=40, left=80, right=80)
        set_table_borders(fmt, color="E2E8F0")

        doc.add_paragraph().paragraph_format.space_after = Pt(16)

    # ------------------ ADD ALL 24 EXISTING GET APIS ------------------

    # 1. Categories
    add_api_documentation(
        api_num=1,
        name="Get Service Categories",
        endpoint="/api/services/categories",
        auth="Public / Token Optional (routes/api.php:27)",
        path_params=[],
        query_params=[],
        headers=[
            ("Accept", "application/json", "Required for JSON response format"),
            ("Content-Type", "application/json", "Standard request payload format")
        ],
        sample_url="https://api.yathracare.com/api/services/categories",
        success_code=200,
        response_json=json.dumps({
            "status": "success",
            "data": [
                {
                    "id": 1,
                    "name": "Emergency Services",
                    "slug": "emergency-services",
                    "description": "24/7 Roadside Assistance & Emergency Services",
                    "icon": "https://api.yathracare.com/storage/categories/emergency.png",
                    "status": "active",
                    "created_at": "2026-01-15T08:30:00.000000Z",
                    "updated_at": "2026-01-15T08:30:00.000000Z"
                },
                {
                    "id": 2,
                    "name": "Vehicle Maintenance",
                    "slug": "vehicle-maintenance",
                    "description": "Routine Servicing, Diagnostics, and Repairs",
                    "icon": "https://api.yathracare.com/storage/categories/maintenance.png",
                    "status": "active",
                    "created_at": "2026-01-15T08:30:00.000000Z",
                    "updated_at": "2026-01-15T08:30:00.000000Z"
                }
            ]
        }, indent=2),
        response_params=[
            ("status", "string", "Status indicator ('success' or 'error')"),
            ("data", "array", "Array of category objects"),
            ("data[].id", "integer", "Unique primary key identifier of the category"),
            ("data[].name", "string", "Display name of the category"),
            ("data[].slug", "string", "URL-friendly unique slug string"),
            ("data[].description", "string|null", "Detailed explanation of the category"),
            ("data[].icon", "string|null", "URL pointing to the category icon graphic"),
            ("data[].status", "string", "Status flag ('active' or 'inactive')")
        ],
        error_responses=[
            {
                "code": 500,
                "title": "Internal Server Error",
                "json": json.dumps({"status": "error", "message": "Failed to retrieve categories"}, indent=2)
            }
        ],
        flutter_mapping={
            "screen": "lib/features/home/presentation/screens/home_screen.dart & lib/features/services/presentation/screens/services_screen.dart",
            "repo": "lib/features/services/data/repositories/services_repository.dart",
            "model": "lib/features/services/domain/models/service_category_model.dart",
            "status": "Integrated with DioClient; partially uses fallback local icons"
        }
    )

    # 2. Services by Category
    add_api_documentation(
        api_num=2,
        name="Get Services by Category ID",
        endpoint="/api/services/category/{categoryId}",
        auth="Public / Token Optional (routes/api.php:28)",
        path_params=[
            ("categoryId", "integer", "Primary key ID of the parent service category")
        ],
        query_params=[],
        headers=[
            ("Accept", "application/json", "Required for JSON response format")
        ],
        sample_url="https://api.yathracare.com/api/services/category/1",
        success_code=200,
        response_json=json.dumps({
            "status": "success",
            "data": [
                {
                    "id": 10,
                    "category_id": 1,
                    "name": "Towing Service",
                    "slug": "towing-service",
                    "description": "Immediate flatbed and wheel-lift towing",
                    "icon": "https://api.yathracare.com/storage/services/towing.png",
                    "status": "active"
                },
                {
                    "id": 11,
                    "category_id": 1,
                    "name": "Ambulance Support",
                    "slug": "ambulance-support",
                    "description": "Emergency ambulance dispatch network",
                    "icon": "https://api.yathracare.com/storage/services/ambulance.png",
                    "status": "active"
                }
            ]
        }, indent=2),
        response_params=[
            ("status", "string", "'success' or 'error'"),
            ("data", "array", "List of service objects associated with category"),
            ("data[].id", "integer", "Unique service ID"),
            ("data[].category_id", "integer", "Parent category ID foreign key"),
            ("data[].name", "string", "Service display title"),
            ("data[].slug", "string", "URL slug identifier"),
            ("data[].status", "string", "Service status ('active' or 'inactive')")
        ],
        error_responses=[
            {
                "code": 404,
                "title": "Category Not Found",
                "json": json.dumps({"status": "error", "message": "Category not found"}, indent=2)
            }
        ],
        flutter_mapping={
            "screen": "lib/features/services/presentation/screens/category_services_screen.dart",
            "repo": "lib/features/services/data/repositories/services_repository.dart",
            "model": "lib/features/services/domain/models/service_item_model.dart",
            "status": "Integrated via DioClient"
        }
    )

    # 3. Provider Reviews
    add_api_documentation(
        api_num=3,
        name="Get Provider Reviews & Ratings",
        endpoint="/api/providers/{providerId}/reviews",
        auth="Public / No Token Required (routes/api.php:248)",
        path_params=[
            ("providerId", "integer", "ID of the provider whose reviews are being requested")
        ],
        query_params=[
            ("page", "integer", "No", "Pagination page number (default 1)"),
            ("rating", "integer", "No", "Filter reviews by specific star rating (1-5)")
        ],
        headers=[
            ("Accept", "application/json", "Required for JSON response format")
        ],
        sample_url="https://api.yathracare.com/api/providers/25/reviews?page=1",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "data": {
                "current_page": 1,
                "data": [
                    {
                        "id": 101,
                        "provider_id": 25,
                        "customer_name": "Arun Kumar",
                        "customer_avatar": "https://api.yathracare.com/storage/avatars/user1.jpg",
                        "rating": 5,
                        "review_text": "Excellent and prompt towing service in Kochi!",
                        "service_name": "Flatbed Towing",
                        "created_at": "2026-02-10T14:20:00.000000Z"
                    }
                ],
                "total": 48,
                "per_page": 15,
                "last_page": 4
            },
            "summary": {
                "average_rating": 4.8,
                "total_reviews": 48,
                "rating_breakdown": {
                    "5_star": 38,
                    "4_star": 8,
                    "3_star": 2,
                    "2_star": 0,
                    "1_star": 0
                }
            }
        }, indent=2),
        response_params=[
            ("success", "boolean", "Boolean flag indicating request success"),
            ("data", "object", "Paginated review collection"),
            ("data.data[].customer_name", "string", "Reviewer display name"),
            ("data.data[].rating", "integer", "Rating value given by customer (1 to 5)"),
            ("data.data[].review_text", "string|null", "Customer textual review comment"),
            ("summary.average_rating", "number", "Calculated overall average rating score"),
            ("summary.total_reviews", "integer", "Total count of verified customer reviews")
        ],
        error_responses=[
            {
                "code": 404,
                "title": "Provider Not Found",
                "json": json.dumps({"success": False, "message": "Provider not found"}, indent=2)
            }
        ],
        flutter_mapping={
            "screen": "lib/features/reviews/presentation/screens/reviews_screen.dart & provider detail screens",
            "repo": "lib/features/reviews/data/repositories/reviews_repository.dart",
            "model": "lib/features/reviews/domain/models/review_model.dart",
            "status": "Currently uses mock review data in reviews_repository.dart"
        }
    )

    # 4. Business Types / Service Catalog
    add_api_documentation(
        api_num=4,
        name="Get Supported Business Types & Service Catalog",
        endpoint="/api/onboarding/business-types",
        auth="Public / No Token Required (routes/api.php:252)",
        path_params=[],
        query_params=[],
        headers=[
            ("Accept", "application/json", "Required for JSON response format")
        ],
        sample_url="https://api.yathracare.com/api/onboarding/business-types",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "data": [
                {"id": "workshop", "name": "Workshop", "description": "Automotive repair & maintenance center"},
                {"id": "fuel", "name": "Fuel Station", "description": "Petrol, diesel, CNG, and auto-LPG"},
                {"id": "taxi-service", "name": "Taxi Service", "description": "On-demand cab & taxi booking"},
                {"id": "doorstep-service", "name": "Doorstep Service", "description": "At-home vehicle mechanic support"},
                {"id": "towing", "name": "Towing Service", "description": "Flatbed and breakdown recovery"},
                {"id": "service-station", "name": "Service Station", "description": "Wash, quick lube, and minor fixes"},
                {"id": "ev-charging", "name": "EV Charging Station", "description": "Fast and slow EV chargers"},
                {"id": "vehicle-detailing", "name": "Vehicle Detailing", "description": "Ceramic coating, PPF, deep wash"},
                {"id": "pollution-check", "name": "Pollution Testing", "description": "Certified vehicle emissions testing"},
                {"id": "market-place", "name": "Marketplace", "description": "Used cars, bikes, and vehicle trading"},
                {"id": "vehicle-scrap", "name": "Vehicle Scrap", "description": "RVSF government certified scrappage"},
                {"id": "ambulance", "name": "Ambulance", "description": "BLS, ALS, and patient transport"},
                {"id": "rental", "name": "Rental Services", "description": "Self-drive car & bike hire"},
                {"id": "tyre-repair", "name": "Tyre Repair", "description": "Puncture, wheel alignment, new tyres"},
                {"id": "vehicle-care", "name": "Vehicle Care", "description": "Periodic inspection & maintenance packages"},
                {"id": "parking", "name": "Parking Services", "description": "Secure hourly and daily vehicle parking"},
                {"id": "accessories", "name": "Vehicle Accessories", "description": "Car & bike gadgets and interior upgrades"}
            ]
        }, indent=2),
        response_params=[
            ("success", "boolean", "Boolean success flag"),
            ("data", "array", "Array of registered service business types"),
            ("data[].id", "string", "Unique service business identifier slug"),
            ("data[].name", "string", "Display name of the business service"),
            ("data[].description", "string", "Brief summary of services provided")
        ],
        error_responses=[
            {
                "code": 500,
                "title": "Server Error",
                "json": json.dumps({"success": False, "message": "Failed to fetch business types"}, indent=2)
            }
        ],
        flutter_mapping={
            "screen": "lib/features/home/presentation/screens/home_screen.dart (Grid of 17 Services)",
            "repo": "lib/features/home/data/repositories/home_repository.dart",
            "model": "lib/features/home/domain/models/service_type_model.dart",
            "status": "Currently hardcoded in UI; can be dynamically driven by this endpoint"
        }
    )

    # 5. Provider Profile & Location Details
    add_api_documentation(
        api_num=5,
        name="Get Provider Profile & Location Details",
        endpoint="/api/provider/profile",
        auth="Requires Authentication: Bearer Token (routes/api.php:79)",
        path_params=[],
        query_params=[],
        headers=[
            ("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token"),
            ("Accept", "application/json", "Required for JSON response format")
        ],
        sample_url="https://api.yathracare.com/api/provider/profile",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "data": {
                "id": 30,
                "name": "Kochi Auto Care Hub",
                "email": "autocare@kochi.com",
                "phone": "9876543210",
                "whatsapp_number": "9876543210",
                "address": "Opposite Metro Pillar 412, Edappally",
                "city": "Kochi",
                "state": "Kerala",
                "pincode": "682024",
                "latitude": 10.0248,
                "longitude": 76.3082,
                "status": "APPROVED",
                "branches_count": 2,
                "primary_branch": {
                    "id": "branch_1792823930_793",
                    "name": "Edappally Main Branch",
                    "latitude": 10.0248,
                    "longitude": 76.3082,
                    "contact_number": "9876543210",
                    "whatsapp_number": "9876543210",
                    "working_days": "Mon-Sat",
                    "working_hours": "08:30 AM - 08:00 PM"
                }
            }
        }, indent=2),
        response_params=[
            ("success", "boolean", "Boolean response status"),
            ("data.id", "integer", "Provider account ID"),
            ("data.name", "string", "Provider registered business/individual name"),
            ("data.phone", "string", "Provider primary contact telephone"),
            ("data.whatsapp_number", "string", "WhatsApp customer support telephone"),
            ("data.latitude", "number", "Geographical latitude coordinate"),
            ("data.longitude", "number", "Geographical longitude coordinate"),
            ("data.primary_branch", "object", "Primary service branch details and working hours")
        ],
        error_responses=[
            {
                "code": 401,
                "title": "Unauthenticated",
                "json": json.dumps({"message": "Unauthenticated."}, indent=2)
            }
        ],
        flutter_mapping={
            "screen": "lib/features/profile/presentation/screens/profile_screen.dart & provider detail dialogs",
            "repo": "lib/features/profile/data/repositories/profile_repository.dart",
            "model": "lib/features/profile/domain/models/user_profile_model.dart",
            "status": "Partially integrated for authenticated user profile"
        }
    )

    # 6. Workshop Business Details
    add_api_documentation(
        api_num=6,
        name="Get Workshop Business Details",
        endpoint="/api/workshop/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:88)",
        path_params=[],
        query_params=[
            ("branch_id", "string", "No", "Filter business details for a specific branch ID. If omitted, returns active branch or all branches.")
        ],
        headers=[
            ("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token"),
            ("Accept", "application/json", "Required for JSON response format")
        ],
        sample_url="https://api.yathracare.com/api/workshop/business-details?branch_id=branch_1792823930_793",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 14,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "branch": {
                    "id": "branch_1792823930_793",
                    "name": "Main Kochi Workshop",
                    "address": "123 MG Road, Ernakulam, Kerala 682016",
                    "landmark": "Near Metro Pillar 320",
                    "latitude": 9.9816,
                    "longitude": 76.2999,
                    "contact_number": "7559811652",
                    "whatsapp_number": "7559811652",
                    "working_days": "Mon-Sat",
                    "working_hours": "08:30 AM - 07:00 PM",
                    "is_primary": True,
                    "status": "ACTIVE"
                },
                "business_name": "Kochi Precision Motors",
                "workshop_type": "Multi-Brand Authorized Service",
                "vehicles_supported": ["Two Wheeler", "Four Wheeler", "Commercial Light"],
                "brands_supported": ["Maruti Suzuki", "Hyundai", "Toyota", "Tata", "Honda", "Mahindra"],
                "services_offered": [
                    "Engine Diagnostics",
                    "Brake Overhaul",
                    "Oil Change & Lubrication",
                    "Suspension Repair",
                    "AC Service & Gas Recharge"
                ],
                "facilities": ["Customer Lounge", "Wi-Fi", "Free Pick & Drop", "Express Bay", "Card Payment"],
                "operating_hours": "08:30 AM - 07:00 PM",
                "languages_known": ["English", "Malayalam", "Hindi", "Tamil"],
                "service_radius": 20,
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("success", "boolean", "Success flag"),
            ("data.id", "integer", "Workshop business detail record ID"),
            ("data.provider_id", "integer", "Provider account ID"),
            ("data.branch_id", "string", "Branch ID string"),
            ("data.branch", "object", "Full branch metadata including coordinates, contact, and hours"),
            ("data.workshop_type", "string", "Type of workshop (Multi-Brand, Brand Specialist, General)"),
            ("data.vehicles_supported", "array of strings", "Vehicle classes serviced"),
            ("data.brands_supported", "array of strings", "Automotive manufacturers supported"),
            ("data.services_offered", "array of strings", "List of technical workshop operations available"),
            ("data.facilities", "array of strings", "Customer amenities provided on premises"),
            ("data.languages_known", "array of strings", "Communication languages spoken by mechanics"),
            ("data.service_radius", "integer", "Emergency breakdown service radius in kilometers")
        ],
        error_responses=[
            {
                "code": 401,
                "title": "Unauthenticated",
                "json": json.dumps({"message": "Unauthenticated."}, indent=2)
            },
            {
                "code": 404,
                "title": "Business Details Not Found",
                "json": json.dumps({"success": False, "message": "Business details not found"}, indent=2)
            }
        ],
        flutter_mapping={
            "screen": "lib/features/workshops/presentation/screens/workshop_detail_screen.dart",
            "repo": "lib/features/workshops/data/workshop_repository.dart",
            "model": "lib/features/workshops/domain/workshop_model.dart",
            "status": "WorkshopRepository currently calls getMockWorkshops(); needs API integration"
        }
    )

    # 7. Fuel Business Details
    add_api_documentation(
        api_num=7,
        name="Get Fuel Station Business Details",
        endpoint="/api/fuel/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:89)",
        path_params=[],
        query_params=[
            ("branch_id", "string", "No", "Branch identifier to filter specific outlet location")
        ],
        headers=[
            ("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token"),
            ("Accept", "application/json", "Required for JSON response format")
        ],
        sample_url="https://api.yathracare.com/api/fuel/business-details?branch_id=branch_1792823930_793",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 8,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "branch": {
                    "id": "branch_1792823930_793",
                    "name": "Highway Fuel Point",
                    "address": "NH 66 Bypass, Palarivattom, Kochi",
                    "latitude": 9.9984,
                    "longitude": 76.3112,
                    "contact_number": "9447123456",
                    "whatsapp_number": "9447123456",
                    "working_days": "Mon-Sun",
                    "working_hours": "24 Hours",
                    "status": "ACTIVE"
                },
                "business_name": "Indian Oil Highway Point",
                "fuel_brand": "Indian Oil Corporation (IOCL)",
                "fuel_types_available": ["Petrol", "Diesel", "XP95 Premium Petrol", "Auto LPG", "CNG"],
                "amenities": ["Air Fill Station", "Clean Restrooms", "Convenience Store", "EV Fast Charging", "24x7 ATM"],
                "payment_modes": ["Cash", "UPI / QR Code", "Debit/Credit Card", "Fleet Card"],
                "is_24_hours": True,
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("success", "boolean", "Success flag"),
            ("data.id", "integer", "Fuel station detail record ID"),
            ("data.fuel_brand", "string", "Oil marketing company brand name"),
            ("data.fuel_types_available", "array of strings", "Types of fuels actively dispensed"),
            ("data.amenities", "array of strings", "Station facilities and driver amenities"),
            ("data.is_24_hours", "boolean", "Flag indicating whether outlet operates 24/7"),
            ("data.branch.latitude", "number", "Station geographical latitude"),
            ("data.branch.longitude", "number", "Station geographical longitude")
        ],
        error_responses=[
            {
                "code": 401,
                "title": "Unauthenticated",
                "json": json.dumps({"message": "Unauthenticated."}, indent=2)
            }
        ],
        flutter_mapping={
            "screen": "lib/features/fuel/presentation/screens/fuel_station_detail_screen.dart",
            "repo": "lib/features/fuel/data/fuel_repository.dart",
            "model": "lib/features/fuel/domain/fuel_station_model.dart",
            "status": "Currently invokes getMockFuelStations(); requires integration"
        }
    )

    # 8. Taxi Service Business Details
    add_api_documentation(
        api_num=8,
        name="Get Taxi Service Business Details",
        endpoint="/api/taxi-service/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:90)",
        path_params=[],
        query_params=[
            ("branch_id", "string", "No", "Branch identifier")
        ],
        headers=[
            ("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token"),
            ("Accept", "application/json", "Required for JSON response format")
        ],
        sample_url="https://api.yathracare.com/api/taxi-service/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 5,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "branch": {
                    "id": "branch_1792823930_793",
                    "name": "Kochi Airport Taxi Base",
                    "contact_number": "9847001122",
                    "whatsapp_number": "9847001122"
                },
                "business_name": "Royal Cabs & Airport Transfers",
                "taxi_types": ["Sedan", "SUV", "Hatchback", "Luxury", "Tempo Traveller"],
                "taxi_vehicles": [
                    {
                        "model": "Toyota Innova Crysta",
                        "category": "SUV",
                        "seating_capacity": 7,
                        "ac_available": True,
                        "base_fare_per_km": 18.0
                    },
                    {
                        "model": "Maruti Dzire",
                        "category": "Sedan",
                        "seating_capacity": 4,
                        "ac_available": True,
                        "base_fare_per_km": 14.0
                    }
                ],
                "service_types": ["Airport Pickup / Drop", "Outstation Round-Trip", "City Local Hourly Rental"],
                "languages_known": ["English", "Malayalam", "Hindi"],
                "operating_hours": "24/7 On Demand",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("success", "boolean", "Success flag"),
            ("data.taxi_types", "array of strings", "Vehicle classes provided in fleet"),
            ("data.taxi_vehicles", "array of objects", "Fleet specification list"),
            ("data.taxi_vehicles[].model", "string", "Automobile model name"),
            ("data.taxi_vehicles[].seating_capacity", "integer", "Max passengers allowed"),
            ("data.taxi_vehicles[].base_fare_per_km", "number", "Fare rate per kilometer in INR"),
            ("data.service_types", "array of strings", "Booking categories supported")
        ],
        error_responses=[
            {
                "code": 401,
                "title": "Unauthenticated",
                "json": json.dumps({"message": "Unauthenticated."}, indent=2)
            }
        ],
        flutter_mapping={
            "screen": "lib/features/taxi_service/presentation/screens/taxi_cabs_screen.dart",
            "repo": "lib/features/taxi_service/data/taxi_repository.dart",
            "model": "lib/features/taxi_service/domain/taxi_cab_model.dart",
            "status": "Uses mock taxi fleet data"
        }
    )

    # 9. Doorstep Service Business Details
    add_api_documentation(
        api_num=9,
        name="Get Doorstep Service Business Details",
        endpoint="/api/doorstep-service/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:91)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/doorstep-service/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 9,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Rapid Mobile Mechanic",
                "services_offered": ["Doorstep General Service", "Battery Jumpstart", "Flat Tyre Fix", "Oil Replacement", "Brake Pad Change"],
                "service_radius": 25,
                "vehicles_supported": ["Two Wheeler", "Four Wheeler"],
                "brands_supported": ["Honda", "Yamaha", "Maruti", "Hyundai", "Tata"],
                "doorstep_service_charge": 250.0,
                "operating_hours": "07:00 AM - 09:00 PM",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.services_offered", "array of strings", "Services performed directly at customer doorstep"),
            ("data.service_radius", "integer", "Maximum doorstep travel distance in km"),
            ("data.doorstep_service_charge", "number", "Base visiting / inspection charge in INR"),
            ("data.vehicles_supported", "array of strings", "Vehicle categories eligible for doorstep repair")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/doorstep/presentation/screens/doorstep_booking_screen.dart",
            "repo": "lib/features/doorstep/data/doorstep_repository.dart",
            "model": "lib/features/doorstep/domain/doorstep_service_model.dart",
            "status": "Uses local mock data in doorstep_repository.dart"
        }
    )

    # 10. Towing Business Details
    add_api_documentation(
        api_num=10,
        name="Get Towing Service Business Details",
        endpoint="/api/towing/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:92)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/towing/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 4,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Kerala Quick Towing & Recovery",
                "towing_types": ["Flatbed Tow Truck", "Wheel-Lift Truck", "Heavy Duty Crane Recovery"],
                "vehicles_supported": ["Hatchback", "Sedan", "SUV", "Commercial Bus/Truck", "Motorcycle"],
                "base_price": 1200.0,
                "per_km_price": 45.0,
                "service_radius": 50,
                "emergency_24x7": True,
                "operating_hours": "24 Hours All Days",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.towing_types", "array of strings", "Truck mechanisms available (Flatbed, Hook, Wheel-lift)"),
            ("data.base_price", "number", "Base hookup fee in INR"),
            ("data.per_km_price", "number", "Per kilometer transit fee"),
            ("data.service_radius", "integer", "Emergency breakdown response radius in km"),
            ("data.emergency_24x7", "boolean", "Availability for round-the-clock emergency dispatch")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/towing/presentation/screens/towing_screen.dart",
            "repo": "lib/features/towing/data/towing_repository.dart",
            "model": "lib/features/towing/domain/towing_service_model.dart",
            "status": "Uses mock towing data in getMockTowingServices()"
        }
    )

    # 11. Service Station Business Details
    add_api_documentation(
        api_num=11,
        name="Get Service Station Business Details",
        endpoint="/api/service-station/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:93)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/service-station/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 11,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Sparkle Pitstop & Auto Care",
                "service_types": ["Automated Water Wash", "Underbody Wash", "Vacuum Interior Cleaning", "Engine Flush", "Quick Wheel Balancing"],
                "vehicles_supported": ["Bike", "Hatchback", "Sedan", "SUV"],
                "packages": [
                    {"name": "Express Foam Wash", "price": 400.0, "duration_minutes": 30},
                    {"name": "Complete Deep Clean & Wax", "price": 1200.0, "duration_minutes": 75}
                ],
                "operating_hours": "08:00 AM - 08:00 PM",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.service_types", "array of strings", "Types of express washing and maintenance"),
            ("data.packages", "array of objects", "Structured wash/service packages"),
            ("data.packages[].price", "number", "Package cost in INR"),
            ("data.packages[].duration_minutes", "integer", "Estimated duration in minutes")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/service_station/presentation/screens/service_station_detail_screen.dart",
            "repo": "lib/features/service_station/data/service_station_repository.dart",
            "model": "lib/features/service_station/domain/service_station_model.dart",
            "status": "Uses mock data in service_station_repository.dart"
        }
    )

    # 12. EV Charging Business Details
    add_api_documentation(
        api_num=12,
        name="Get EV Charging Station Business Details",
        endpoint="/api/ev-charging/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:94)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/ev-charging/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 6,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "VoltPoint Superchargers",
                "charger_types": ["CCS2 Fast Charger (60 kW)", "Type 2 AC (22 kW)", "Bharat DC 001 (15 kW)"],
                "total_ports": 4,
                "available_ports": 3,
                "pricing_per_kwh": 18.5,
                "vehicles_supported": ["Electric 2-Wheeler", "Electric 4-Wheeler", "Electric Light Commercial"],
                "amenities": ["Cafeteria", "Restrooms", "Free Wi-Fi", "Dedicated EV Parking Bays"],
                "operating_hours": "24 Hours All Days",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.charger_types", "array of strings", "Connector gun types and wattage ratings"),
            ("data.total_ports", "integer", "Total installed charging points"),
            ("data.available_ports", "integer", "Number of currently free/unoccupied ports"),
            ("data.pricing_per_kwh", "number", "Tariff per kilowatt-hour in INR"),
            ("data.amenities", "array of strings", "Amenities available for drivers during charge duration")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/ev_charging/presentation/screens/ev_charging_detail_screen.dart",
            "repo": "lib/features/ev_charging/data/ev_charging_repository.dart",
            "model": "lib/features/ev_charging/domain/ev_charging_model.dart",
            "status": "Uses mock data in ev_charging_repository.dart"
        }
    )

    # 13. Vehicle Detailing Business Details
    add_api_documentation(
        api_num=13,
        name="Get Vehicle Detailing Business Details",
        endpoint="/api/vehicle-detailing/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:95)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/vehicle-detailing/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 2,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Ceramic Pro Kochi Studio",
                "services_offered": [
                    "9H Ceramic Coating",
                    "Paint Protection Film (PPF)",
                    "Leather Interior Enrichment",
                    "Headlight Restoration",
                    "Windshield Hydrophobic Treatment"
                ],
                "brands_supported": ["All Premium & Standard Vehicles"],
                "warranty_provided": "Up to 5 Years Paint Warranty",
                "operating_hours": "09:00 AM - 07:30 PM",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.services_offered", "array of strings", "Specialized detailing treatments"),
            ("data.warranty_provided", "string", "Warranty term for coating/film"),
            ("data.operating_hours", "string", "Daily operational schedule")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/vehicle_details/presentation/screens/vehicle_details_screen.dart",
            "repo": "lib/features/vehicle_details/data/vehicle_details_repository.dart",
            "model": "lib/features/vehicle_details/domain/vehicle_detail_model.dart",
            "status": "Uses mock data in vehicle_details_repository.dart"
        }
    )

    # 14. Pollution Check Business Details
    add_api_documentation(
        api_num=14,
        name="Get Pollution Check Business Details",
        endpoint="/api/pollution-check/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:96)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/pollution-check/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 13,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "RTO Authorized Emission Testing Center",
                "rto_license_number": "KL-07-PUC-2024-889",
                "vehicles_supported": ["Petrol 2-Wheeler", "Petrol 4-Wheeler", "Diesel 4-Wheeler", "Heavy Goods Vehicle"],
                "government_fee": 100.0,
                "digital_certificate_instant": True,
                "languages_known": ["English", "Malayalam"],
                "operating_hours": "08:00 AM - 08:00 PM",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.rto_license_number", "string", "Motor Vehicle Department testing authorization code"),
            ("data.government_fee", "number", "Government statutory fee in INR"),
            ("data.digital_certificate_instant", "boolean", "Instant Parivahan portal upload confirmation"),
            ("data.vehicles_supported", "array of strings", "Supported vehicle fuel classes")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/pollution_check/presentation/screens/pollution_check_detail_screen.dart",
            "repo": "lib/features/pollution_check/data/pollution_check_repository.dart",
            "model": "lib/features/pollution_check/domain/pollution_check_model.dart",
            "status": "Uses mock data in pollution_check_repository.dart"
        }
    )

    # 15. Marketplace Business Details
    add_api_documentation(
        api_num=15,
        name="Get Marketplace Business Details",
        endpoint="/api/market-place/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:97)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/market-place/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 15,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Yathra Certified Pre-Owned Hub",
                "categories": ["Used Cars", "Used Superbikes", "Commercial Vehicles"],
                "inspection_guarantee": "210-Point Technical Inspection Guarantee",
                "warranty_offered": "6 Months Engine & Gearbox Warranty",
                "financing_available": True,
                "insurance_assistance": True,
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.categories", "array of strings", "Vehicle inventory categories traded"),
            ("data.inspection_guarantee", "string", "Pre-delivery inspection verification statement"),
            ("data.financing_available", "boolean", "Loan & EMI assistance availability")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/marketplace/presentation/screens/marketplace_screen.dart",
            "repo": "lib/features/marketplace/data/marketplace_repository.dart",
            "model": "lib/features/marketplace/domain/marketplace_item_model.dart",
            "status": "Uses mock vehicle listings in marketplace_repository.dart"
        }
    )

    # 16. Vehicle Scrap Business Details
    add_api_documentation(
        api_num=16,
        name="Get Vehicle Scrap Business Details",
        endpoint="/api/vehicle-scrap/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:98)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/vehicle-scrap/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 16,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Kerala Eco-Scrap Registered Facility (RVSF)",
                "rvsf_authorization_code": "RVSF-KL-GOVT-041",
                "scrap_services": ["End-of-Life Vehicle Deregistration", "Free Towing to Scrap Yard", "Certificate of Deposit (COD) Issuance"],
                "price_quote_type": "Per Kilogram Weight / Live Scrap Index",
                "operating_hours": "09:00 AM - 06:00 PM",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.rvsf_authorization_code", "string", "Government registered vehicle scrapping facility license"),
            ("data.scrap_services", "array of strings", "Legal deregistration and recovery services"),
            ("data.price_quote_type", "string", "Methodology used to calculate scrap valuation")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/vehicle_scrap/presentation/screens/vehicle_scrap_screen.dart",
            "repo": "lib/features/vehicle_scrap/data/vehicle_scrap_repository.dart",
            "model": "lib/features/vehicle_scrap/domain/scrap_quote_model.dart",
            "status": "Uses mock data in vehicle_scrap_repository.dart"
        }
    )

    # 17. Ambulance Business Details
    add_api_documentation(
        api_num=17,
        name="Get Ambulance Business Details",
        endpoint="/api/ambulance/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:99)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/ambulance/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 17,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Lifeline 24/7 Cardiac & Trauma Ambulance",
                "ambulance_types": [
                    {"category": "Basic Life Support (BLS)", "equipment": ["Oxygen Cylinder", "Stretcher", "First Aid"]},
                    {"category": "Advanced Life Support (ALS)", "equipment": ["Ventilator", "Defibrillator", "Paramedic Onboard", "Syringe Pump"]},
                    {"category": "Patient Transport Vehicle (PTV)", "equipment": ["Wheelchair", "Foldable Stretcher"]}
                ],
                "base_fare": 1500.0,
                "per_km_rate": 35.0,
                "service_radius": 60,
                "emergency_24x7": True,
                "operating_hours": "24 Hours Emergency",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.ambulance_types", "array of objects", "Categories of medical vehicles and lifesaving equipment"),
            ("data.base_fare", "number", "Base emergency callout charge in INR"),
            ("data.per_km_rate", "number", "Per kilometer transfer tariff"),
            ("data.service_radius", "integer", "Emergency hospital transit coverage radius in km")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/ambulance/presentation/screens/ambulance_screen.dart",
            "repo": "lib/features/ambulance/data/ambulance_repository.dart",
            "model": "lib/features/ambulance/domain/ambulance_service_model.dart",
            "status": "Uses mock ambulance data in ambulance_repository.dart"
        }
    )

    # 18. Rental Business Details
    add_api_documentation(
        api_num=18,
        name="Get Rental Business Details",
        endpoint="/api/rental/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:100)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/rental/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 18,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Yathra Self-Drive Car & Bike Rentals",
                "rental_types_available": ["Self Drive Cars", "Self Drive Bikes"],
                "car_rental": {
                    "available_car_types": ["Hatchback", "Premium Sedan", "Compact SUV", "7-Seater MPV"],
                    "doorstep_car_delivery_available": True,
                    "why_choose_us": ["Zero Security Deposit Options", "Unlimited Kilometers Package", "Well-Maintained Clean Fleet", "Free 24/7 Roadside Assistance"]
                },
                "bike_rental": {
                    "available_bike_types": ["Scooter (Activa / Jupiter)", "Cruiser (Royal Enfield)", "Tourer (Himalayan / KTM)"],
                    "popular_rental_bikes": ["Royal Enfield Classic 350", "Yamaha Aerox 155", "Honda Activa 6G"],
                    "doorstep_bike_delivery_available": True,
                    "why_choose_us": ["Complimentary Helmets Provided", "Flexible Hourly & Daily Bookings"]
                },
                "security_deposit_rules": "Valid Driving License and Aadhaar required upon delivery",
                "operating_hours": "07:00 AM - 10:00 PM",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.car_rental", "object", "Car rental inventory specifications"),
            ("data.car_rental.available_car_types", "array of strings", "Car segment classifications"),
            ("data.car_rental.doorstep_car_delivery_available", "boolean", "Flag indicating whether cars are delivered to customer"),
            ("data.bike_rental", "object", "Two-wheeler rental fleet specifications"),
            ("data.bike_rental.popular_rental_bikes", "array of strings", "Featured bike models in fleet"),
            ("data.bike_rental.doorstep_bike_delivery_available", "boolean", "Flag for doorstep bike delivery")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/rentals/presentation/screens/car_rental_screen.dart & bike_rental_screen.dart",
            "repo": "lib/features/rentals/data/rental_repository.dart",
            "model": "lib/features/rentals/domain/rental_vehicle_model.dart",
            "status": "Currently loads local mock rental models in rental_repository.dart"
        }
    )

    # 19. Tyre Repair Business Details
    add_api_documentation(
        api_num=19,
        name="Get Tyre Repair Business Details",
        endpoint="/api/tyre-repair/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:101)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/tyre-repair/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 19,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Bridgestone & Michelin Tyre Care Center",
                "tyre_services": ["Tubeless Puncture Repair", "3D Wheel Alignment", "Computerized Wheel Balancing", "Nitrogen Inflation", "New Tyre Replacement"],
                "brands_supported": ["MRF", "Apollo", "Bridgestone", "Michelin", "CEAT", "Goodyear"],
                "doorstep_puncture_available": True,
                "operating_hours": "08:00 AM - 08:30 PM",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.tyre_services", "array of strings", "List of tyre fitting and repair operations"),
            ("data.brands_supported", "array of strings", "Tyre manufacturer brands stocked"),
            ("data.doorstep_puncture_available", "boolean", "Mobile puncture repair van availability")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/tyre_replacement/presentation/screens/tyre_replacement_screen.dart",
            "repo": "lib/features/tyre_replacement/data/tyre_replacement_repository.dart",
            "model": "lib/features/tyre_replacement/domain/tyre_service_model.dart",
            "status": "Uses mock data in tyre_replacement_repository.dart"
        }
    )

    # 20. Vehicle Care Business Details
    add_api_documentation(
        api_num=20,
        name="Get Vehicle Care Business Details",
        endpoint="/api/vehicle-care/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:102)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/vehicle-care/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 20,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Yathra Comprehensive Auto Health Clinic",
                "care_packages": [
                    {"package_name": "Monsoon Safety Check", "inspection_points": 40, "price": 499.0},
                    {"package_name": "Annual Maintenance Plan (Silver)", "inspection_points": 80, "price": 2499.0}
                ],
                "operating_hours": "08:30 AM - 07:00 PM",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.care_packages", "array of objects", "Curated preventive vehicle care packages"),
            ("data.care_packages[].inspection_points", "integer", "Number of checklist points verified"),
            ("data.care_packages[].price", "number", "Price in INR")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/vehicle_care/presentation/screens/vehicle_care_screen.dart",
            "repo": "lib/features/vehicle_care/data/vehicle_care_repository.dart",
            "model": "lib/features/vehicle_care/domain/vehicle_care_package_model.dart",
            "status": "Uses mock data in vehicle_care_repository.dart"
        }
    )

    # 21. Parking Business Details
    add_api_documentation(
        api_num=21,
        name="Get Parking Business Details",
        endpoint="/api/parking/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:103)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/parking/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 21,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "Metro Park & Ride Facility",
                "parking_type": "Multi-Level Covered Parking",
                "total_slots": 150,
                "available_slots": 42,
                "hourly_rate_two_wheeler": 20.0,
                "hourly_rate_four_wheeler": 50.0,
                "daily_pass_rate": 250.0,
                "amenities": ["CCTV Surveillance", "Security Guard", "EV Charging Point", "Valet Assistance"],
                "operating_hours": "24/7 All Days",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.parking_type", "string", "Type of parking structure (Covered, Open, Multi-level)"),
            ("data.total_slots", "integer", "Total parking bay capacity"),
            ("data.available_slots", "integer", "Live free parking bays available"),
            ("data.hourly_rate_four_wheeler", "number", "Hourly rate for 4-wheelers in INR"),
            ("data.daily_pass_rate", "number", "Full day parking pass tariff")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/parking/presentation/screens/parking_detail_screen.dart",
            "repo": "lib/features/parking/data/parking_repository.dart",
            "model": "lib/features/parking/domain/parking_slot_model.dart",
            "status": "Uses mock parking lot data in parking_repository.dart"
        }
    )

    # 22. Accessories Business Details
    add_api_documentation(
        api_num=22,
        name="Get Accessories Business Details",
        endpoint="/api/accessories/business-details",
        auth="Requires Authentication: Bearer Token (routes/api.php:104)",
        path_params=[],
        query_params=[("branch_id", "string", "No", "Branch identifier")],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/accessories/business-details",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "message": "Business details retrieved successfully",
            "data": {
                "id": 22,
                "provider_id": 30,
                "branch_id": "branch_1792823930_793",
                "business_name": "AutoStyle Car Audio & Accessories",
                "categories": ["Android Infotainment", "Seat Covers & Mats", "Dash Cams & Sensors", "LED Headlights & Fog Lamps", "Car Perfumes & Cleaners"],
                "installation_service_available": True,
                "brands_stocked": ["Sony", "Pioneer", "Blaupunkt", "Bosch", "70mai", "Phonocar"],
                "operating_hours": "10:00 AM - 08:30 PM",
                "status": "ACTIVE"
            }
        }, indent=2),
        response_params=[
            ("data.categories", "array of strings", "Product categories stocked in showroom"),
            ("data.installation_service_available", "boolean", "On-site technician installation availability"),
            ("data.brands_stocked", "array of strings", "Accessory manufacturers stocked")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/accessories/presentation/screens/accessories_screen.dart",
            "repo": "lib/features/accessories/data/accessories_repository.dart",
            "model": "lib/features/accessories/domain/accessory_product_model.dart",
            "status": "Uses mock catalog data in accessories_repository.dart"
        }
    )

    # 23. Driver Profile
    add_api_documentation(
        api_num=23,
        name="Get Driver Profile Details",
        endpoint="/api/driver/profile",
        auth="Requires Authentication: Bearer Token (routes/api.php:121)",
        path_params=[],
        query_params=[],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/driver/profile",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "data": {
                "id": 12,
                "user_id": 45,
                "name": "Suresh Babu",
                "license_number": "KL07 20120005432",
                "experience_years": 8,
                "vehicle_classes": ["Light Motor Vehicle (LMV)", "Heavy Passenger Vehicle (HPV)"],
                "languages_spoken": ["Malayalam", "English", "Tamil", "Hindi"],
                "rating": 4.9,
                "completed_trips": 540,
                "is_available": True,
                "contact_number": "9846123456"
            }
        }, indent=2),
        response_params=[
            ("data.name", "string", "Driver full name"),
            ("data.license_number", "string", "Government driving license number"),
            ("data.experience_years", "integer", "Years of professional driving experience"),
            ("data.vehicle_classes", "array of strings", "Vehicle categories driver is certified to operate"),
            ("data.languages_spoken", "array of strings", "Languages spoken fluently"),
            ("data.rating", "number", "Average customer rating score (1 to 5)"),
            ("data.is_available", "boolean", "Real-time dispatch availability status")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/drivers/presentation/screens/driver_detail_screen.dart",
            "repo": "lib/features/drivers/data/driver_repository.dart",
            "model": "lib/features/drivers/domain/driver_model.dart",
            "status": "Uses mock driver cards in driver_repository.dart"
        }
    )

    # 24. Mechanic Profile
    add_api_documentation(
        api_num=24,
        name="Get Mechanic Profile Details",
        endpoint="/api/mechanic/profile",
        auth="Requires Authentication: Bearer Token (routes/api.php:124)",
        path_params=[],
        query_params=[],
        headers=[("Authorization", "Bearer {sanctum_token}", "Sanctum authentication token")],
        sample_url="https://api.yathracare.com/api/mechanic/profile",
        success_code=200,
        response_json=json.dumps({
            "success": True,
            "data": {
                "id": 8,
                "user_id": 48,
                "name": "Rajesh Varma",
                "specialization": "Auto Electrical & Engine Tuning",
                "experience_years": 11,
                "certifications": ["Bosch Certified Auto Electrical Specialist", "ASE Master Technician"],
                "languages_spoken": ["Malayalam", "English", "Hindi"],
                "rating": 4.85,
                "is_available_for_roadside": True,
                "contact_number": "9745123987"
            }
        }, indent=2),
        response_params=[
            ("data.name", "string", "Mechanic full name"),
            ("data.specialization", "string", "Primary technical expertise domain"),
            ("data.experience_years", "integer", "Professional trade experience in years"),
            ("data.certifications", "array of strings", "Accredited technical certifications"),
            ("data.is_available_for_roadside", "boolean", "Availability for urgent roadside breakdown dispatch")
        ],
        error_responses=[{"code": 401, "title": "Unauthenticated", "json": json.dumps({"message": "Unauthenticated."}, indent=2)}],
        flutter_mapping={
            "screen": "lib/features/mechanics/presentation/screens/mechanic_detail_screen.dart",
            "repo": "lib/features/mechanics/data/mechanic_repository.dart",
            "model": "lib/features/mechanics/domain/mechanic_model.dart",
            "status": "Uses mock mechanic items in mechanic_repository.dart"
        }
    )

    doc.add_page_break()

    # ------------------ SECTION B: REQUIRED GET APIS MISSING ------------------
    sec_b_h = doc.add_heading(level=1)
    sec_b_run = sec_b_h.add_run("Section B — Required GET APIs Missing From Backend")
    sec_b_run.font.color.rgb = CRIMSON
    sec_b_run.font.bold = True

    p = doc.add_paragraph()
    alert_run = p.add_run("PROPOSED — NOT CURRENTLY IMPLEMENTED\n")
    alert_run.font.bold = True
    alert_run.font.color.rgb = CRIMSON
    alert_run.font.size = Pt(12)
    p.add_run(
        "The following 21 GET APIs are required by the Flutter User Application (yatracare-user) to replace hardcoded "
        "mock data in its data repositories. These endpoints do NOT currently exist in the Laravel backend routing table "
        "and represent the public customer discovery tier that must be built."
    )

    # Function to add missing API block
    def add_missing_api_documentation(m_num, title, purpose, method_endpoint, path_params, query_params, expected_json, flutter_file):
        h2 = doc.add_heading(level=2)
        h2_run = h2.add_run(f"B.{m_num} {title} (PROPOSED)")
        h2_run.font.color.rgb = CRIMSON
        h2_run.font.bold = True

        # Quick Table
        t = doc.add_table(rows=4, cols=2)
        t.alignment = WD_TABLE_ALIGNMENT.CENTER
        rows_data = [
            ("Required Purpose", purpose),
            ("Proposed Route", method_endpoint),
            ("Authentication", "Public / Optional Sanctum (Customer App)"),
            ("Flutter Consumer File", flutter_file)
        ]
        for idx, (label, val) in enumerate(rows_data):
            c0, c1 = t.rows[idx].cells[0], t.rows[idx].cells[1]
            c0.width = Inches(2.0)
            c1.width = Inches(4.5)
            c0.paragraphs[0].text = label
            c0.paragraphs[0].runs[0].font.bold = True
            c0.paragraphs[0].runs[0].font.color.rgb = DARK_GRAY
            c1.paragraphs[0].text = val
            set_cell_background(c0, "FFF5F5")
            set_cell_background(c1, "FFFFFF")
            set_cell_margins(c0, top=40, bottom=40, left=80, right=80)
            set_cell_margins(c1, top=40, bottom=40, left=80, right=80)
        set_table_borders(t, color="FEB2B2")

        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(6)

        # Path & Query Parameters
        h3 = doc.add_heading(level=3)
        h3.add_run("Expected Parameters").font.color.rgb = SLATE
        if not path_params and not query_params:
            doc.add_paragraph("None")
        else:
            all_params = []
            if path_params:
                for p_item in path_params:
                    all_params.append([p_item[0], "Path", p_item[1], "Yes", p_item[2]])
            if query_params:
                for q_item in query_params:
                    all_params.append([q_item[0], "Query", q_item[1], q_item[2], q_item[3]])
            
            pt = doc.add_table(rows=len(all_params)+1, cols=5)
            pt.alignment = WD_TABLE_ALIGNMENT.CENTER
            headers_p = ["Parameter", "Type", "Data Type", "Required", "Purpose"]
            for c_idx, h_text in enumerate(headers_p):
                c = pt.rows[0].cells[c_idx]
                c.paragraphs[0].text = h_text
                c.paragraphs[0].runs[0].font.bold = True
                set_cell_background(c, "FED7D7")
            for r_idx, param in enumerate(all_params):
                row = pt.rows[r_idx+1]
                for c_idx, val in enumerate(param):
                    row.cells[c_idx].paragraphs[0].text = val
            set_table_borders(pt, color="E2E8F0")

        # Suggested Response JSON Structure
        h3 = doc.add_heading(level=3)
        h3.add_run("Suggested Response JSON Structure (Contract Specification)").font.color.rgb = SLATE
        res_p = doc.add_paragraph()
        res_p.paragraph_format.left_indent = Inches(0.2)
        res_run = res_p.add_run(expected_json)
        res_run.font.name = "Consolas"
        res_run.font.size = Pt(8.5)
        res_run.font.color.rgb = DARK_GRAY

        doc.add_paragraph().paragraph_format.space_after = Pt(14)

    # ------------------ ADD ALL 21 PROPOSED GET APIS ------------------

    # B.1 Workshops Discovery
    add_missing_api_documentation(
        m_num=1,
        title="Discover Nearby Workshops",
        purpose="Search and list active automotive repair workshops based on user geo-location, distance radius, and vehicle brand filters.",
        method_endpoint="GET /api/user/services/workshops",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "User current GPS latitude coordinate"),
            ("longitude", "number", "Yes", "User current GPS longitude coordinate"),
            ("radius", "integer", "No", "Search radius in kilometers (default 15)"),
            ("vehicle_type", "string", "No", "Filter by vehicle type (e.g. 'Two Wheeler', 'Four Wheeler')"),
            ("brand", "string", "No", "Filter by car/bike manufacturer brand"),
            ("search", "string", "No", "Keyword search query for workshop name")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "provider_id": 30,
                    "branch_id": "branch_1792823930_793",
                    "workshop_name": "Kochi Precision Motors",
                    "rating": 4.8,
                    "review_count": 64,
                    "distance_km": 2.4,
                    "address": "123 MG Road, Ernakulam, Kerala 682016",
                    "latitude": 9.9816,
                    "longitude": 76.2999,
                    "contact_number": "7559811652",
                    "whatsapp_number": "7559811652",
                    "workshop_type": "Multi-Brand Authorized Service",
                    "supported_brands": ["Maruti", "Hyundai", "Toyota", "Tata"],
                    "services": ["General Service", "Brakes", "Diagnostics"],
                    "is_open_now": True,
                    "working_hours": "08:30 AM - 07:00 PM"
                }
            ],
            "total": 1
        }, indent=2),
        flutter_file="lib/features/workshops/data/workshop_repository.dart (Replaces getMockWorkshops())"
    )

    # B.2 Fuel Stations Discovery
    add_missing_api_documentation(
        m_num=2,
        title="Discover Nearby Fuel Stations",
        purpose="Locate nearest petrol pumps, diesel outlets, CNG dispensing stations, and Auto LPG hubs with live operating status.",
        method_endpoint="GET /api/user/services/fuel-stations",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "User GPS latitude"),
            ("longitude", "number", "Yes", "User GPS longitude"),
            ("fuel_type", "string", "No", "Filter by fuel: Petrol, Diesel, CNG, Auto LPG"),
            ("is_24_hours", "boolean", "No", "Filter only 24/7 stations")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "station_id": 8,
                    "name": "Indian Oil Highway Point",
                    "brand": "IOCL",
                    "distance_km": 1.2,
                    "latitude": 9.9984,
                    "longitude": 76.3112,
                    "address": "NH 66 Bypass, Palarivattom, Kochi",
                    "available_fuels": ["Petrol", "Diesel", "CNG"],
                    "is_24_hours": True,
                    "amenities": ["Air", "Restrooms", "ATM"]
                }
            ]
        }, indent=2),
        flutter_file="lib/features/fuel/data/fuel_repository.dart (Replaces getMockFuelStations())"
    )

    # B.3 Taxi Cabs & Booking Discovery
    add_missing_api_documentation(
        m_num=3,
        title="Discover Available Taxi Cabs & Fare Estimates",
        purpose="List available taxi categories (Sedan, SUV, Hatchback) and calculate real-time estimated trip fares.",
        method_endpoint="GET /api/user/services/taxi-cabs",
        path_params=[],
        query_params=[
            ("pickup_lat", "number", "Yes", "Pickup point latitude"),
            ("pickup_lng", "number", "Yes", "Pickup point longitude"),
            ("drop_lat", "number", "Yes", "Destination drop latitude"),
            ("drop_lng", "number", "Yes", "Destination drop longitude"),
            ("category", "string", "No", "Filter by category: Sedan, SUV, Hatchback")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "category": "Sedan",
                    "model_example": "Maruti Dzire / Toyota Etios",
                    "capacity": 4,
                    "estimated_fare": 320.0,
                    "distance_km": 14.5,
                    "estimated_arrival_minutes": 6,
                    "currency": "INR"
                },
                {
                    "category": "SUV",
                    "model_example": "Toyota Innova Crysta",
                    "capacity": 7,
                    "estimated_fare": 580.0,
                    "distance_km": 14.5,
                    "estimated_arrival_minutes": 9,
                    "currency": "INR"
                }
            ]
        }, indent=2),
        flutter_file="lib/features/taxi_service/data/taxi_repository.dart (Replaces mock taxi cabs)"
    )

    # B.4 Towing Discovery
    add_missing_api_documentation(
        m_num=4,
        title="Discover Nearby Emergency Towing Services",
        purpose="Locate nearest flatbed towing trucks and breakdown recovery operators with estimated dispatch time and base pricing.",
        method_endpoint="GET /api/user/services/towing-operators",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "Breakdown location latitude"),
            ("longitude", "number", "Yes", "Breakdown location longitude"),
            ("truck_type", "string", "No", "Filter: Flatbed, Wheel-lift, Crane")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "provider_id": 30,
                    "operator_name": "Kerala Quick Towing",
                    "distance_km": 3.8,
                    "estimated_eta_minutes": 15,
                    "contact_number": "7559811652",
                    "base_fee": 1200.0,
                    "per_km_fee": 45.0,
                    "truck_type": "Flatbed Tow Truck"
                }
            ]
        }, indent=2),
        flutter_file="lib/features/towing/data/towing_repository.dart (Replaces getMockTowingServices())"
    )

    # B.5 EV Charging Discovery
    add_missing_api_documentation(
        m_num=5,
        title="Discover EV Charging Stations with Live Gun Availability",
        purpose="Retrieve active EV charging hubs, connector types (CCS2, Type-2), power rating (kW), and live free gun counts.",
        method_endpoint="GET /api/user/services/ev-charging-stations",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "User latitude"),
            ("longitude", "number", "Yes", "User longitude"),
            ("connector_type", "string", "No", "Filter: CCS2, Type 2, CHAdeMO"),
            ("min_power_kw", "integer", "No", "Filter minimum fast charge capacity")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "station_id": 6,
                    "name": "VoltPoint Superchargers Edappally",
                    "distance_km": 2.1,
                    "latitude": 10.0248,
                    "longitude": 76.3082,
                    "guns": [
                        {"type": "CCS2 (60kW)", "status": "AVAILABLE", "price_per_unit": 18.5},
                        {"type": "Type-2 (22kW)", "status": "OCCUPIED", "price_per_unit": 14.0}
                    ],
                    "amenities": ["Restrooms", "Cafeteria"]
                }
            ]
        }, indent=2),
        flutter_file="lib/features/ev_charging/data/ev_charging_repository.dart (Replaces getMockEvStations())"
    )

    # B.6 Ambulance Discovery
    add_missing_api_documentation(
        m_num=6,
        title="Discover Emergency Ambulance Dispatch Providers",
        purpose="Find verified nearest medical ambulances (BLS/ALS) with one-touch calling and live emergency dispatch capability.",
        method_endpoint="GET /api/user/services/ambulances",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "Patient GPS latitude"),
            ("longitude", "number", "Yes", "Patient GPS longitude"),
            ("type", "string", "No", "Filter: BLS, ALS, Patient Transport")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "provider_id": 17,
                    "service_name": "Lifeline 24/7 Cardiac & Trauma Ambulance",
                    "distance_km": 1.8,
                    "contact_phone": "9847000108",
                    "type": "Advanced Life Support (ALS)",
                    "equipment": ["Ventilator", "Defibrillator", "Oxygen"],
                    "eta_minutes": 10
                }
            ]
        }, indent=2),
        flutter_file="lib/features/ambulance/data/ambulance_repository.dart (Replaces getMockAmbulance())"
    )

    # B.7 Self-Drive Car & Bike Rental Discovery
    add_missing_api_documentation(
        m_num=7,
        title="Discover Self-Drive Rental Cars & Bikes",
        purpose="List available rental vehicles filtered by city/hub, dates, fuel type, transmission, and pricing.",
        method_endpoint="GET /api/user/services/rentals/vehicles",
        path_params=[],
        query_params=[
            ("type", "string", "Yes", "Vehicle category: 'car' or 'bike'"),
            ("city", "string", "No", "City name: 'Kochi', 'Trivandrum', etc."),
            ("start_date", "string", "No", "Booking start date (YYYY-MM-DD)"),
            ("end_date", "string", "No", "Booking end date (YYYY-MM-DD)"),
            ("transmission", "string", "No", "Manual or Automatic")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "vehicle_id": 41,
                    "provider_id": 30,
                    "title": "Hyundai Creta 1.5 SX Automatic",
                    "type": "car",
                    "transmission": "Automatic",
                    "fuel_type": "Petrol",
                    "seating_capacity": 5,
                    "price_per_day": 2400.0,
                    "image_url": "https://api.yathracare.com/storage/rentals/creta.png",
                    "doorstep_delivery": True,
                    "deposit_amount": 0.0
                }
            ]
        }, indent=2),
        flutter_file="lib/features/rentals/data/rental_repository.dart (Replaces getMockRentalCars/Bikes())"
    )

    # B.8 Doorstep Mechanic Services Discovery
    add_missing_api_documentation(
        m_num=8,
        title="Discover Doorstep Mechanic Services & Bookings",
        purpose="List mobile mechanics and at-home service packages available at user's current residential address.",
        method_endpoint="GET /api/user/services/doorstep-mechanics",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "Customer residence latitude"),
            ("longitude", "number", "Yes", "Customer residence longitude"),
            ("vehicle_type", "string", "No", "Two Wheeler / Four Wheeler")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "provider_id": 9,
                    "name": "Rapid Mobile Mechanic",
                    "service_charge": 250.0,
                    "rating": 4.8,
                    "supported_services": ["General Service", "Battery Jumpstart", "Flat Tyre", "Oil Change"],
                    "next_available_slot": "Today, 02:00 PM"
                }
            ]
        }, indent=2),
        flutter_file="lib/features/doorstep/data/doorstep_repository.dart"
    )

    # B.9 Service Stations Discovery
    add_missing_api_documentation(
        m_num=9,
        title="Discover Nearby Service Stations & Car Washes",
        purpose="List nearest auto cleaning hubs with wash bay pricing, wait times, and package menus.",
        method_endpoint="GET /api/user/services/service-stations",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "User latitude"),
            ("longitude", "number", "Yes", "User longitude"),
            ("service", "string", "No", "Foam Wash, Underbody Wash, Detailing")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "station_id": 11,
                    "name": "Sparkle Pitstop & Auto Care",
                    "distance_km": 2.8,
                    "wash_packages": [
                        {"name": "Express Foam Wash", "price": 400.0},
                        {"name": "Complete Deep Clean", "price": 1200.0}
                    ],
                    "operating_hours": "08:00 AM - 08:00 PM"
                }
            ]
        }, indent=2),
        flutter_file="lib/features/service_station/data/service_station_repository.dart"
    )

    # B.10 Vehicle Detailing Discovery
    add_missing_api_documentation(
        m_num=10,
        title="Discover Vehicle Detailing Studios & Studios",
        purpose="Browse premium detailing studios providing Ceramic, PPF, and interior restoration packages.",
        method_endpoint="GET /api/user/services/detailing-studios",
        path_params=[],
        query_params=[
            ("city", "string", "No", "City location filter"),
            ("package_type", "string", "No", "PPF, Ceramic, Interior")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "studio_id": 2,
                    "name": "Ceramic Pro Kochi Studio",
                    "rating": 4.9,
                    "packages": ["9H Ceramic Coating", "Paint Protection Film (PPF)"],
                    "warranty": "5 Years",
                    "starting_price": 8500.0
                }
            ]
        }, indent=2),
        flutter_file="lib/features/vehicle_details/data/vehicle_details_repository.dart"
    )

    # B.11 Tyre Repair & Shops Discovery
    add_missing_api_documentation(
        m_num=11,
        title="Discover Tyre Repair Shops & Mobile Puncture Units",
        purpose="Find tyre puncture workshops and mobile tyre repair units operating in user's vicinity.",
        method_endpoint="GET /api/user/services/tyre-shops",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "User GPS latitude"),
            ("longitude", "number", "Yes", "User GPS longitude"),
            ("doorstep_puncture", "boolean", "No", "Filter for mobile vans")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "shop_id": 19,
                    "name": "Bridgestone & Michelin Tyre Care",
                    "distance_km": 1.5,
                    "doorstep_service": True,
                    "contact": "7559811652",
                    "services": ["Tubeless Puncture", "Alignment", "Balancing"]
                }
            ]
        }, indent=2),
        flutter_file="lib/features/tyre_replacement/data/tyre_replacement_repository.dart"
    )

    # B.12 Pollution Testing Discovery
    add_missing_api_documentation(
        m_num=12,
        title="Discover RTO Certified Pollution Testing Centers",
        purpose="Locate nearest government authorized vehicle smoke testing stations with digital certificate upload.",
        method_endpoint="GET /api/user/services/pollution-centers",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "User GPS latitude"),
            ("longitude", "number", "Yes", "User GPS longitude"),
            ("fuel", "string", "No", "Petrol, Diesel, CNG")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "center_id": 13,
                    "name": "RTO Authorized Emission Testing Center",
                    "license_no": "KL-07-PUC-2024-889",
                    "distance_km": 0.9,
                    "fee": 100.0,
                    "digital_instant_certificate": True
                }
            ]
        }, indent=2),
        flutter_file="lib/features/pollution_check/data/pollution_check_repository.dart"
    )

    # B.13 Vehicle Care Packages Discovery
    add_missing_api_documentation(
        m_num=13,
        title="Discover Curated Vehicle Care & Maintenance Plans",
        purpose="List seasonal and routine inspection maintenance packages that users can purchase or subscribe to.",
        method_endpoint="GET /api/user/services/care-packages",
        path_params=[],
        query_params=[("vehicle_type", "string", "No", "Car or Bike")],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "package_id": 1,
                    "title": "Monsoon Safety Check",
                    "price": 499.0,
                    "checklist_count": 40,
                    "description": "Brakes, tyres, wipers, battery, and electrical insulation check"
                }
            ]
        }, indent=2),
        flutter_file="lib/features/vehicle_care/data/vehicle_care_repository.dart"
    )

    # B.14 Parking Lots Discovery
    add_missing_api_documentation(
        m_num=14,
        title="Discover Parking Lots & Real-Time Slot Availability",
        purpose="Find nearby secure parking spaces with live vacancy count, hourly rates, and directions.",
        method_endpoint="GET /api/user/services/parking-lots",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "Destination GPS latitude"),
            ("longitude", "number", "Yes", "Destination GPS longitude"),
            ("vehicle_type", "string", "No", "Two Wheeler / Four Wheeler")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "parking_id": 21,
                    "lot_name": "Metro Park & Ride Edappally",
                    "distance_km": 0.4,
                    "hourly_rate": 50.0,
                    "available_slots": 42,
                    "total_slots": 150,
                    "is_covered": True,
                    "has_ev_charging": True
                }
            ]
        }, indent=2),
        flutter_file="lib/features/parking/data/parking_repository.dart"
    )

    # B.15 Marketplace Listings Discovery
    add_missing_api_documentation(
        m_num=15,
        title="Discover Marketplace Pre-Owned Vehicle Listings",
        purpose="Search and filter verified pre-owned cars, bikes, and commercial vehicles listed for sale.",
        method_endpoint="GET /api/user/services/marketplace/listings",
        path_params=[],
        query_params=[
            ("category", "string", "No", "cars, bikes, commercial"),
            ("min_price", "number", "No", "Minimum budget"),
            ("max_price", "number", "No", "Maximum budget"),
            ("brand", "string", "No", "Manufacturer brand name")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "listing_id": 105,
                    "title": "2021 Maruti Swift ZXi Plus",
                    "price": 680000.0,
                    "kms_driven": 28400,
                    "fuel_type": "Petrol",
                    "transmission": "Manual",
                    "inspection_score": "9.2/10",
                    "thumbnail": "https://api.yathracare.com/storage/market/swift.jpg"
                }
            ]
        }, indent=2),
        flutter_file="lib/features/marketplace/data/marketplace_repository.dart"
    )

    # B.16 Accessories Catalog Discovery
    add_missing_api_documentation(
        m_num=16,
        title="Discover Vehicle Accessories Catalog",
        purpose="Browse vehicle accessories, infotainment gadgets, dash cams, and interior styling products.",
        method_endpoint="GET /api/user/services/accessories/products",
        path_params=[],
        query_params=[
            ("category", "string", "No", "Audio, Lighting, Interior, Security"),
            ("search", "string", "No", "Product name search query")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "product_id": 78,
                    "title": "70mai Dash Cam Pro Plus+ A500S Dual Vision",
                    "price": 10499.0,
                    "discount_price": 8999.0,
                    "rating": 4.8,
                    "in_stock": True,
                    "image": "https://api.yathracare.com/storage/accessories/dashcam.jpg"
                }
            ]
        }, indent=2),
        flutter_file="lib/features/accessories/data/accessories_repository.dart"
    )

    # B.17 Vehicle Scrap Centers Discovery
    add_missing_api_documentation(
        m_num=17,
        title="Discover Certified Vehicle Scrapping Facilities (RVSF)",
        purpose="Find authorized government scrappage centers for end-of-life vehicle quotes and COD certificate issuance.",
        method_endpoint="GET /api/user/services/scrap-centers",
        path_params=[],
        query_params=[("city", "string", "No", "City location filter")],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "center_id": 16,
                    "name": "Kerala Eco-Scrap Registered Facility (RVSF)",
                    "rvsf_code": "RVSF-KL-GOVT-041",
                    "free_towing": True,
                    "instant_cod": True,
                    "contact": "7559811652"
                }
            ]
        }, indent=2),
        flutter_file="lib/features/vehicle_scrap/data/vehicle_scrap_repository.dart"
    )

    # B.18 On-Demand Drivers Discovery
    add_missing_api_documentation(
        m_num=18,
        title="Discover On-Demand Professional Drivers",
        purpose="Search verified on-demand acting drivers for personal vehicles, outstation trips, and night drives.",
        method_endpoint="GET /api/user/services/drivers",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "User latitude"),
            ("longitude", "number", "Yes", "User longitude"),
            ("trip_type", "string", "No", "City Hourly, Outstation, One-Way")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "driver_id": 12,
                    "name": "Suresh Babu",
                    "experience_years": 8,
                    "rating": 4.9,
                    "trips": 540,
                    "hourly_rate": 150.0,
                    "languages": ["Malayalam", "English", "Hindi"],
                    "is_available": True
                }
            ]
        }, indent=2),
        flutter_file="lib/features/drivers/data/driver_repository.dart"
    )

    # B.19 Mechanics Discovery
    add_missing_api_documentation(
        m_num=19,
        title="Discover Independent Mechanics for Emergency Breakdown",
        purpose="Find certified independent freelance mechanics nearby for urgent roadside breakdown assistance.",
        method_endpoint="GET /api/user/services/mechanics",
        path_params=[],
        query_params=[
            ("latitude", "number", "Yes", "Breakdown latitude"),
            ("longitude", "number", "Yes", "Breakdown longitude"),
            ("specialization", "string", "No", "Electrical, Engine, Brakes, Tyre")
        ],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "mechanic_id": 8,
                    "name": "Rajesh Varma",
                    "specialization": "Auto Electrical & Engine Tuning",
                    "rating": 4.85,
                    "distance_km": 1.4,
                    "is_available_now": True,
                    "contact_phone": "9745123987"
                }
            ]
        }, indent=2),
        flutter_file="lib/features/mechanics/data/mechanic_repository.dart"
    )

    # B.20 User Profile & Saved Addresses
    add_missing_api_documentation(
        m_num=20,
        title="Get Customer Profile & Saved Addresses",
        purpose="Retrieve authenticated user profile data, loyalty points, and saved home/work service delivery addresses.",
        method_endpoint="GET /api/user/profile",
        path_params=[],
        query_params=[],
        expected_json=json.dumps({
            "success": True,
            "data": {
                "user_id": 105,
                "name": "Rahul Menon",
                "phone": "9876543210",
                "email": "rahul.menon@example.com",
                "profile_picture": "https://api.yathracare.com/storage/users/rahul.jpg",
                "saved_addresses": [
                    {
                        "id": 1,
                        "title": "Home",
                        "address_line": "Flat 4B, Silver Heights, Kadavanthra",
                        "landmark": "Near Junction",
                        "latitude": 9.9674,
                        "longitude": 76.2991,
                        "is_default": True
                    }
                ]
            }
        }, indent=2),
        flutter_file="lib/features/profile/data/profile_repository.dart & lib/features/address/data/address_repository.dart"
    )

    # B.21 User Registered Vehicles
    add_missing_api_documentation(
        m_num=21,
        title="Get Customer Registered Vehicles",
        purpose="Retrieve user's garage of registered vehicles (Cars, Bikes) for fast auto-selection during service bookings.",
        method_endpoint="GET /api/user/vehicles",
        path_params=[],
        query_params=[],
        expected_json=json.dumps({
            "success": True,
            "data": [
                {
                    "vehicle_id": 204,
                    "vehicle_type": "Four Wheeler",
                    "brand": "Hyundai",
                    "model": "Creta",
                    "fuel_type": "Petrol",
                    "registration_number": "KL 07 CD 4455",
                    "is_primary": True
                },
                {
                    "vehicle_id": 205,
                    "vehicle_type": "Two Wheeler",
                    "brand": "Royal Enfield",
                    "model": "Classic 350",
                    "fuel_type": "Petrol",
                    "registration_number": "KL 07 BB 1212",
                    "is_primary": False
                }
            ]
        }, indent=2),
        flutter_file="lib/features/profile/data/vehicle_repository.dart"
    )

    # ------------------ SAVE DOCUMENT ------------------
    output_path = r"c:\xampp\htdocs\yathra_care_main\yathra_care\Yathra_Care_User_App_GET_API_Documentation.docx"
    doc.save(output_path)
    print(f"Document successfully saved at: {output_path}")

if __name__ == "__main__":
    create_document()
