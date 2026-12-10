# Sprint 1 Plan

**Project:** VenueEase - Online Venue and Room Booking System  
**Team:** VenueEase Team

## Sprint Information

**Sprint Number:** 1  
**Duration:** 4 calendar days (07–10 December 2026)  
**Start Date:** 07/12/2026  
**End Date / Internal Deadline:** 12/12/2026  
**Sprint 1 Owner:** Mahmoud Nasser Abu Kraiem (sole implementation owner)  
**Estimated Sprint Effort:** 24 hours (previous task estimates; subject to owner availability)  
**Planned Story Points:** 8  
**Assignment 2:** Prepare the Sprint 1 work report after execution, using the actual task dates, standup minutes, problems and solutions.

---

## Sprint Goal

Set up the VenueEase Flutter project with Firebase and allow customers to register and registered customers and administrators to sign in, access the correct screens, and sign out.

---

## Selected User Stories

### Supporting Task: Project Setup & Configuration

**Points:** Not estimated separately (technical setup, not a new user story)  
**Assigned to:** Mahmoud Nasser Abu Kraiem
**Priority:** Must-Have

**Description:** Prepare the Flutter development environment, GitHub repository, and Firebase project for US-01 and US-02.

**Tasks:**
- [ ] Verify the GitHub repository, branches, issues, and Sprint 1 milestone - Mahmoud Nasser Abu Kraiem (1 hour)
- [ ] Configure Firebase in the Flutter project and enable email/password authentication - Mahmoud Nasser Abu Kraiem (2 hours)
- [ ] Add initial setup instructions to README - Mahmoud Nasser Abu Kraiem (1 hour)
- [ ] Verify the project runs locally - Mahmoud Nasser Abu Kraiem (included in integration and setup time)

**Acceptance Criteria:**
- [ ] The project runs locally and setup instructions are available to the team.
- [ ] Firebase Authentication is configured and working.
- [ ] README contains project setup instructions.

---

### Story US-01: Customer Registration

