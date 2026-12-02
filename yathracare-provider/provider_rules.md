# Service Provider App Rules

## 1. App Purpose

This application is exclusively for service providers.

It is a separate Flutter application from the User application.

The Service Provider app must contain only functionality required by
service providers to manage their services, profile, availability,
requests, and other provider-side operations defined by the Figma and
backend APIs.

Do not implement User-app functionality unless explicitly requested.

---

## 2. Relationship With User App

The User app is already implemented separately.

The Service Provider app must NOT duplicate the User app's UI or
user-facing workflows.

Both applications may communicate with the same backend system where
applicable.

The backend is the source of truth for shared data between the two apps.

Services created or managed by service providers must be represented
through API models and backend data so that the corresponding services
can be consumed by the User app.

Do not maintain separate hardcoded service definitions in either app.

---

## 3. API-Ready From Day One

The application must be structured for API integration from the beginning.

Never hardcode provider, service, booking/request, availability, or other
dynamic business data directly inside widgets.

Use the following flow:

UI
→ Riverpod Provider
→ Repository
→ Remote Data Source
→ API Service / Dio
→ Model

The UI must never make direct Dio/API calls.

All API-dependent functionality must be implemented through the appropriate
data and repository layers.

Even when an API endpoint is not yet available, the architecture must
allow the endpoint to be connected later without restructuring the UI.

---

## 4. Service Management

The provider application must contain a dedicated Service section.

Depending on the Figma and available backend functionality, providers may
be able to:

- View their services
- Add services
- Edit services
- Enable/disable services
- Manage service-related information
- Manage service pricing where supported
- Manage service availability where supported
- View the current state of each service

Do not invent provider operations that are not present in the Figma or
specified by the backend/API requirements.

The exact operations must follow the available backend APIs.

---

## 5. Shared Service Data

Services created or managed by the provider must be represented using
proper API models.

The provider app must not create a separate hardcoded service catalogue.

Service information that needs to appear in the User app should originate
from the backend.

The User app and Service Provider app may have different presentation
models/UI, but shared business data must remain backend-driven.

---

## 6. Figma Is the UI Source of Truth

The provided Service Provider Figma design is the source of truth for
the UI.

Implement the Figma design accurately.

Do not redesign, simplify, rearrange, or introduce alternative UI patterns
unless explicitly instructed.

Before implementing a screen:

1. Analyze the Figma design.
2. Identify all required UI elements and interactions.
3. Check the existing project for reusable components.
4. Implement the screen according to the existing architecture.
5. Preserve responsive behavior.
6. Verify the implementation against Figma.

---

## 7. State Management

Use Riverpod for application state management.

Do not use `setState` for application-level state.

UI-only temporary state may follow the existing architecture rules, but
business state, API state, filters, provider data, service data, loading
states, and other persistent screen state must be handled through the
appropriate Riverpod providers.

---

## 8. API Integration Architecture

When implementing an API-driven feature, follow this sequence:

1. Define or update the API model.
2. Add/update the API endpoint.
3. Implement the Remote Data Source method.
4. Add/update the Repository contract.
5. Implement the Repository method.
6. Add/update the Riverpod Provider.
7. Connect the Provider to the UI.
8. Handle loading, success, empty, and error states.
9. Verify the API response mapping.

Never bypass the repository/data-source layer.

Do not place API response parsing inside widgets.

Do not place business logic inside widgets.

---

## 9. Loading, Success, Empty, and Error States

Every API-driven screen must properly handle:

- Loading
- Success
- Empty
- Error

The UI must not assume that API data will always be available.

Handle:

- Empty service lists
- Missing optional fields
- Null API values
- API failures
- Network failures
- Invalid or unexpected responses

Use the existing project's standard error-handling and loading patterns.

---

## 10. Null Safety and API Response Handling

Backend responses must be treated as potentially incomplete.

Do not assume that optional API fields will always contain values.

Models must safely handle nullable fields.

For example:

- Service image may be null.
- Service description may be null.
- Optional pricing information may be null.
- Optional provider information may be null.

The UI must display an appropriate fallback when required by the design.

Do not crash because an optional API field is missing.

---

## 11. Pagination

Where an API provides paginated data, use page-based pagination.

Use the project's existing pagination components and patterns.

Do NOT implement infinite scrolling unless explicitly required by the
Figma or backend specification.

Pagination must use the API's pagination metadata such as:

- current_page
- last_page
- per_page
- total
- from
- to

When changing filters or search values, reset pagination according to
the existing project pattern.

---

## 12. Search and Filters

Search and filtering must be API-ready.

Do not filter large API datasets only inside the UI when the backend
provides corresponding query parameters.

Search/filter state should be managed through the appropriate provider
and repository/data-source methods.

When the backend supports a filter, pass it as an API parameter.

---

## 13. Reusable Components

Before creating a new widget:

1. Search the project for an existing reusable widget.
2. Reuse it if suitable.
3. Extend it if necessary.
4. Only create a new widget when no suitable component exists.

Do not create duplicate implementations of existing components.

Follow the shared design system defined by `architecture.md`.

---

## 14. No Unrelated Changes

When implementing a feature:

- Modify only the files required for that feature.
- Do not change unrelated screens.
- Do not replace existing architecture.
- Do not introduce unnecessary dependencies.
- Do not rename existing project structures without a clear reason.
- Preserve existing functionality.

---

## 15. Authentication and Provider Identity

Provider-specific data must be associated with the authenticated provider.

Do not hardcode provider IDs, provider names, shop IDs, service IDs, or
other identity-related values.

Authentication/session information must be obtained through the existing
authentication architecture and passed to APIs through the appropriate
data layer.

---

## 16. API Availability

Backend APIs may be provided incrementally.

If an endpoint is not yet available:

- Do not invent the API response structure.
- Do not invent endpoint URLs.
- Do not guess request parameters.
- Keep the feature API-ready.
- Use properly structured models/repositories/providers where appropriate.
- Connect the real API when its specification becomes available.

Any temporary mock implementation must remain behind the repository/data
layer and must not leak into the UI.

---

## 17. Existing Architecture

`architecture.md` is the primary technical architecture rule.

This file contains Service Provider-specific requirements.

If there is a conflict:

- `architecture.md` controls the overall technical architecture.
- `service_provider_rules.md` controls Service Provider-specific behavior.
- The Figma controls the intended visual design.
- Backend/API specifications control actual API behavior.

Do not override an API specification based on assumptions.

---

## 18. Development Principle

Build the Service Provider app as a production-ready application from
the beginning.

Do not treat the current UI implementation as throwaway work.

The presentation layer, state management, models, repositories, and
data sources must be structured so that future backend integration can
be performed without rewriting completed screens.

User App Isolation

The Service Provider application must not modify files, UI, business logic, state management, routing, models, or features inside the User application.

The User application should be treated as read-only while developing the Service Provider application.

Any interaction between the two applications must happen through the shared backend/API, not through direct code dependencies between the applications.