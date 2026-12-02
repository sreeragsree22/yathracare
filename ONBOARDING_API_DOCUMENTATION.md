# Yathra Care - Provider Onboarding API Documentation

This document details all **Provider Onboarding** endpoints (Steps 1 to 5 + Final Review & Completion), including **GET**, **POST**, and **EDIT (PUT/PATCH)** methods, complete request bodies, query parameters, and expected response payloads.

---

## Base Configuration

- **Base URL:** `http://<your-domain-or-ip>/api`
- **Default Headers:**
  ```http
  Authorization: Bearer <provider_sanctum_token>
  Accept: application/json
  Content-Type: application/json
  ```

---

## 1. Business Types Selection (Step 1)

### 1.1 GET All Business Types
Returns the full catalog of business types available for onboarding (filtered by super admin assignments if applicable).

- **Method:** `GET`
- **Endpoint:** `/onboarding/business-types`
- **Request Body:** None
- **Response `200 OK`:**
  ```json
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
        "id": "fuel",
        "title": "Fuel Delivery",
        "description": "On-demand Fuel Supply",
        "image_path": "assets/images/fuel.png"
      },
      {
        "id": "towing",
        "title": "Towing Service",
        "description": "Emergency Towing & Recovery",
        "image_path": "assets/images/towing.png"
      }
    ]
  }
  ```

---

### 1.2 POST / EDIT Select Business Types
Saves or updates the selected business types for the authenticated provider.

- **Method:** `POST`
- **Endpoint:** `/onboarding/select-business-type`
- **Request Body:**
  ```json
  {
    "business_types": [
      "workshop",
      "towing"
    ]
  }
  ```
- **Response `200 OK`:**
  ```json
  {
    "success": true,
    "message": "Business type selection updated successfully",
    "data": {
      "id": 30,
      "user_id": 30,
      "business_types": [
        "workshop",
        "towing"
      ],
      "status": "DRAFT"
    }
  }
  ```

---

## 2. Business Details & Locations (Step 2)

### 2.1 POST / EDIT Submit Business Details
Submits or updates business contact details, operational timings, and branch locations. Supports per-category keyed dictionaries or branch-composite keys.

- **Method:** `POST`
- **Endpoint:** `/onboarding/business-details`
- **Request Body:**
  ```json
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
  ```
- **Response `200 OK`:**
  ```json
  {
    "success": true,
    "message": "Business details saved successfully",
    "data": {
      "provider": {
        "id": 30,
        "business_name": "Speedy Motors Kochi",
        "owner_name": "John Doe",
        "email": "contact@speedymotors.com",
        "service_area": "Ernakulam District",
        "working_days": "Mon - Sat",
        "working_hours": "09:00 AM - 08:00 PM"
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
  }
  ```

---

## 3. Services Catalog & Photos (Step 3)

### 3.1 GET Service Catalog
Retrieves active services grouped by business category.

- **Method:** `GET`
- **Endpoint:** `/onboarding/service-catalog`
- **Request Body:** None
- **Response `200 OK`:**
  ```json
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
          },
          {
            "id": "2",
            "title": "Engine Repair",
            "description": "Full engine diagnostic and repair",
            "icon_svg_path": "assets/icons/engine.svg",
            "category_id": "workshop"
          }
        ]
      }
    ]
  }
  ```

---

### 3.2 POST / EDIT Submit Services & Photos
Associates services with the provider account and uploads main/work photos. Supports numeric service IDs or frontend slug identifiers (which auto-resolve or create matching services).

- **Method:** `POST`
- **Endpoint:** `/onboarding/services-photos`
- **Headers:** `Content-Type: multipart/form-data` or `application/json`
- **Request Body (JSON format):**
  ```json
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
      "branch_1792757021_504:workshop": "provider_photos/main/sample_main.jpg"
    },
    "work_photos": {
      "branch_1792757021_504:workshop": [
        "provider_photos/work/sample_work1.jpg",
        "provider_photos/work/sample_work2.jpg"
      ]
    }
  }
  ```