**GitHub Issue:** [#1](https://github.com/devMahmoudKrayem/Venue-Ease/issues/1)  
**Points:** 3  
**Assigned to:** Mahmoud Nasser Abu Kraiem
**Priority:** Must-Have

**Description:**

As a new customer,  
I want to create an account with my email and password,  
So that I can send booking requests and follow them online.

**Tasks:**
- [ ] Design the registration screen with name, email, and password fields - Mahmoud Nasser Abu Kraiem (2 hours)
- [ ] Add required-field, email, and password validation - Mahmoud Nasser Abu Kraiem (1 hour)
- [ ] Implement customer registration using Firebase Authentication and handle duplicate emails - Mahmoud Nasser Abu Kraiem (2 hours)
- [ ] Store the customer profile and default `user` role securely, with initial Firestore rules that prevent self-assignment of the admin role - Mahmoud Nasser Abu Kraiem (2 hours)
- [ ] Integrate registration with navigation to the venue list placeholder - Mahmoud Nasser Abu Kraiem (1 hour)
- [ ] Write and run registration tests for valid and invalid inputs - Mahmoud Nasser Abu Kraiem (2 hours)

**Acceptance Criteria:**
- [ ] Given I am on the registration screen, when I enter my name, a valid email address, and a password of at least 6 characters, then my account is created with the `user` role and I am taken to the venue list.
- [ ] Given I am on the registration screen, when I enter an email that is already registered, then I see "This email is already registered" and no account is created.
- [ ] Given I am on the registration screen, when I enter a password shorter than 6 characters, then I see "Password must be at least 6 characters" and no account is created.
- [ ] Given I am on the registration screen, when I enter an email in the wrong format, such as "ahmed.com", then I see "Please enter a valid email address" and the form is not submitted.
- [ ] Given I am on the registration screen, when I leave the name, email, or password field empty, then I see "This field is required" under the empty field and the form is not submitted.

**Dependency:** Firebase project setup.

---

### Story US-02: Sign In by Role

**GitHub Issue:** [#2](https://github.com/devMahmoudKrayem/Venue-Ease/issues/2)  
**Points:** 5  
**Assigned to:** Mahmoud Nasser Abu Kraiem
**Priority:** Must-Have

**Description:**

As a registered user,  
I want to sign in and see the screens for my account type,  
So that customers and administrators only see the actions that apply to them.

**Tasks:**
- [ ] Design the sign-in screen - Mahmoud Nasser Abu Kraiem (1 hour)
- [ ] Implement Firebase email/password sign-in and handle incorrect credentials - Mahmoud Nasser Abu Kraiem (2 hours)
- [ ] Create a test administrator account and assign the `admin` role through authorized Firebase administration - Mahmoud Nasser Abu Kraiem (1 hour)
- [ ] Implement role-based navigation and sign-out - Mahmoud Nasser Abu Kraiem (1 hour)
- [ ] Create basic customer and administrator screens with the appropriate navigation options - Mahmoud Nasser Abu Kraiem (2 hours)
- [ ] Integrate and test customer sign-in, administrator sign-in, invalid credentials, sign-out, and role restrictions - Mahmoud Nasser Abu Kraiem (3 hours)

**Acceptance Criteria:**
- [ ] Given I have a customer account, when I sign in with my correct email and password, then I see the customer screens (venue list and My Bookings).
- [ ] Given I have an administrator account, when I sign in with my correct email and password, then I see the administrator screens (Manage Venues and Booking Requests).
- [ ] Given I am on the sign-in screen, when I enter a wrong email or password, then I see "Incorrect email or password" and I stay on the sign-in screen.
- [ ] Given I am signed in, when I tap Sign Out, then I return to the sign-in screen.

**Dependency:** US-01. Administrator accounts are created by the team in Firebase; there is no administrator registration screen.

**Total Selected:** 8 story points

### Task Assignments Summary

The team agreed that each sprint will be implemented by one responsible member rather than dividing its implementation among four members. Mahmoud Nasser Abu Kraiem is responsible for implementing all Sprint 1 tasks. Hamza, Ahmed, and Anas participate in sprint meetings, code reviews, the sprint review and retrospective, and provide feedback without dividing implementation tasks among themselves.

| Responsibility | Assigned to | Estimated Hours |
|---|---|---:|
| Project setup and configuration | Mahmoud Nasser Abu Kraiem | 4 |
| US-01: Customer Registration | Mahmoud Nasser Abu Kraiem | 10 |
| US-02: Sign In by Role | Mahmoud Nasser Abu Kraiem | 10 |
| **Total** | **Mahmoud Nasser Abu Kraiem** | **24** |

Mahmoud Nasser Abu Kraiem is confirmed as the Sprint 1 owner. The owners of later sprints will be confirmed separately by the team. The original six-sprint backlog remains unchanged; ownership of later sprints will be allocated separately.

---

## Definition of Done

A story is considered done when:

- [ ] All tasks are completed and all acceptance criteria are met.
- [ ] Code follows Flutter and Dart coding standards.
- [ ] Unit or widget tests are written and passing, with overall test coverage of at least 70%.
- [ ] Integration tests pass.
- [ ] Firestore security rules cover the data the story reads or writes.
- [ ] Code is reviewed by at least one of the other team members (Hamza, Ahmed, or Anas).
- [ ] The pull request is approved and merged into the main branch.
- [ ] The Product Owner manually tests and accepts the story.
- [ ] No critical bugs remain.
- [ ] Documentation is updated if needed.
- [ ] The GitHub Issue is updated and closed, and its project card is moved to Done.

---

## Sprint Schedule

### Monday, 07 December 2026
- Sprint planning, confirm scope and individual sprint ownership.
- Verify GitHub and start Flutter and Firebase setup.

### Tuesday, 08 December 2026
- Daily standup (15 minutes).
- Complete setup and implement US-01 registration, validation and profile storage.

### Wednesday, 09 December 2026
- Daily standup (15 minutes).
- Complete US-01 and implement US-02 sign-in, role-based navigation and sign-out.

### Thursday, 12 December 2026 — Internal Deadline
- Daily standup (15 minutes).
- Complete integration testing, bug fixing, code review and pull request.
- Hold sprint review and retrospective.
- Record actual completed tasks, start/end dates, standup minutes, encountered problems, proposed solutions and the solution used for the Assignment 2 report.

This is a planned schedule; the execution report will record actual work and dates, not planned activities as completed.

---

## Daily Standup Schedule

**Time:** 6:00 PM (Gaza local time); on 10 December, 5:45 PM before the sprint review.  
**Days:** 07–10 December 2026 (daily during Sprint 1)  
**Duration:** 15 minutes maximum  
**Location:** VenueEase Team WhatsApp group (group call or chat if connection is weak)

**Format:** Mahmoud reports implementation progress and blockers; the other members report review or support activities and provide feedback. Each member answers:

1. What did I complete since the last standup?
2. What will I work on next?
3. Any blockers or help needed?

---

## Sprint Review Plan

**Date/Time:** 10/12/2026, 6:00 PM  
**Attendees:** Mahmoud, Hamza, Ahmed, Anas, and Instructor (subject to instructor availability)

**Agenda:**

1. Review the sprint goal - Scrum Master (5 minutes).
2. Demo completed features - Mahmoud Nasser Abu Kraiem (30 minutes).
   - Flutter and Firebase setup.
   - Customer registration and validation (US-01).
   - Customer and administrator sign-in and sign-out (US-02).
3. Review incomplete work - Team (5 minutes).
4. Get feedback - Instructor (15 minutes).
5. Discuss Sprint 2 priorities - Product Owner (5 minutes).

---

## Sprint Retrospective Plan

**Date/Time:** 10/12/2026, 7:00 PM (after sprint review)  
**Attendees:** Mahmoud, Hamza, Ahmed, and Anas

**Format:**

1. What went well?
2. What did not go well?
3. What will we improve?
4. Agree on action items for Sprint 2.

---

## Risks and Mitigation

**Risk 1: Firebase configuration or authentication errors**
- Mitigation: Configure Firebase early and test both account types before completing the screens.

**Risk 2: Git merge conflicts**
- Mitigation: Use small feature branches, pull requests, and regular code reviews.

**Risk 3: Internet or electricity interruptions**
- Mitigation: Work locally when possible, share updates when connected, and seek team support while keeping one implementation owner.

**Risk 4: Other courses, exams, or unavailable team members**
- Mitigation: Communicate early, share knowledge, and review the owner’s availability and communicate any risk to the deadline.

---

## Communication Plan

**Daily:**
- Check the WhatsApp group.
- Update GitHub issues and move project cards according to actual progress.

**Daily during Sprint 1:**
- Hold a 15-minute standup.

**As Needed:**
- Discuss technical problems in GitHub issues or WhatsApp.
- Provide technical feedback and code reviews while preserving individual sprint ownership.

**Sprint Ceremonies:**
- Sprint planning at the start, sprint review and retrospective at the end.

---

## Success Metrics

Sprint 1 will be successful if:

- [ ] The sprint goal is achieved.
- [ ] US-01 and US-02 are completed (8 story points).
- [ ] Flutter and Firebase setup is working and documented for the team.
- [ ] All acceptance criteria are met.
- [ ] Customer registration, role-based sign-in, and sign-out are demonstrated.
- [ ] No major bugs remain.
- [ ] Code reviews pass and test coverage is at least 70%.
- [ ] The team identifies improvements and is ready to start Sprint 2.

---

## Notes

- Sprint 1 is planned with 8 story points because the team has no measured velocity yet and must also complete the project setup.
- Customer and administrator destination screens are basic navigation placeholders in Sprint 1. Full venue browsing, booking and administrator features will be implemented in later sprints.
- Only customers register through the application. Administrator accounts are created by the team using Firebase administration.
- The internal deadline is 10/12/2026. Each sprint has one implementation owner. Mahmoud Nasser Abu Kraiem is confirmed as the Sprint 1 owner. The 24-hour effort estimate and meeting times remain subject to actual availability and team confirmation. The Scrum roles below remain unchanged.

---

**Prepared by:** Hamza Mohammad Yassin Barakat (Scrum Master, proposed pending role confirmation)  
**Date:** 06/12/2026  
**Reviewed by Team:** Pending review by Mahmoud Nasser Abu Kraiem, Hamza Mohammad Yassin Barakat, Ahmed Abdel Aal Al-Shoubaki, and Anas Sharif Hassan Al-Helou.

**Team Commitment:**

We commit to working together, communicating openly, supporting each other, and delivering our best work this sprint.

**Signatures (to be completed by the team):**

- Mahmoud Nasser Abu Kraiem - [Date]
- Hamza Mohammad Yassin Barakat - [Date]
- Ahmed Abdel Aal Al-Shoubaki - [Date]
- Anas Sharif Hassan Al-Helou - [Date]
