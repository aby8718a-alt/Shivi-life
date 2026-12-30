# SHIVI LIFE — Product Blueprint v1.0

## Vision
A multilingual, trustworthy daily-life companion that helps people complete common tasks in one simple place. Parent brand: Shivi AI Ventures.

## Product principles
- Useful daily, not a cluttered super-app.
- Hindi-first onboarding with English and other Indian languages.
- Accessible for low digital-literacy users: clear labels, large touch targets, voice-friendly flows.
- Privacy-first: collect the minimum data, explain why it is needed, let users export/delete their data.
- Free core utility; paid features only where there is real ongoing value.

## Target users
1. Adults managing household tasks and expenses.
2. Students and early-career users needing writing, calculations and document help.
3. Small-business owners needing lightweight records.
4. Older adults needing reminders and simple guidance.
5. Children only through a parent/guardian-managed experience in a later, compliance-reviewed release. No child-directed AI chat or open community in MVP.

## MVP (first public test)
1. Home dashboard and multilingual language preference.
2. Smart tools: calculator, percentage, unit conversion (offline-capable).
3. Expense manager: add/list expenses, categories and monthly totals.
4. Daily planner: reminders and completed/pending status.
5. Notes and document-helper entry point (PDF features added after device permission and privacy review).
6. Account/profile and data export/delete pathway.

## Later releases
- AI assistant with safety filters, rate limits and clear AI disclosure.
- Voice input/output and additional Indian languages.
- PDF scan/OCR and document generation.
- Nearby services directory with verified providers and transparent listings.
- Weather/traffic/local information via reliable providers.
- Family sharing with explicit invitations and role-based access.
- Premium plans, billing, restore purchases and entitlement checks.

## Navigation
Home | Tools | Money | Plan | Profile

## Monetization
- Free: basic tools, personal notes, basic reminders and expense tracking.
- Premium: higher AI usage, advanced reports, cloud sync/family sharing and advanced document workflows.
- Do not charge for emergency information or essential safety guidance.
- Pricing to be validated with interviews and willingness-to-pay tests before launch.

## Architecture proposal
- Mobile: Expo + React Native + TypeScript (Android and iOS from one codebase).
- Backend: existing Shivi AI Ventures Supabase project, region ap-south-1.
- Auth: Supabase Auth; user-owned data protected by Postgres RLS.
- Database: shivi_profiles, shivi_expenses, shivi_reminders, shivi_notes.
- Files: private Storage buckets with per-user policies when document upload is implemented.
- AI: server-side Edge Function proxy; never put provider secrets in the mobile app.
- Analytics: privacy-conscious event counts; no sensitive content in analytics.

## Data model created
- shivi_profiles(user_id, display_name, preferred_language, timestamps)
- shivi_expenses(id, user_id, amount, currency, category, note, spent_on, created_at)
- shivi_reminders(id, user_id, title, details, due_at, is_completed, timestamps)
- shivi_notes(id, user_id, title, body, timestamps)

All four tables have Row Level Security enabled and owner-scoped authenticated policies.

## Safety, privacy and compliance gates
- Publish privacy policy, terms, grievance/contact details and data deletion process before public launch.
- Review India DPDP Act/rules and applicable child-consent requirements before allowing child accounts; parent-managed profiles are the safer MVP direction.
- Do not provide medical, legal or financial decisions as authoritative advice. Present general information and escalation to qualified professionals where needed.
- Protect secrets server-side, enable leaked-password protection, audit RLS, rate-limit AI and file uploads.
- App-store age rating and data safety declarations must match actual behavior.

## Success metrics for pilot
- 100 invited testers; at least 40 weekly active users by week 4.
- 3+ meaningful sessions per active user per week.
- Track activation: first expense, reminder or tool use.
- Measure 7-day and 30-day retention, crash-free sessions and task completion.
- Interview 15 users before expanding modules.

## Delivery stages
1. Foundation: navigation, visual system, language selection, auth and profile.
2. Core utilities: calculator, expense tracking and reminders.
3. Private beta: 20–100 users, usability and retention feedback.
4. AI and documents: add only after cost, privacy and safety validation.
5. Public release: store listings, support and operational monitoring.
