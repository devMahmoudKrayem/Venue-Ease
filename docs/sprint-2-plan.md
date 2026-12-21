# Sprint 2 Plan

**Project:** VenueEase - Online Venue and Room Booking System  
**Team:** VenueEase Team

## Sprint Information

**Sprint Number:** 2  
**Course Weeks:** 5–6  
**Duration:** 7 calendar days (14–20 December 2026)  
**Start Date:** 14/12/2026  
**End Date:** 20/12/2026 (Internal Deadline)  
**Sprint 2 Owner:** Anas Sharif Hassan Al-Helou  
**Team Capacity:** 24 hours of implementation and 3 hours of team review and support (27 hours total; 8 story points)

---

## Sprint Goal

Signed-in customers can browse halls and rooms, refresh the list, and open the details of a selected venue. If no venues are available or the connection fails, the app explains what happened and lets the customer try again.

---

## Selected User Stories

### Supporting Task: Firestore Setup and Security Rules

**Points:** Included in setup work (no separate story points)  
**Assigned to:** Anas Sharif Hassan Al-Helou (implementation), Ahmed Abdel Aal Al-Shoubaki (verification)  
**Priority:** Must-Have

**Description:**  
Verify the existing `users` collection, prepare `venues` and `bookings` in Cloud Firestore, and check access for customers and administrators.

**Tasks:**

- [ ] Sync `develop`, check the Sprint 2 milestone and verify the `users` documents and roles from Sprint 1 - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Document the `venues` fields and add sample halls and rooms with test photos - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Document the `bookings` fields and create a sample booking linked to a test customer and venue in the test environment - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Update and test `firestore.rules` before publishing them to the test project - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Verify sample data, customer and admin access, and the Sprint 1 sign-in flow under the updated rules - Ahmed Abdel Aal Al-Shoubaki (1 hour, review and support)

**Firestore Data for Testing:**

| Collection | Planned Data | Access in Sprint 2 |
| --- | --- | --- |
| `users` | Existing profiles with `user` or `admin` roles | Users can read their own profile and update names and photos. They cannot change their role. |
| `venues` | `name`, `location`, `capacity`, `description`, `photoUrl`, `createdAt` and `updatedAt`. Optional fields include `pricePerHour` and `amenities`. | Signed-in users can read venues. Only admins can write them. |
| `bookings` | Proposed fields include `userId`, `venueId`, `bookingDate`, `startTime`, `guestCount`, `status`, `notes` and `createdAt` (full-day booking; `startTime` is informational only). | The team creates test data through the Firebase console. App access stays blocked until Sprint 3. |

**Acceptance Criteria:**

- [ ] The team can verify all three collections in the test project and trace the sample booking to the correct test customer and venue.
- [ ] A signed-in customer can read the sample venues. A signed-out visitor cannot read them, and a customer cannot edit them.
- [ ] A customer can register, sign in, read their own profile and sign out. An administrator can sign in and reach the admin dashboard.
- [ ] Customers cannot change their role or edit another user's profile. The app cannot read or write booking records in Sprint 2.

---

### Story US-03: Browse Venues

