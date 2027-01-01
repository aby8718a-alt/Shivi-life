# SHIVI FIELD PRO — Role-Based Product Implementation

## Product rule
After authentication, users see a role workspace. A user may select only roles granted to their account. Manager and Team Leader access must be granted by an authorized administrator; never trust a client-side role selector for data access.

## Roles and tool visibility

### Sales Agent
- Lead register and lead follow-up
- Customer register
- Sales/order entry and quotation drafts
- Product catalogue
- Sales targets and daily sales report

### Collection Agent
- Customer visit list and collection entry
- Payment follow-up and promise-to-pay notes
- Visit status: Pending / Visited / Not Found
- Route planner and mileage/fuel estimate
- Daily collection and target summary

### Team Leader
- Assigned team/FOS list
- Team collection and sales performance
- Target allocation and progress
- Route review and visit exceptions
- Daily team report

### Manager
- Organization-wide dashboard for authorized scope
- Team and branch performance reports
- Target and planning overview
- No approval or request queue; normal field work proceeds without approval.
- Data export and audit overview

## Shared tools
- Help centre with searchable how-to guides, FAQs and support contact
- SHIVI AI Assistant with role-aware help; clearly disclose when answers are offline/template-based
- Profile, language and appearance settings

## Visual requirements
- Use realistic, role-relevant photos for role selection and tool cards.
- Use bundled, licensed assets with local fallbacks; do not rely on remote image URLs for core UI.
- Every card has a clear title, short description, accessible touch target and loading/empty/error states.
- Search and categories filter only tools available to the signed-in role.

## Security requirements
- Store role grants in a server-controlled profile/role table.
- Enforce access with Supabase Row Level Security and server-side policies.
- Never expose team/customer/collection data solely based on a client-side role choice.
- Keep audit fields for role grants and sensitive administrative changes.
- Do not display sample/demo records as real customer data.

## Delivery and testing sequence
1. Role selection, role grant model, role-specific dashboards and shared Help/AI entry points.
2. Sales and collection workflows with validated database tables and RLS.
3. Team Leader and Manager aggregation, team-scoped reporting and secure team administration.
4. Route planning, Excel import, GPS visit status and realistic photo assets.
5. Remaining general-purpose tools, exports and integrations.
6. Run TypeScript checks, unit/integration tests, Android build and install-based acceptance tests.

## Honest feature status
A card or preview is not a working module. Mark each feature as Working, Demo, or Planned until its data flow, permissions, error handling and tests are verified. External map, geocoding, AI, payment and messaging providers may have usage limits or costs.
