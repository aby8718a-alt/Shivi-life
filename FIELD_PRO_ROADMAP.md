# SHIVI FIELD PRO — Implementation Roadmap

## Product direction
A mobile-first field-work platform with three modes:
- Collection Agent
- Sales Agent
- General Field Executive

## Approved modules
1. Work-mode selection
2. Excel customer import and column mapping
3. Address validation and geocoding
4. Area/cluster planning and multi-stop road route optimization
5. Numbered customer pins and visit status
6. Petrol estimate immediately after route generation (planned KM / bike KM-per-litre × petrol price)
7. Separate configurable daily budget and actual expense tracking
8. Customer profiles, balances, history and custom fields
9. GPS-stamped visit photos with coordinates, date and time
10. Visit feedback, remarks and configurable outcomes
11. Promise-to-pay reminders and next-day follow-up queue
12. Payment entries, receipts and collection reconciliation
13. Attendance and work-hour records
14. TL/manager dashboard and team performance
15. Daily task list and day-closing summary
16. Complaint/issue tracking
17. Notes, reminders and calculator
18. Hindi/English and extensible language support
19. Excel/PDF/Word daily report exports
20. Offline capture and later sync
21. Emergency SOS/contact workflow
22. Authentication, profile, privacy, export and account deletion controls

## Current implementation baseline
- Existing Expo SDK 54 / React Native 0.81 app with Supabase email/password auth.
- Existing owner-scoped RLS tables: profiles, expenses, reminders and notes.
- Existing Hindi-first multilingual UI, theme switch, expense entry, reminders, notes and calculator.
- Initial Field Pro screen now provides three work-mode choices, manual planned-KM input, bike mileage, petrol price, immediate fuel/cost calculation, and separate daily budget input.

## Important formula
- Estimated litres = planned route kilometres ÷ bike mileage (KM/L).
- Estimated fuel cost = estimated litres × petrol price per litre.
- Display the estimate as approximate and recalculate when route, mileage or fuel price changes.

## Staged implementation
### Stage 1 — Core field workflow
- Role/work-mode profiles, customer import, customer records, visit outcomes, feedback, promise-to-pay follow-ups, daily tasks and budget/expense ledger.
### Stage 2 — Route and proof
- Address geocoding, area clustering, road-network multi-stop optimization, map pins, navigation handoff, GPS visit proof and actual-vs-planned distance.
### Stage 3 — Operations and reports
- Payment receipts/reconciliation, attendance, day closing, Excel/PDF/Word export, TL dashboard and complaints.
### Stage 4 — Reliability and launch hardening
- Offline queue/sync, push/local notifications, SOS workflow, privacy/data export/account deletion, accessibility, device tests and security review.

## Release gates / dependencies
- XLSX parsing requires a compatible pinned dependency and lockfile update.
- Geocoding, map tiles and road routing require a selected provider and quota/cost review; no unlimited free routing is assumed.
- GPS capture requires runtime permissions and real-device testing.
- Reliable scheduled notifications and background tracking require platform-specific implementation and permission handling.
- Never collect continuous location in the background without clear user consent and visible controls.
- Do not store payment card credentials. Payment receipts are records only unless a compliant payment gateway is separately integrated.
- Apply database migrations only after reviewing current schema and RLS policies. Every user-owned table must have ownership-scoped RLS.
- Public launch is blocked until privacy policy, terms, support/grievance contact, data export/deletion, store compliance and end-to-end Android testing are complete.

## Acceptance criteria for the first field beta
- Agent can select a work mode.
- Agent can enter a planned route distance, bike mileage and fuel price and immediately see approximate litres and cost.
- Daily budget is separate from fuel estimate.
- Invalid/zero mileage never causes division-by-zero or a misleading estimate.