**GitHub Issue:** [#3](https://github.com/devMahmoudKrayem/Venue-Ease/issues/3)  
**Points:** 5  
**Assigned to:** Anas Sharif Hassan Al-Helou (lead), Mahmoud Nasser Abu Kraiem (review)  
**Priority:** Must-Have

**Description:**  
As a customer,  
I want to browse halls and rooms with their photo, capacity, and location,  
So that I can compare venue choices in one place.

**Tasks:**

- [ ] Create `VenueModel` and `VenueFailure` and validate incoming capacity and price values - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Fetch venues from the Firestore server in `VenueController` and handle timeouts, access errors and unexpected failures separately - Anas Sharif Hassan Al-Helou (4 hours)
- [ ] Build the featured and standard venue cards in `CustomerHomeView` and support pull-to-refresh - Anas Sharif Hassan Al-Helou (3 hours)
- [ ] Add loading, empty and offline states with a working Retry button - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Write and run unit and widget tests for venue data, error handling, refresh and retry - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Review and merge the US-03 pull request into `develop` - Mahmoud Nasser Abu Kraiem (1 hour, review and support)

**Acceptance Criteria:**

- [ ] Given I am signed in as a customer, when I open the venue list, then I see each venue's photo, name, capacity, and location.
- [ ] Given a venue has been added or edited in Cloud Firestore, when I open or refresh the venue list, then I see the latest venue details.
- [ ] Given no venues have been added, when I open the venue list, then I see "No venues are available yet".
- [ ] Given my phone has no internet connection, when I open the venue list, then I see "Could not load venues. Check your connection and try again" and I see a Retry button.

**Dependency:** US-02 and the sample venues prepared during setup.

---

### Story US-04: View Venue Details

**GitHub Issue:** [#4](https://github.com/devMahmoudKrayem/Venue-Ease/issues/4)  
**Points:** 3  
**Assigned to:** Anas Sharif Hassan Al-Helou (lead), Hamza Mohammad Yassin Barakat (review)  
**Priority:** Must-Have

**Description:**  
As a customer,  
I want to open a venue and see its full details,  
So that I can decide whether it fits my event.

**Tasks:**

- [ ] Build `VenueDetailsView` with the venue photo, name, location, capacity and full description - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Open the selected venue from both `VenueHeroCard` and `VenueCard` and support back navigation - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Handle unavailable photos and missing optional data without losing the rest of the details - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Display the Check Availability button and show a brief coming-soon message when tapped - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Run widget, navigation and integration tests for the list-to-details flow and check overall test coverage - Anas Sharif Hassan Al-Helou (3 hours)
- [ ] Review and merge the US-04 pull request into `develop` - Hamza Mohammad Yassin Barakat (1 hour, review and support)

**Acceptance Criteria:**

- [ ] Given I am on the venue list, when I tap a featured or standard card, then the details screen opens for the venue I selected.
- [ ] Given I open a venue, when its details load, then I see its photo, name, location, capacity and full description.
- [ ] Given I am viewing a venue, when I look at the available actions, then I see a Check Availability button.
- [ ] Given I am on the details screen, when I tap Back, then I return to the venue list.

**Dependency:** US-03.

**Total Selected:** 8 story points

---

### Task Assignments Summary

Anas continues as the implementation owner for Sprint 2 to connect the venue list and details screens to the customer screens from Sprint 1. The team plans to rotate ownership from Sprint 3 onward and confirm each owner during planning.

| Responsibility | Assigned to | Estimated Hours |
| --- | --- | ---: |
| Firestore setup, sample data and rules | Anas Sharif Hassan Al-Helou | 4 |
| US-03: Browse Venues | Anas Sharif Hassan Al-Helou | 12 |
| US-04: View Venue Details and integration tests | Anas Sharif Hassan Al-Helou | 8 |
| **Implementation total** | **Anas Sharif Hassan Al-Helou** | **24** |
| Review US-03 and check both stories as Product Owner | Mahmoud Nasser Abu Kraiem | 1 |
| Review US-04 and coordinate the sprint review as Scrum Master | Hamza Mohammad Yassin Barakat | 1 |
| Verify test data, access rules and authentication | Ahmed Abdel Aal Al-Shoubaki | 1 |
| **Review and support total** | **Mahmoud, Hamza, Ahmed** | **3** |
| **Total planned effort** | **VenueEase Team** | **27** |

---

## Definition of Done

A story is considered done when:

- [ ] All tasks and acceptance criteria for the story are complete.
- [ ] Code follows Flutter/Dart standards and `flutter analyze` reports no unresolved issues.
- [ ] Unit, widget and integration tests pass (minimum 70% overall coverage via `flutter test --coverage`, attached to the pull request).
- [ ] The team verifies the relevant Firestore rules and confirms that existing authentication and role-based navigation still work.
- [ ] Code is reviewed and approved by at least one teammate before merging into `develop`.
- [ ] The Product Owner manually tests and accepts the story.
- [ ] No critical bugs remain, and any affected documentation is updated.
- [ ] The GitHub issue is closed and its project card is moved to Done.

**Sprint release:** After both stories pass final testing and the Product Owner accepts them, the team reviews and merges a pull request from `develop` into `main`.

---

## Sprint Schedule

### Monday, 14 December 2026

- Hold sprint planning, confirm ownership and check that US-02 is available on `develop`.
- Agree on the Firestore fields, prepare test venues and a sample booking, and create `feature/us-03-browse-venues`.

### Tuesday, 15 December 2026

- Daily standup (15 minutes).
- Implement the venue models, start `VenueController` and test the updated Firestore rules.
- Ahmed checks the test data, sign-in flows and access restrictions in the test project.

### Wednesday, 16 December 2026

- Daily standup (15 minutes).
- Complete venue fetching and connect the cards, loading state, empty state and offline retry to `CustomerHomeView`.

### Thursday, 17 December 2026

- Daily standup (15 minutes).
- Run analysis and US-03 tests. Attach the results and coverage summary to the US-03 pull request.
- Mahmoud reviews the pull request. Anas addresses feedback before approval and merge into `develop`.

### Friday, 18 December 2026

- Daily standup (15 minutes).
- Mahmoud checks US-03 against its acceptance criteria.
- Create `feature/us-04-view-venue-details` from the updated `develop` branch. Build the details screen and connect both card types.

### Saturday, 19 December 2026

- Daily standup (15 minutes).
- Complete the image fallback and Check Availability button. Test navigation, selected venue data and the return to the list.
- Attach the analysis, test and coverage results to the US-04 pull request and request a review from Hamza.

### Sunday, 20 December 2026 — Internal Deadline

- Hamza reviews US-04. Resolve any issues before merging the approved changes into `develop`.
- Run the final test suite and verify overall coverage. Mahmoud checks US-04 and confirms acceptance of both stories.
- If all release checks pass, review and merge `develop` into `main`.
- Hold the standup at 5:45 PM, sprint review at 6:00 PM and retrospective at 7:00 PM.
- Record actual dates, completed tasks, test results, blockers and outstanding work in the Sprint 2 work report.

---

## Daily Standup Schedule

**Time:** 6:00 PM (Gaza local time), except 5:45 PM on 20 December  
**Days:** Tuesday, 15 December through Sunday, 20 December 2026  
**Duration:** 15 minutes maximum  
**Location:** VenueEase Team WhatsApp group (call or chat depending on connectivity)

**Format:**  
Anas reports implementation progress. Mahmoud, Hamza and Ahmed report review and verification work. Each member answers:

1. What did I complete since the last standup?
2. What will I work on next?
3. Any blockers or help needed?

---

## Sprint Review Plan

**Date/Time:** 20/12/2026, 6:00 PM  
**Attendees:** Mahmoud, Hamza, Ahmed, Anas, and Instructor (subject to instructor availability)

**Agenda:**

1. Review sprint goal - Scrum Master (5 minutes).
2. Demo completed features - Anas Sharif Hassan Al-Helou (30 minutes):
   - Show the test collections and explain customer and admin permissions.
   - Browse venues, refresh the list, show the empty state and retry after a lost connection.
   - Open a venue from each card type, show the Check Availability button and return to the list.
3. Review incomplete work and test results - Team (5 minutes).
4. Get feedback - Instructor / Team (15 minutes).
5. Discuss Sprint 3 priorities - Product Owner (5 minutes).

---

## Sprint Retrospective Plan

**Date/Time:** 20/12/2026, 7:00 PM (after the sprint review)  
**Attendees:** Mahmoud, Hamza, Ahmed, and Anas (Team only)

**Format:**

1. What went well?
2. What didn't go well?
3. What will we improve?
4. Action items for Sprint 3 (with an assigned owner for each).

---

## Risks and Mitigation

**Risk 1: Cached venue data hides a connection failure**  
Mitigation: Fetch from the server with a timeout and test Retry after restoring the connection.

**Risk 2: New rules interfere with existing accounts**  
Mitigation: Check registration, profile access, sign-in and sign-out for the relevant roles in the test project. Confirm that a customer cannot gain admin privileges.

**Risk 3: Venue and booking fields differ across stories**  
Mitigation: Document field names and types before using the sample records. Review them with the owners of the booking and admin stories.

**Risk 4: Late reviews delay the release**  
Mitigation: Start US-04 from the latest approved `develop` branch. Open its pull request by 19 December and reserve time on 20 December for fixes and final tests.

**Risk 5: Internet or electricity interruptions**  
Mitigation: Run local tests when offline, share progress when connected and flag at-risk tasks in the team chat.

---

## Communication Plan

**Daily:**

- Check WhatsApp and report progress at the scheduled standup.
- Update GitHub issues and project cards to reflect actual progress.

**As Needed:**

- Discuss blockers in WhatsApp and record decisions in the relevant GitHub issue or pull request.
- Share analysis results, test output and the coverage percentage with reviewers.

**Sprint Ceremonies:**

- Hold planning on 14 December and the review and retrospective on 20 December.

---

## Success Metrics

Sprint 2 will be successful if:

- [ ] The team verifies the `users`, `venues` and `bookings` test data and the relevant access rules.
- [ ] US-03 and US-04 meet all acceptance criteria and the Product Owner accepts both stories (8 points).
- [ ] The demo covers venue browsing, refresh, empty and offline states, retry, details and back navigation.
- [ ] Authentication and role checks pass with the updated Firestore rules.
- [ ] Analysis and tests pass, overall coverage reaches at least 70%, and no critical bugs remain.
- [ ] The team merges both features into `develop`, completes the release to `main` and agrees on improvements for Sprint 3.

---

## Notes

- The proposal allocates course weeks 5–6 to Sprint 2. The team plans seven days of work from 14 to 20 December, with 20 December as the internal deadline.
- Sprint 1 provides the user profiles and sign-in flow. Sprint 2 prepares the venue and booking data. Sprint 3 implements availability checks (US-05) and booking requests (US-06), including the Request Booking action.
- The team enters sample venues and Cloudinary photo URLs in Firestore until the admin venue entry screen is ready in US-08.
- Price and amenities may appear when available. A missing or invalid price must never appear as "Free". Favorites remain outside Sprint 2.

---

**Prepared by:** Anas Sharif Hassan Al-Helou (Sprint 2 Owner)  
**Date:** 14/12/2026  
**Reviewed by Team:** Mahmoud Nasser Abu Kraiem, Hamza Mohammad Yassin Barakat, Ahmed Abdel Aal Al-Shoubaki, and Anas Sharif Hassan Al-Helou

**Team Commitment:**  
We commit to working together, communicating openly, supporting each other, and delivering our best work this sprint.

**Signatures:**

- Mahmoud Nasser Abu Kraiem - 17/12/2026
- Hamza Mohammad Yassin Barakat - 17/12/2026
- Ahmed Abdel Aal Al-Shoubaki - 17/12/2026
- Anas Sharif Hassan Al-Helou - 17/12/2026