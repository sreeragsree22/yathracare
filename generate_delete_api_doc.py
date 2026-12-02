# -*- coding: utf-8 -*-
"""
Generate Yathra_Care_Delete_Service_and_Branch_API_Specification.docx
Provides comprehensive API documentation for deleting services and branches by a provider.
"""

import os
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import parse_xml
from docx.oxml.ns import nsdecls

def create_document():
    doc = Document()

    for s in doc.sections:
        s.top_margin = Inches(0.8)
        s.bottom_margin = Inches(0.8)
        s.left_margin = Inches(0.8)
        s.right_margin = Inches(0.8)

    normal_style = doc.styles['Normal']
    normal_style.font.name = 'Calibri'
    normal_style.font.size = Pt(10.5)
    normal_style.font.color.rgb = RGBColor(51, 65, 85)

    def set_cell_background(cell, fill_hex):
        tcPr = cell._element.get_or_add_tcPr()
        shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
        tcPr.append(shd)

    def set_cell_margins(cell, top=100, bottom=100, left=140, right=140):
        tcPr = cell._element.get_or_add_tcPr()
        tcMar = parse_xml(f'<w:tcMar {nsdecls("w")}><w:top w:w="{top}" w:type="dxa"/><w:bottom w:w="{bottom}" w:type="dxa"/><w:left w:w="{left}" w:type="dxa"/><w:right w:w="{right}" w:type="dxa"/></w:tcMar>')
        tcPr.append(tcMar)

    def add_title(text, subtitle=None):
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.space_after = Pt(4)
        run = p.add_run(text)
        run.font.name = 'Arial'
        run.font.size = Pt(22)
        run.font.bold = True
        run.font.color.rgb = RGBColor(15, 23, 42)

        if subtitle:
            p2 = doc.add_paragraph()
            p2.alignment = WD_ALIGN_PARAGRAPH.CENTER
            p2.paragraph_format.space_before = Pt(0)
            p2.paragraph_format.space_after = Pt(18)
            run2 = p2.add_run(subtitle)
            run2.font.name = 'Calibri'
            run2.font.size = Pt(11.5)
            run2.font.color.rgb = RGBColor(100, 116, 139)

    def add_heading_1(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(14)
        p.paragraph_format.space_after = Pt(6)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.font.name = 'Arial'
        run.font.size = Pt(14)
        run.font.bold = True
        run.font.color.rgb = RGBColor(14, 116, 144)

    def add_heading_2(text):
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(10)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.keep_with_next = True
        run = p.add_run(text)
        run.font.name = 'Arial'
        run.font.size = Pt(12)
        run.font.bold = True
        run.font.color.rgb = RGBColor(30, 41, 59)

    def add_code_block(text):
        table = doc.add_table(rows=1, cols=1)
        table.alignment = WD_TABLE_ALIGNMENT.CENTER
        table.autofit = False
        cell = table.rows[0].cells[0]
        cell.width = Inches(6.9)
        set_cell_background(cell, "0F172A")
        set_cell_margins(cell, top=100, bottom=100, left=140, right=140)
        p = cell.paragraphs[0]
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(2)
        p.paragraph_format.line_spacing = 1.15
        run = p.add_run(text)
        run.font.name = "Consolas"
        run.font.size = Pt(8.5)
        run.font.color.rgb = RGBColor(241, 245, 249)
        doc.add_paragraph()

    def create_styled_table(headers, data, col_widths=None):
        table = doc.add_table(rows=len(data) + 1, cols=len(headers))
        table.alignment = WD_TABLE_ALIGNMENT.CENTER
        table.autofit = False

        hdr_cells = table.rows[0].cells
        for i, header_text in enumerate(headers):
            hdr_cells[i].text = header_text
            set_cell_background(hdr_cells[i], "1E293B")
            set_cell_margins(hdr_cells[i], top=100, bottom=100, left=120, right=120)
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
                set_cell_margins(row_cells[c_idx], top=80, bottom=80, left=120, right=120)
                p = row_cells[c_idx].paragraphs[0]
                p.alignment = WD_ALIGN_PARAGRAPH.LEFT
                for run in p.runs:
                    run.font.size = Pt(9)
                    run.font.name = "Calibri"
                    run.font.color.rgb = RGBColor(51, 65, 85)

        if col_widths:
            for row in table.rows:
                for idx, w in enumerate(col_widths):
                    row.cells[idx].width = Inches(w)

        doc.add_paragraph()

    # Document Header
    add_title("Yathra Care Provider API Specification", "Delete Service & Branch Endpoints, Request Body & Response Schemas")

    # Overview
    add_heading_1("1. Overview & Authentication")
    p = doc.add_paragraph(
        "This specification outlines the backend API contracts allowing authenticated providers to safely delete or deactivate individual services and branches. "
        "All requests require Sanctum Bearer Token authentication via the standard Authorization header."
    )
    headers_auth = ["Header", "Type", "Description", "Example"]
    data_auth = [
        ["Authorization", "String", "Provider Sanctum Bearer Token", "Bearer 12|Wy9rUuA9b228..."],
        ["Content-Type", "String", "Request format", "application/json"],
        ["Accept", "String", "Expected response format", "application/json"],
    ]
    create_styled_table(headers_auth, data_auth, [1.8, 1.2, 2.4, 1.5])

    # Section 2: Delete Branch
    add_heading_1("2. Delete Branch API")
    p = doc.add_paragraph(
        "Deletes a specific branch for the authenticated provider. "
        "To preserve operational integrity, the provider must maintain at least one branch. "
        "Attempting to delete the only remaining branch will result in an HTTP 422 error. "
        "If the deleted branch was designated as the primary branch, the system automatically promotes the next oldest branch to primary."
    )

    add_heading_2("Endpoint Details")
    headers_branch_ep = ["Method", "Endpoint Route", "Route Parameter", "Description"]
    data_branch_ep = [
        ["DELETE", "/api/provider/branches/{id}", "{id} : Branch ID or DB ID", "Permanently deletes branch record and reassigns primary flag if needed."],
    ]
    create_styled_table(headers_branch_ep, data_branch_ep, [1.0, 2.5, 1.8, 1.6])

    add_heading_2("Request Headers & Query / Body")
    p = doc.add_paragraph("No request body is required for DELETE /api/provider/branches/{id}. The branch ID is passed directly in the URL route.")

    add_heading_2("Sample Success Response (HTTP 200 OK)")
    add_code_block("""{
  "success": true,
  "message": "Branch deleted successfully",
  "data": {
    "remaining_branches": [
      {
        "id": "branch_1",
        "name": "Main Branch",
        "address": "123 MG Road, Kochi, Kerala- 682016",
        "landmark": "Near Metro Station",
        "latitude": 9.9816,
        "longitude": 76.2999,
        "contact_number": "7559811652",
        "whatsapp_number": "7559811652",
        "working_days": "Mon-Sun",
        "working_hours": "09:00 AM - 06:00 PM",
        "is_primary": true,
        "enabled_service_category_ids": ["tyre_repair", "accessories"],
        "is_document_verified": true,
        "status": "ACTIVE",
        "created_at": "2026-11-04T04:59:41.000000Z",
        "updated_at": "2026-11-06T08:12:00.000000Z"
      }
    ]
  }
}""")

    add_heading_2("Sample Error Response - Last Branch Protection (HTTP 422 Unprocessable Entity)")
    add_code_block("""{
  "success": false,
  "message": "Cannot delete the only branch. Providers must have at least one branch."
}""")

    add_heading_2("Sample Error Response - Branch Not Found (HTTP 404 Not Found)")
    add_code_block("""{
  "success": false,
  "message": "Branch not found or unauthorized"
}""")

    # Section 3: Delete Service
    add_heading_1("3. Delete Service API")
    p = doc.add_paragraph(
        "Deletes or deactivates a service belonging to the provider. "
        "Supports passing either the relational service ID (e.g. srv_1, srv_2, or numeric ID) in the URL route, "
        "and/or passing category_slug and branch_id in the request body to remove the service association from the branch."
    )

    add_heading_2("Endpoint Details")
    headers_srv_ep = ["Method", "Endpoint Route", "Route Parameter", "Description"]
    data_srv_ep = [
        ["DELETE", "/api/provider/dashboard/services/{id}", "{id} : Service identifier", "Primary endpoint for deleting provider service."],
        ["DELETE", "/api/provider/services/{id}", "{id} : Service identifier", "Alias endpoint matching standard REST convention."],
    ]
    create_styled_table(headers_srv_ep, data_srv_ep, [1.0, 2.7, 1.6, 1.6])

    add_heading_2("Request Body Schema (Optional JSON Body)")
    headers_req_body = ["Field Name", "Type", "Required", "Description", "Example"]
    data_req_body = [
        ["category_slug", "String", "Optional", "Slug of the service category to remove (e.g., tyre_repair, workshop, accessories, parking)", "\"tyre_repair\""],
        ["branch_id", "String", "Optional", "Specific branch ID to remove the service from. If omitted, applies across the provider account.", "\"branch_1\""],
    ]
    create_styled_table(headers_req_body, data_req_body, [1.5, 0.9, 0.9, 2.6, 1.0])

    add_heading_2("Sample Request Body (JSON)")
    add_code_block("""{
  "category_slug": "tyre_repair",
  "branch_id": "branch_1"
}""")

    add_heading_2("Sample Success Response (HTTP 200 OK)")
    add_code_block("""{
  "success": true,
  "message": "Service removed successfully",
  "data": {
    "deleted_service_id": "srv_1",
    "category_slug": "tyre_repair",
    "remaining_services_count": 4
  }
}""")

    add_heading_2("Sample Error Response - Provider Not Found (HTTP 404 Not Found)")
    add_code_block("""{
  "success": false,
  "message": "Provider not found"
}""")

    # Section 4: Flutter Mobile App Integration Example
    add_heading_1("4. Flutter Integration Code Example")
    p = doc.add_paragraph("Dart Dio implementation for repository and provider layers:")
    add_code_block("""// In lib/features/dashboard/data/dashboard_repository.dart

@override
Future<bool> deleteService(String serviceId, {String? categorySlug, String? branchId}) async {
  try {
    final response = await _dio.delete(
      '/provider/dashboard/services/$serviceId',
      data: {
        if (categorySlug != null) 'category_slug': categorySlug,
        if (branchId != null) 'branch_id': branchId,
      },
    );
    return response.statusCode == 200 && (response.data['success'] == true);
  } catch (e) {
    debugPrint('Error deleting service: $e');
    return false;
  }
}

Future<bool> deleteBranch(String branchId) async {
  try {
    final response = await _dio.delete('/provider/branches/$branchId');
    return response.statusCode == 200 && (response.data['success'] == true);
  } catch (e) {
    debugPrint('Error deleting branch: $e');
    return false;
  }
}""")

    # Output file
    output_filename = "Yathra_Care_Delete_Service_and_Branch_API_Specification.docx"
    doc.save(output_filename)
    print(f"Document successfully saved to {output_filename}")

if __name__ == "__main__":
    create_document()