- **Multipart Form-Data Format (for actual image file uploads):**
  ```http
  branch_id: branch_1792757021_504
  category_id: workshop
  selected_services[0][id]: 1
  selected_services[0][category_id]: workshop
  selected_services[1][id]: w_engine
  selected_services[1][title]: Engine Repair
  selected_services[1][category_id]: workshop
  main_photos[branch_1792757021_504:workshop]: <Binary File>
  work_photos[branch_1792757021_504:workshop][0]: <Binary File>
  work_photos[branch_1792757021_504:workshop][1]: <Binary File>
  ```
- **Response `200 OK`:**
  ```json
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
  }
  ```

---

### 3.3 GET Stored Services & Photos
- **Method:** `GET`
- **Endpoint:** `/onboarding/services-photos?branch_id=branch_1792757021_504`
- **Request Body:** None
- **Response `200 OK`:** Same structure as `data` in section 3.2.

---

## 4. Staff Availability (Step 4)

### 4.1 GET Staff Availability
- **Method:** `GET`
- **Endpoint:** `/onboarding/staff-availability`
- **Request Body:** None
- **Response `200 OK`:**
  ```json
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
          "is_24x7_available": true,
          "assigned_staff": [
            {
              "id": "st_1",
              "name": "Alex",
              "role": "Master Mechanic",
              "contact": "9876543210"
            }
          ],
          "branch_staff_allocation": {
            "branch_1792757021_504": 6
          }
        }
      }
    }
  }
  ```

---

### 4.2 POST / EDIT Submit Staff Availability
- **Method:** `POST`
- **Endpoint:** `/onboarding/staff-availability`
- **Request Body:**
  ```json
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
            "name": "Alex",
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
  ```
- **Response `200 OK`:**
  ```json
  {
    "success": true,
    "message": "Staff and availability submitted successfully",
    "data": {
      "staff_availability": { ... }
    }
  }
  ```

---

## 5. Documents Verification (Step 5)

### 5.1 POST Upload Verification Documents
Uploads legal or business verification documents (trade license, ID cards, ownership proofs) via multipart files or structured documents map.

- **Method:** `POST`
- **Endpoint:** `/onboarding/documents`
- **Headers:** `Content-Type: multipart/form-data`
- **Request Body (Multipart File Upload):**
  ```http
  branch_id: branch_1792757021_504
  documents[trade_license]: <Binary File (PDF/PNG/JPG)>
  documents[workshop_proof]: <Binary File (PDF/PNG/JPG)>
  ```
- **Request Body (JSON Document Map alternative):**
  ```json
  {
    "documents_map": {
      "workshop": [
        {
          "id": "trade_license",
          "title": "Trade License",
          "fileName": "license_2026.pdf",
          "locationId": "branch_1792757021_504"
        }
      ]
    }
  }
  ```
- **Response `200 OK`:**
  ```json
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
  }
  ```

---

## 6. Complete Onboarding Overview (Review & Finalization)

### 6.1 GET Onboarding Complete Details
Fetches the entire combined onboarding profile for final verification or preview before / after submission.

- **Method:** `GET`
- **Endpoint:** `/onboarding/complete`
- **Request Body:** None
- **Response `200 OK`:**
  ```json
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
  }
  ```

---

### 6.2 POST Finalize Onboarding Submission
Submits and locks the onboarding application, marks provider status as `UNDER_REVIEW`, and sets primary branch.

- **Method:** `POST`
- **Endpoint:** `/onboarding/complete`
- **Request Body:** `{}` (Empty JSON object or no body)
- **Response `200 OK`:**
  ```json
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
  }
  ```

---

### 6.3 PUT / PATCH Edit Complete Onboarding Data
Allows partial or full batch editing of any onboarding step in one single endpoint call.

- **Method:** `PUT` or `PATCH`
- **Endpoint:** `/onboarding/complete`
- **Request Body (All fields optional; pass only what needs updating):**
  ```json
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
  ```
- **Response `200 OK`:**
  ```json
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
  }
  ```
