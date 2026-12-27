# DevOnDeck Web / Flutter Mobile Parity Audit

## Scope and method

Compared the React route inventory, role navigation, shared UI tokens/components, feature pages, and API services with the Flutter screens, navigation shells, services, validators, and widget tests. React is treated as the behavior/design reference. No backend changes are proposed.

## Screen and feature comparison

| Area | React Web reference | Flutter Mobile baseline | Audit finding |
|---|---|---|---|
| Login / registration | Separate Developer and Organization flows; field validation, password strength/confirmation, terms checkbox, optional “remember me”; signup logs in and prepares a Developer profile. | Same roles, fields, validators, strength feedback, terms and JWT flow; session preference is supported. | Core behavior and API calls align. The baseline “remember me” default is now aligned with Web (off). Web displays a nonfunctional `#` password-recovery placeholder; Mobile omits it because no recovery flow exists. |
| Developer profile | Account/profile details, languages, skills, bio, career data, GitHub/LinkedIn, experience and PDF CV. | Corresponding profile, personal-info, career/CV, skills, languages and bio screens. | Feature coverage and profile endpoints align; Mobile uses a stack/sections suited to phone screens. |
| Organization profile | Organization details are edited in the profile card embedded in the Organization offers page. | Equivalent fields and update API in a separate profile screen accessible from organization tools. | Data/functionality align; location in the navigation differs, and Mobile retains a dedicated screen. |
| Offers | Organizations create/edit/delete/publish offers; Developers browse and apply; duplicate applications are surfaced. | Matching offer-management, developer-browse and apply flows using the same API. | Core business behavior aligns. Mobile reveals the create/edit form on demand, which is an appropriate phone adaptation. |
| Applications | Developers track status; Organizations review applicants and accept/reject pending applications. Header displays a pending-application count for Organizations. | Both application screens and status updates are present. | Baseline lacked the Organization count; Mobile now displays and refreshes the pending count through the existing API. |
| Messages / notifications | Developer message and notification inbox; notifications can be marked read. Web navigation shows unread-notification count. | Same inbox and read action; Firebase push support is Mobile-specific. | Baseline lacked the unread count; Mobile now displays it and refreshes it when notifications load or are marked read. |
| Organization search | Debounced query, language/framework filters, offer comparison, selectable match/default sort, URL-synced filters and numbered pagination. | Debounced query, language/framework filters, offer comparison and incremental scrolling. | Mobile now offers Web’s “Meilleure correspondance” / “Pertinence” sort choices and sends the selected sort to the existing API. URL state and numbered pagination remain replaced by native state/infinite scrolling. |
| Dashboards | Role-specific statistics and links to the corresponding features. | Same statistics and feature destinations, presented as a vertical phone layout. | Feature coverage aligns; card arrangement is intentionally responsive. |
| Dates | French locale medium date and short time formatting. | Several screens formatted dates as numeric `dd/MM/yyyy`. | Mobile now uses Web-equivalent French medium date and short time formats, localized to the device timezone. |

## Design comparison

- Shared brand palette matches: blue `#0A66C2`, dark blue `#004182`, soft blue `#E8F1FA`, canvas `#F3F2EF`, ink `#191919`, muted `#666666`, and line `#E0DFDC`.
- Card radius/shadow, pill-shaped primary buttons, input radius and target height are already closely aligned in the shared components.
- React uses Lucide outline icons; Flutter uses Material outlined icons. Their style and meaning are similar, but glyphs are not pixel-identical.
- Web requests Inter with a system fallback; Flutter uses the platform Material font. On Android both normally resolve to the system UI font, but the Web Inter font can differ when available.
- Web uses a persistent header/menu; Mobile uses bottom navigation and vertically stacked content. These are appropriate platform adaptations, not missing business flows.

## Final screenshot comparison

Compared React Web and Flutter Web-rendered Mobile at a 390×844 phone viewport for the public home, login and Developer signup screens. The home screenshots exposed smaller Mobile headline/body type and tighter hero/section spacing. Mobile typography and spacing were adjusted to Web’s responsive scale; the resulting layout, text hierarchy, CTA sizes and profile preview placement are substantially closer. A small headline line-wrap difference remains due to Web/Flutter system-font metrics. Login and signup fields, labels, validation controls, card treatment and primary actions are aligned; Mobile retains its native back action and role chooser.

Authenticated Developer and Organization screens were audited against the route inventory, feature screens, API services and widget tests. They were not screenshot-compared against live data because the local Spring API at `localhost:8080` was not running. The final profile-route inspection exposed an infinite-width button constraint in the language selector row; the shared button theme now allows row-sized buttons, with a narrow-screen regression test using the production theme.

## API, validation and role coverage

- Developer and Organization auth, profile, offer, application, dashboard, search, message and notification calls map to the existing Spring API. JWT session protection is present on both clients.
- Signup fields and validation are substantially aligned; Mobile uses secure token storage and Firebase push handling without backend changes.
- The source defines Developer and Organization roles only. No Admin route/role is present in the React reference or the corresponding API, so no Admin feature should be invented for Mobile.

## Corrections implemented

1. Added offer match/default sort selection to Organization Developer search.
2. Added unread Developer notification and pending Organization application navigation badges, including refresh and visible error handling.
3. Changed the Mobile login “remember me” default to opt-in, preserving the existing toggle and secure-storage behavior.
4. Centralized French medium date / short time formatting and applied it across offer, application, message and notification dates.
5. Matched the Mobile public home typography and vertical spacing more closely to the responsive Web reference.
6. Removed infinite minimum widths from shared filled/outlined buttons, preventing layout failures when buttons appear in constrained rows.
7. Displayed the organization’s name in the organization home hero, profile and offers heading, keeping those views aligned with the loaded profile.
8. Matched the Web skills autocomplete on offer forms: focusing the Mobile skill field opens the complete scrollable suggestion list, with no eight-item cap; filtering and selecting suggestions still work.
9. Removed the “Profil de l’organisation” shortcut from both the organization home list and dashboard; the profile remains accessible from the offers page.
10. Added the Web-equivalent empty state to developer search: when no organization offers exist, the comparison menu itself says so and links to offer management; returning refreshes the list.

## Remaining intentional differences

- Mobile uses native back/bottom navigation and a role chooser; Web uses browser history, a responsive header menu and separate role URLs.
- Flutter uses platform system typography and Material outline icons rather than Web’s font stack and Lucide glyphs; minor line wrapping/icon-shape differences remain.
- Mobile uses incremental scrolling and native transient filter state rather than Web’s numbered pagination and URL-synchronized filters.
- Password recovery is only a `#` placeholder on Web, so no unsupported reset flow or deceptive no-op action was added to Mobile.
- No Admin role or feature exists in the React routes/API; none was invented for Mobile.

## Validation

- `flutter analyze`: no issues found.
- `flutter test`: all 107 tests passed, including the production-theme profile-language row regression at 320px, organization-name coverage in the home/profile and at 320px in offers, the skills suggestion dropdown test at 320px, the organization home shortcut check, and the empty-offer comparison flow.
- API contract behavior was exercised through the existing mocked HTTP/widget tests; live Spring/PostgreSQL/Firebase integration was not available during this audit.

**Outcome:** Developer and Organization feature parity is verified against the available Web routes and API contracts, with responsive Mobile adaptations documented above. Pixel-identical rendering and live-backend synchronization are not claimed.

