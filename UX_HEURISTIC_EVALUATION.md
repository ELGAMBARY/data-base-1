# Quick Bite usability evaluation

Scope covers the public entrance, admin authentication and Student 1 workflows. Findings come from inspecting the earlier and revised components, running component tests, and exercising the API against SQL Server. The evaluation framework comes from [Nielsen Norman Group’s ten usability heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/).

| Heuristic | Earlier observation and current behavior | Main source |
|---|---|---|
| H1 · Visibility of system status | The workspace already displayed real statuses, busy buttons and save notifications. The landing page now shows scroll progress, and empty selector searches announce their result. | Landing.jsx, shared/ui.jsx |
| H2 · Real-world language | Business and zone names were visible. A dash beside unavailable actions gave no explanation. Directory rows now say “Review in approval queue”, “Super Admin required” or “Review closed”. | admin/BusinessList.jsx |
| H3 · User control | Cancel, Escape and logout were available. Shared dialogs now explicitly restore trigger focus and fall back to the workspace if an action removed the row. Native scrolling and direct sign-in remain available throughout the landing experience. | shared/ui.jsx, Landing.jsx |
| H4 · Consistency | Existing colors, type, controls and status labels carry through the new closing section, search controls and help disclosure. Zone and administrator choices now share a single selection component. | brand.css, shared/ui.jsx |
| H5 · Error prevention | Confirmation already explained suspension consequences. The phone label now states the digit count. Changing a picker search clears the previous selection, and required selection prevents submission of a hidden choice. | admin/Team.jsx, shared/ui.jsx |
| H6 · Recognition | Long lists previously required scanning. Admins can filter by name and pick a labeled option. Usernames disambiguate people with identical names. | admin/Team.jsx |
| H7 · Efficiency | Directory filters previously needed individual resets. Clear filters restores the full authorized directory. Skip links bypass public or admin navigation. | admin/BusinessList.jsx, admin/Workspace.jsx, Landing.jsx |
| H8 · Minimalist design | The previous hero had one entrance effect. A masked headline, moving food photograph and branded strip now carry the visual story. Decorative text is hidden from assistive technology. Workspace and login links are available before scrolling. | Landing.jsx, brand.css |
| H9 · Error recovery | SQL messages already explained failures and forms retained input. Empty picker searches now suggest clearing or shortening the search. A failed refresh following a successful write still offers a read retry. | backend/shared/errors.js, shared/ui.jsx, admin/Workspace.jsx |
| H10 · Help | The admin interface lacked an on-page workflow guide. A compact help disclosure now covers approval, suspension and the signed-in role’s options. A disabled assignment control explains its prerequisites. | admin/Workspace.jsx, admin/Team.jsx |

Frontend paths above are relative to frontend/src.

## Executed checks

- Nine in-memory DOM tests passed, covering workspace entry, collapsed navigation, password visibility, validation, business search and filters, filter reset, confirmation and cancellation, and account and zone selection.
- Six HTTP/SQL workflow tests passed on a disposable database, covering session guards, login, role and zone scope, approval, rejection, suspension, reinstatement, admin creation, reassignment and logout.
- ESLint and the Vite production build passed.
- Calculated contrast from the design tokens was 13.74:1 for forest on lime, 15.11:1 for forest on ivory and 6.32:1 for muted text on ivory. These results cover those solid-color pairs only.

## Manual checklist still open

- [ ] Inspect the landing page at 320 px, tablet and wide desktop widths, plus 200% zoom. Check headline clipping, image crops, text over images, table scrolling and page overflow.
- [ ] Scroll slowly and rapidly, follow both workspace links and navigate back. Repeat with reduced motion enabled and on a low-powered phone.
- [ ] Navigate by keyboard through login, filters, searchable selectors and dialogs. Check native focus containment, Escape, and focus recovery after a reviewed row disappears.
- [ ] Use a screen reader to check busy states, errors, save announcements and the help disclosure.
- [ ] Ask one Zone Admin and one Super Admin to review a business and find the appropriate next action without prompting.

Visual appearance, real-device animation, assistive-technology behavior and task completion by human participants have not been evaluated. WCAG 2.2 AA conformance remains unverified.

