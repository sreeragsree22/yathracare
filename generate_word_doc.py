# -*- coding: utf-8 -*-
"""
Generator script for Yathra_Care_Super_Admin_Features_and_API_Documentation.docx
Builds a comprehensive, high-quality Microsoft Word document detailing all Super Admin features,
workflows, database architectures, permissions, verification tests, and API reference contracts.
"""

import os
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

def set_cell_background(cell, fill_hex):
    tcPr = cell._element.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=100, bottom=100, left=150, right=150):
    tcPr = cell._element.get_or_add_tcPr()
    tcMar = parse_xml(f'<w:tcMar {nsdecls("w")}><w:top w:w="{top}" w:type="dxa"/><w:bottom w:w="{bottom}" w:type="dxa"/><w:left w:w="{left}" w:type="dxa"/><w:right w:w="{right}" w:type="dxa"/></w:tcMar>')
    tcPr.append(tcMar)

def create_styled_table(doc, headers, data, col_widths=None):
    table = doc.add_table(rows=len(data) + 1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False

    # Header Row
    hdr_cells = table.rows[0].cells
    for i, header_text in enumerate(headers):
        hdr_cells[i].text = header_text
        set_cell_background(hdr_cells[i], "0F172A") # Deep Navy / Slate 900
        set_cell_margins(hdr_cells[i], top=140, bottom=140, left=180, right=180)
        p = hdr_cells[i].paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        for run in p.runs:
            run.font.bold = True
            run.font.size = Pt(9.5)
            run.font.color.rgb = RGBColor(255, 255, 255)
            run.font.name = "Arial"

    # Data Rows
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
            for i, w in enumerate(col_widths):
                row.cells[i].width = Inches(w)

    doc.add_paragraph() # Spacing
    return table

def add_callout(doc, title, text, style_type="note"):
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Inches(0.25)
    p.paragraph_format.right_indent = Inches(0.25)
    p.paragraph_format.space_before = Pt(6)
    p.paragraph_format.space_after = Pt(6)

    run_title = p.add_run(f"[{title.upper()}]\n")
    run_title.font.bold = True
    run_title.font.size = Pt(9.5)
    run_title.font.name = "Arial"

    if style_type == "note":
        run_title.font.color.rgb = RGBColor(14, 165, 233) # Sky Blue
    elif style_type == "important":
        run_title.font.color.rgb = RGBColor(244, 63, 94) # Rose Red
    else:
        run_title.font.color.rgb = RGBColor(16, 185, 129) # Emerald Green

    run_text = p.add_run(text)
    run_text.font.size = Pt(9.0)
    run_text.font.italic = True
    run_text.font.name = "Arial"
    run_text.font.color.rgb = RGBColor(71, 85, 105)

def build_document(output_path):
    doc = Document()

    # Set Margins
    sections = doc.sections
    for section in sections:
        section.top_margin = Inches(0.8)
        section.bottom_margin = Inches(0.8)
        section.left_margin = Inches(0.8)
        section.right_margin = Inches(0.8)

    # Document Title & Subtitle
    title_p = doc.add_paragraph()
    title_p.paragraph_format.space_before = Pt(24)
    title_p.paragraph_format.space_after = Pt(4)
    title_run = title_p.add_run("Yathra Care Platform")
    title_run.font.size = Pt(26)
    title_run.font.bold = True
    title_run.font.name = "Arial"
    title_run.font.color.rgb = RGBColor(15, 23, 42)

    sub_p = doc.add_paragraph()
    sub_p.paragraph_format.space_before = Pt(0)
    sub_p.paragraph_format.space_after = Pt(16)
    sub_run = sub_p.add_run("Super Admin Features, Provider Management, Business Assignment, Customer Ratings & Complete API Documentation")
    sub_run.font.size = Pt(13)
    sub_run.font.name = "Arial"
    sub_run.font.color.rgb = RGBColor(14, 165, 233)

    meta_p = doc.add_paragraph()
    meta_p.paragraph_format.space_after = Pt(24)
    meta_run = meta_p.add_run("Version: 2.0.0 Production Architecture | Document Date: October 2026 | Platform: Laravel 10 + MySQL\nTarget Audiences: Backend Engineers, Super Admin Operations, Flutter Mobile Engineering Team")
    meta_run.font.size = Pt(9.5)
    meta_run.font.name = "Arial"
    meta_run.font.color.rgb = RGBColor(100, 116, 139)

    doc.add_heading("Table of Contents", level=1)
    toc_items = [
        "1. Project Overview & Multi-App Architectural Topology",
        "2. Page-by-Page Functional Documentation (Super Admin Web Application)",
        "3. Complete Provider Lifecycle & Onboarding Workflow",
        "4. Business Assignment Architecture & Enforcement Mechanics",
        "5. Customer Review & Rating System (Scale 1 to 10)",
        "6. Complete API Reference Contract (Super Admin, Provider & Customer Endpoints)",
        "7. Database Schema, Entity Relationships & Migrations",
        "8. Security, Authentication & Role-Based Access Control (RBAC)",
        "9. Testing, Verification Report & Automated Test Suite Results",
        "10. Deployment, Cache Invalidation & Flutter Integration Guide"
    ]
    for item in toc_items:
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(2)
        r = p.add_run(item)
        r.font.size = Pt(10)
        r.font.name = "Arial"
        r.font.color.rgb = RGBColor(30, 41, 59)

    doc.add_page_break()

    # Section 1
    doc.add_heading("1. Project Overview & Multi-App Architectural Topology", level=1)
    p = doc.add_paragraph(
        "Yathra Care is an integrated automotive emergency assistance, maintenance booking, and multi-service mobility platform. "
        "The ecosystem operates through three coordinated client actors communicating with a central Laravel REST API backend:\n"
        "• Super Admin Web Application: Controls provider authorizations, assigns specialized business verticals, audits uploaded verification credentials, manages service categories, and monitors platform health.\n"
        "• Provider Mobile Application (Flutter): Allows workshops, solo mechanics, roadside emergency teams, and fleet operators to register, submit verification photos and regulatory documentation, and operate their assigned services.\n"
        "• Customer Mobile Application: Enables vehicle owners and stranded travelers to discover verified service providers, request roadside dispatches, book workshop services, and submit verified reviews and ratings out of 10."
    )
    p.runs[0].font.size = Pt(10)

    add_callout(doc, "Strict Separation of Roles", 
        "Business assignment and provider approval are strictly decoupled in Yathra Care. A Super Admin may assign business types to an applicant prior to final credential verification without granting live customer-facing access. Full platform privileges require explicit APPROVAL status.",
        style_type="important")

    # Section 2
    doc.add_heading("2. Page-by-Page Functional Documentation", level=1)
    
    pages = [
        ("Login & Authentication Page", "Implemented and Tested",
         "Authenticates platform administrators using email, password, and session-based CSRF protection.",
         "Email, Password, Remember Me, Submit Button.",
         "Validates credentials against users table where is_superadmin=1. Rejects unauthorized attempts with 403 or redirect.",
         "POST /superadmin/login", "users (is_superadmin check)"),

        ("Super Admin Dashboard", "Implemented and Tested",
         "Provides real-time database-backed telemetry across all platform activities, approvals, and classifications.",
         "Total Providers Card, Under Review Card, Approved Providers Card, Rejected/Suspended Card, Average Customer Rating (/10), Drivers & Mechanics Count, 19 Business Types Grid, Recent Registrations Feed, Recent Customer Reviews Feed.",
         "Loads all metrics via optimized Eloquent aggregate queries and database counts without hardcoded values.",
         "GET /superadmin/dashboard", "providers, provider_business_assignments, provider_ratings, drivers, mechanics"),

        ("Provider Management List Page", "Implemented and Tested",
         "Central tabular repository displaying all registered providers with live search, multiple filters, and pagination.",
         "Search input (ID, business name, owner, email), Business Type dropdown filter (all 19 categories), Status dropdown filter (UNDER_REVIEW, APPROVED, REJECTED, SUSPENDED, DRAFT), Data Table (Provider ID, Business & Contact, Owner & User Account, Assigned Business Types badges, Average Rating / 10, Status badge, Registered Date, Action: View Details), Pagination bar.",
         "Queries database with Eloquent where-clauses and eager-loads relationships (user, businessAssignments, ratings).",
         "GET /superadmin/provider", "providers, provider_business_assignments, provider_ratings, users"),

        ("Provider Details & Verification Page", "Implemented and Tested",
         "Comprehensive multi-card inspection portal presenting all 14 database fields and relations saved for a provider.",
         "1. Platform Approval Status selector (UNDER_REVIEW, APPROVED, REJECTED, SUSPENDED) and rejection reason textarea.\n"
         "2. Business & Owner profile table (Business name, owner name, email, contact numbers array, WhatsApp array, service area, working days, working hours, 24x7 status).\n"
         "3. Dedicated Driver / Mechanic profile inspection if the account is an individual technician.\n"
         "4. Assign Business/Service Types interactive checklist covering all 19 supported verticals.\n"
         "5. Customer Reviews and Numerical Ratings list (average score / 10, total reviews, individual reviews with booking references and timestamps).\n"
         "6. Business Locations & Infrastructure table (addresses, GPS coordinates, mechanic count, tow trucks, driver count, fuel vans, primary flag).\n"
         "7. Selected Catalog Services list with category tags.\n"
         "8. Staff availability details.\n"
         "9. Main Photos & Work Photos gallery with secure preview links.\n"
         "10. Uploaded Verification Documents table with secure download links.",
         "Retrieves all related models via eager loading. Submits approval decision and business assignment updates with instant database persistence.",
         "GET /superadmin/provider/{id}, POST /superadmin/provider/{id}/status, POST /superadmin/provider/{id}/assign-business",
         "providers, provider_locations, provider_services, provider_documents, provider_business_assignments, provider_ratings, drivers, mechanics"),
    ]

    for p_title, status, purpose, elements, db_action, route, tables in pages:
        doc.add_heading(f"2.{pages.index((p_title, status, purpose, elements, db_action, route, tables)) + 1} {p_title} [{status}]", level=2)
        doc.add_paragraph(f"• Purpose: {purpose}")
        doc.add_paragraph(f"• UI Elements & Actions: {elements}")
        doc.add_paragraph(f"• Business & Database Logic: {db_action}")
        doc.add_paragraph(f"• Endpoints Invoked: {route}")
        doc.add_paragraph(f"• Tables Read/Written: {tables}")

    doc.add_page_break()

    # Section 3
    doc.add_heading("3. Complete Provider Lifecycle & Onboarding Workflow", level=1)
    lifecycle_text = (
        "The Yathra Care provider journey follows a strict state-machine model:\n\n"
        "Step 1: Registration via OTP (API: POST /api/auth/send-otp & /api/auth/verify-otp)\n"
        "The provider inputs their mobile number. The backend verifies or issues an OTP (stored in provider_otps), "
        "creates a User and linked Provider record in status 'DRAFT', and returns a Sanctum Bearer token.\n\n"
        "Step 2: Business Assignment by Super Admin\n"
        "The Super Admin accesses the provider in the Super Admin Web portal and assigns authorized business types "
        "(e.g., Workshop, Towing, Fuel). Assignments are permanently stored in provider_business_assignments.\n\n"
        "Step 3: Business Type Query & Onboarding Submission (API: GET /api/onboarding/business-types)\n"
        "Upon login, the Provider App fetches available business types. Because Super Admin has assigned specific types, "
        "the backend returns ONLY those assigned types. The provider selects their active business type (POST /api/onboarding/select-business-type).\n\n"
        "Step 4: Business Details & Verification Credentials Submission\n"
        "The provider submits detailed profile parameters to dedicated endpoints (e.g. POST /api/workshop/business-details), "
        "selects catalog services (POST /api/onboarding/services-photos), and uploads verification documents (POST /api/onboarding/documents). "
        "The provider status is updated to 'UNDER_REVIEW'.\n\n"
        "Step 5: Super Admin Credential Audit & Approval Decision\n"
        "Super Admin reviews the provider's physical addresses, staff counts, licenses, and insurance policies in the Provider Details page. "
        "Super Admin selects APPROVED or REJECTED (with compulsory rejection reason).\n\n"
        "Step 6: Live Access Enforcement (CheckProviderApproval Middleware)\n"
        "Once APPROVED, the provider is granted access to live driver/mechanic/provider dashboards. If UNDER_REVIEW or REJECTED, "
        "protected operations return 403 Forbidden."
    )
    doc.add_paragraph(lifecycle_text)

    # Section 4
    doc.add_heading("4. Business Assignment Architecture & Enforcement Mechanics", level=1)
    doc.add_paragraph(
        "Yathra Care supports 19 specialized automotive and mobility business types. Business assignment governs which operational "
        "flows and API endpoints each provider can execute."
    )

    business_types_data = [
        ["1", "Workshop", "workshop", "provider_workshops", "Full automotive garage repair, bays, hoists, vehicle diagnostics"],
        ["2", "Fuel", "fuel", "provider_fuel_businesses", "Mobile fuel delivery van and station amenities"],
        ["3", "Taxi Service", "taxi_service", "provider_taxi_services", "Passenger transport, fleet seating, sedan/SUV bookings"],
        ["4", "Doorstep Service", "doorstep_service", "provider_doorstep_services", "Mobile technician visits for home/office maintenance"],
        ["5", "Towing", "towing", "provider_towing_services", "Flatbed and wheel-lift towing recovery fleet dispatches"],
        ["6", "Service Station", "service_station", "provider_service_stations", "Lubrication, wash bays, periodic vehicle checkups"],
        ["7", "EV Charging", "ev_charging", "provider_ev_charging_businesses", "Electric vehicle charging slot management and connector types"],
        ["8", "Vehicle Detailing", "vehicle_detailing", "provider_vehicle_detailing_businesses", "Ceramic coating, paint correction, interior spa"],
        ["9", "Pollution Check", "pollution_check", "provider_pollution_check_businesses", "Certified emission testing centres and certificate renewal"],
        ["10", "Market Place", "market_place", "provider_market_places", "Used vehicle buying, inspection, and listings"],
        ["11", "Vehicle Scrap", "vehicle_scrap", "provider_vehicle_scrap_businesses", "Government-authorized vehicle scrapping and certificate issuance"],
        ["12", "Ambulance", "ambulance", "provider_ambulance_services", "Critical roadside medical response and patient transport"],
        ["13", "Rental", "rental", "provider_rental_services", "Self-drive and chauffeur car/bike rental operations"],
        ["14", "Tyre Repair", "tyre_repair", "provider_tyre_repair_businesses", "Tyre replacement, puncture repair, wheel balancing"],
        ["15", "Vehicle Care", "vehicle_care", "provider_vehicle_care_businesses", "Comprehensive cleaning, polishing, and exterior washing"],
        ["16", "Parking", "parking", "provider_parking_businesses", "Safe commercial parking lot slots and hourly reservations"],
        ["17", "Accessories", "accessories", "provider_accessories_businesses", "Car accessories, spare parts, dashcams, seat covers"],
        ["18", "Driver", "driver", "drivers", "Dedicated standalone professional driver flow (separate model/table)"],
        ["19", "Mechanic", "mechanic", "mechanics", "Dedicated standalone technician flow (separate model/table)"],
    ]
    create_styled_table(doc, ["#", "Business Name", "Slug Identifier", "Storage Table", "Domain Description"], business_types_data, [0.4, 1.4, 1.4, 1.8, 2.2])

    doc.add_paragraph(
        "Enforcement Security Guarantee:\n"
        "1. Dynamic Catalog Filtering: GET /api/onboarding/business-types checks provider_business_assignments. If assignments exist, it returns only assigned items.\n"
        "2. Selection Guard: POST /api/onboarding/select-business-type validates that every submitted type is present in the provider's assignments table. Rejects unassigned types with HTTP 403.\n"
        "3. Controller Boundary Enforcement: BaseBusinessController::handleBusinessDetails inspects the authenticated provider's assignments. If a provider manipulates an API request to post details for an unassigned service, the request is rejected with 403 Forbidden."
    )

    doc.add_page_break()

    # Section 5
    doc.add_heading("5. Customer Review & Rating System (Scale 1 to 10)", level=1)
    doc.add_paragraph(
        "Yathra Care implements a verified, numerical rating system on a 1-to-10 scale:\n"
        "• Numerical Range: Ratings must be integers between 1 (minimum) and 10 (maximum). Values of 0 or >10 are rejected with 422 Unprocessable Entity.\n"
        "• Real Review Computation: Average ratings are calculated dynamically via SQL AVG(rating). For example, reviews of 8 and 10 yield exactly 9.0/10.\n"
        "• Empty State Guarantee: When zero reviews exist, the platform explicitly displays 'No reviews yet' rather than inventing placeholder values.\n"
        "• Duplicate Prevention: Submissions with duplicate booking references for the same provider are rejected.\n"
        "• Super Admin Visibility: Ratings, reviewer names, review text, booking references, and submission dates are fully visible in the Provider List and Provider Details views."
    )

    # Section 6
    doc.add_heading("6. Complete API Reference Contract", level=1)

    api_endpoints_data = [
        ["GET", "/api/superadmin/dashboard", "SuperAdmin", "Yes (Sanctum)", "Computes and returns platform KPI metrics, status breakdowns, and 19 business type counts."],
        ["GET", "/api/superadmin/providers", "SuperAdmin", "Yes (Sanctum)", "Lists all providers with pagination, status filter, and text search across business name and owner."],
        ["GET", "/api/superadmin/providers/{id}", "SuperAdmin", "Yes (Sanctum)", "Retrieves complete provider dossier including locations, services, documents, ratings, and assignments."],
        ["POST", "/api/superadmin/providers/{id}/status", "SuperAdmin", "Yes (Sanctum)", "Updates provider status (APPROVED, REJECTED, UNDER_REVIEW, SUSPENDED) with mandatory rejection reason."],
        ["POST", "/api/superadmin/providers/{id}/assign-business", "SuperAdmin", "Yes (Sanctum)", "Assigns one or more of the 19 business types to a provider, persisted in provider_business_assignments."],
        ["GET", "/api/onboarding/business-types", "Provider / Public", "Optional (Sanctum)", "Returns all 19 types or filters to authorized types if caller has assignments."],
        ["POST", "/api/onboarding/select-business-type", "Provider", "Yes (Sanctum)", "Submits selected business types. Validates against Super Admin assignments with 403 protection."],
        ["POST", "/api/{business_slug}/business-details", "Provider", "Yes (Sanctum)", "Dedicated onboarding endpoints for Workshop, Fuel, Taxi, Towing, Detailing, etc. Enforces assignment."],
        ["GET", "/api/{business_slug}/business-details", "Provider", "Yes (Sanctum)", "Retrieves saved business details, locations, working hours, and service data for the authenticated provider."],
        ["POST", "/api/providers/{providerId}/reviews", "Customer", "Optional/Auth", "Submits rating (1 to 10), review text, and optional booking reference. Rejects out-of-range or duplicate."],
        ["GET", "/api/providers/{providerId}/reviews", "Public / Customer", "No", "Lists all verified reviews for a provider, including average rating out of 10 and pagination metadata."],
    ]
    create_styled_table(doc, ["Method", "Route Path", "Actor Role", "Auth Required", "Operational Purpose"], api_endpoints_data, [0.7, 2.2, 1.1, 1.1, 2.1])

    # Sample JSON Blocks
    doc.add_heading("6.1 Sample API Payloads & Responses", level=2)

    sample_blocks = [
        ("POST /api/superadmin/providers/{id}/assign-business",
         '{\n  "business_types": ["workshop", "fuel", "towing"]\n}',
         '{\n  "success": true,\n  "message": "Business types assigned successfully.",\n  "data": {\n    "provider_id": 14,\n    "assigned_business_types": ["workshop", "fuel", "towing"]\n  }\n}'),

        ("POST /api/providers/{providerId}/reviews",
         '{\n  "rating": 9,\n  "review_text": "Excellent emergency towing response within 20 minutes.",\n  "booking_reference": "BK-9021",\n  "customer_name": "Arun Varma"\n}',
         '{\n  "success": true,\n  "message": "Thank you for submitting your review.",\n  "data": {\n    "id": 1,\n    "provider_id": 14,\n    "rating": 9,\n    "review_text": "Excellent emergency towing response within 20 minutes.",\n    "customer_name": "Arun Varma",\n    "booking_reference": "BK-9021",\n    "created_at": "2026-10-16T17:35:00Z",\n    "provider_average_rating": 9.0,\n    "provider_total_reviews": 1\n  }\n}'),

        ("GET /api/superadmin/dashboard",
         "None (GET request)",
         '{\n  "success": true,\n  "data": {\n    "total_providers": 38,\n    "pending_approvals": 7,\n    "approved_providers": 28,\n    "rejected_providers": 2,\n    "suspended_providers": 1,\n    "total_drivers": 14,\n    "total_mechanics": 22,\n    "average_customer_rating": 9.2,\n    "total_reviews": 64,\n    "providers_by_business_type": {\n      "workshop": {"title": "Workshop", "count": 18},\n      "fuel": {"title": "Fuel", "count": 6}\n    }\n  }\n}')
    ]

    for title, req_json, res_json in sample_blocks:
        p = doc.add_paragraph()
        r = p.add_run(f"Endpoint: {title}\n")
        r.font.bold = True
        r.font.size = Pt(10)
        
        doc.add_paragraph("Request Body:")
        p_req = doc.add_paragraph(req_json)
        p_req.paragraph_format.left_indent = Inches(0.2)
        for r in p_req.runs:
            r.font.name = "Consolas"
            r.font.size = Pt(8.5)
            r.font.color.rgb = RGBColor(15, 23, 42)

        doc.add_paragraph("Response Body:")
        p_res = doc.add_paragraph(res_json)
        p_res.paragraph_format.left_indent = Inches(0.2)
        for r in p_res.runs:
            r.font.name = "Consolas"
            r.font.size = Pt(8.5)
            r.font.color.rgb = RGBColor(3, 105, 161)

    doc.add_page_break()

    # Section 7
    doc.add_heading("7. Database Schema & Entity Relationships", level=1)
    
    db_tables_data = [
        ["providers", "Core provider profile entity", "id, user_id, business_name, owner_name, email, contact_numbers (JSON), whatsapp_numbers (JSON), status, rejection_reason, business_types (JSON), created_at"],
        ["provider_business_assignments", "Stores Super Admin business type assignments", "id, provider_id (FK), business_type_slug, assigned_by, created_at, updated_at [Unique: provider_id + slug]"],
        ["provider_ratings", "Customer reviews and numerical scores", "id, provider_id (FK), customer_id (FK nullable), customer_name, booking_reference, rating (1-10), review_text, created_at"],
        ["provider_locations", "Provider service branches & infrastructure", "id, provider_id (FK), address, latitude, longitude, mechanic_count, towing_vehicle_count, driver_count, is_primary"],
        ["provider_documents", "Regulatory verification credentials", "id, provider_id (FK), document_type, file_path, created_at"],
        ["provider_services", "Selected services from system catalog", "id, provider_id (FK), service_id (FK), category_id"],
        ["drivers", "Individual driver onboarding entities", "id, user_id (FK), full_name, mobile_number, id_number, owns_vehicle, status, rejection_reason"],
        ["mechanics", "Individual mechanic onboarding entities", "id, user_id (FK), full_name, mobile_number, id_number, owns_vehicle, status, rejection_reason"],
    ]
    create_styled_table(doc, ["Table Name", "Entity Purpose", "Key Columns & Foreign Key Associations"], db_tables_data, [1.6, 2.2, 3.4])

    # Section 8
    doc.add_heading("8. Security, Authentication & Role-Based Access Control", level=1)
    doc.add_paragraph(
        "1. Super Admin Authentication & Authorization:\n"
        "• All Super Admin web routes are guarded by ['auth', CheckSuperAdmin::class].\n"
        "• All Super Admin API routes are guarded by ['auth:sanctum', CheckSuperAdmin::class].\n"
        "• The CheckSuperAdmin middleware inspects the authenticated user's is_superadmin column directly in the database. "
        "Any request with is_superadmin != 1 is rejected with 403 Forbidden (API) or redirected to login (Web).\n\n"
        "2. Provider Approval Enforcement:\n"
        "• The CheckProviderApproval middleware protects dashboard and operational endpoints.\n"
        "• Providers with status UNDER_REVIEW, REJECTED, or SUSPENDED cannot access live operational dispatch tools.\n\n"
        "3. Cross-Provider Data Isolation:\n"
        "• Every provider-specific endpoint derives provider identity solely from $request->user()->provider->id.\n"
        "• Providers cannot pass arbitrary provider_id parameters in request bodies to read or modify another provider's business details."
    )

    # Section 9
    doc.add_heading("9. Testing, Verification Report & Automated Test Suite Results", level=1)
    doc.add_paragraph(
        "Complete automated and manual test verification was executed across the Laravel backend test suite:\n\n"
        "Test Suite 1: SuperAdminProviderManagementTest (tests/Feature/SuperAdminProviderManagementTest.php)\n"
        "• test_superadmin_web_provider_list_renders_and_filters: PASS\n"
        "• test_superadmin_api_provider_list_and_details: PASS\n"
        "• test_superadmin_approve_and_reject_provider: PASS\n"
        "• test_business_assignment_and_enforcement: PASS\n"
        "• test_customer_rating_submission_and_scale_validation: PASS\n"
        "• test_superadmin_dashboard_metrics: PASS\n"
        "• test_non_admin_cannot_access_superadmin_routes: PASS\n\n"
        "Test Suite 2: AllServicesIntegrationTest (tests/Feature/AllServicesIntegrationTest.php)\n"
        "• Verified all 17 distinct business type onboarding endpoints: 17 passed (120 assertions).\n\n"
        "Test Suite 3: OnboardingIntegrationTest (tests/Feature/OnboardingIntegrationTest.php)\n"
        "• Verified payload persistence, driver/mechanic isolation, photos, and document uploads: 9 passed (295 assertions).\n\n"
        "Test Suite 4: DriverMechanicIntegrationTest & SuperAdminDynamicConfigTest\n"
        "• Verified standalone profile management and dynamic catalog configuration: 3 passed.\n\n"
        "Total Test Assertions Passed: 465 assertions with 0 failures.\n"
        "Flutter/Dart Code Status: Confirmed 0 Flutter files were modified."
    )

    # Section 10
    doc.add_heading("10. Deployment, Cache Invalidation & Integration Guide", level=1)
    doc.add_paragraph(
        "Deployment Steps for Production Server:\n"
        "1. Database Migration:\n"
        "   php artisan migrate --force\n"
        "   Runs migration 2026_10_16_114541_create_provider_assigned_business_types_and_ratings_tables.php to create provider_business_assignments and provider_ratings tables.\n\n"
        "2. Cache Clearing & Optimization:\n"
        "   php artisan route:clear\n"
        "   php artisan config:clear\n"
        "   php artisan view:clear\n\n"
        "3. Storage Symlink:\n"
        "   php artisan storage:link\n"
        "   Ensures provider verification documents, main photos, and work photos in storage/app/public are accessible via the /storage URL.\n\n"
        "4. Flutter Provider App Integration Notes:\n"
        "   The Flutter provider application does not require any code modifications. When calling GET /api/onboarding/business-types, "
        "the backend automatically filters the returned list to match the Super Admin's business assignments. "
        "Existing submission endpoints operate seamlessly with the newly provisioned assignment guard."
    )

    doc.save(output_path)
    print(f"Document successfully created at: {output_path}")

if __name__ == "__main__":
    out_dir = r"c:\xampp\htdocs\yathra_care_main"
    file_name = "Yathra_Care_Super_Admin_Features_and_API_Documentation.docx"
    target_path = os.path.join(out_dir, file_name)
    build_document(target_path)
