# Sprint 1 Plan

**Project:** VenueEase - Online Venue and Room Booking System  
**Team:** VenueEase Team

## Sprint Information

**Sprint Number:** 1  
**Duration:** 7 calendar days (06–12 December 2026)  
**Start Date:** 06/12/2026  
**End Date / Internal Deadline:** 12/12/2026  
**Sprint 1 Owner:** Anas Sharif Hassan Al-Helou  
**Sprint Capacity:** 24 hours of implementation for one owner (about 3.5 hours per day over 7 days), plus 3 hours of team review and support  
**Planned Story Points:** 8

---

## Sprint Goal

Set up the VenueEase Flutter project with Firebase and allow customers to register and registered customers and administrators to sign in, access the correct screens, and sign out.

---

## Selected User Stories

### Supporting Task: Project Setup & Configuration

**Points:** Not estimated separately (technical setup, not a new user story)  
**Assigned to:** Anas Sharif Hassan Al-Helou  
**Priority:** Must-Have  

**Description:** Prepare the Flutter development environment, GitHub repository, and Firebase project for US-01 and US-02.

**Tasks:**

- [ ] Verify the GitHub repository, branches, issues, and Sprint 1 milestone - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Configure Firebase in the Flutter project and enable email/password authentication - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Add initial setup instructions to README - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Verify the project runs locally - Anas Sharif Hassan Al-Helou (included in integration and setup time)
- [ ] Follow the README on a clean machine to confirm the setup instructions work - Ahmed Abdel Aal Al-Shoubaki (1 hour, review and support)

**Acceptance Criteria:**

- [ ] The project runs locally and setup instructions are available to the team.
- [ ] Firebase Authentication is configured and working.
- [ ] README contains project setup instructions.

---

### Story US-01: Customer Registration

**GitHub Issue:** [#1](https://github.com/devMahmoudKrayem/Venue-Ease/issues/1)  
**Points:** 3  
**Assigned to:** Anas Sharif Hassan Al-Helou  
**Priority:** Must-Have  

**Description:**

As a new customer,  
I want to create an account with my email and password,  
So that I can send booking requests and follow them online.

**Tasks:**

- [ ] Design the registration screen with name, email, and password fields - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Add required-field, email, and password validation - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Implement customer registration using Firebase Authentication and handle duplicate emails - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Store the customer profile and default `user` role securely, with initial Firestore rules that prevent self-assignment of the admin role - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Integrate registration with navigation to the venue list placeholder - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Write and run registration tests for valid and invalid inputs - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Review and merge the US-01 pull request - Mahmoud Nasser Abu Kraiem (1 hour, review and support)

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
**Assigned to:** Anas Sharif Hassan Al-Helou  
**Priority:** Must-Have  

**Description:**

As a registered user,  
I want to sign in and see the screens for my account type,  
So that customers and administrators only see the actions that apply to them.

**Tasks:**

- [ ] Design the sign-in screen - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Implement Firebase email/password sign-in and handle incorrect credentials - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Create a test administrator account and assign the `admin` role through authorized Firebase administration - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Implement role-based navigation and sign-out - Anas Sharif Hassan Al-Helou (1 hour)
- [ ] Create basic customer and administrator screens with the appropriate navigation options - Anas Sharif Hassan Al-Helou (2 hours)
- [ ] Integrate and test customer sign-in, administrator sign-in, invalid credentials, sign-out, and role restrictions - Anas Sharif Hassan Al-Helou (3 hours)
- [ ] Review and merge the US-02 pull request - Hamza Mohammad Yassin Barakat (1 hour, review and support)

**Acceptance Criteria:**

- [ ] Given I have a customer account, when I sign in with my correct email and password, then I see the customer screens (venue list and My Bookings).
- [ ] Given I have an administrator account, when I sign in with my correct email and password, then I see the administrator screens (Manage Venues and Booking Requests).
- [ ] Given I am on the sign-in screen, when I enter a wrong email or password, then I see "Incorrect email or password" and I stay on the sign-in screen.
- [ ] Given I am signed in, when I tap Sign Out, then I return to the sign-in screen.

**Dependency:** US-01. Administrator accounts are created by the team in Firebase; there is no administrator registration screen.

**Total Selected:** 8 story points

---

### Task Assignments Summary

The team follows a sprint-ownership model: each sprint is implemented in full by one responsible member, and ownership rotates so that every member writes code during the project. Anas Sharif Hassan Al-Helou owns Sprint 1. The other members review his pull requests before they are merged into the main branch, give feedback in the daily standups, and join the sprint review and retrospective.

| Responsibility | Assigned to | Estimated Hours |
|---|---|---:|
| Project setup and configuration | Anas Sharif Hassan Al-Helou | 4 |
| US-01: Customer Registration | Anas Sharif Hassan Al-Helou | 10 |
| US-02: Sign In by Role | Anas Sharif Hassan Al-Helou | 10 |
| **Implementation total** | **Anas Sharif Hassan Al-Helou** | **24** |
| Review and merge US-01 pull request | Mahmoud Nasser Abu Kraiem | 1 |
| Review and merge US-02 pull request | Hamza Mohammad Yassin Barakat | 1 |
| Verify README setup instructions | Ahmed Abdel Aal Al-Shoubaki | 1 |
| **Review and support total** | **Mahmoud, Hamza, Ahmed** | **3** |

Owners of later sprints will be confirmed by the team before each sprint starts.

---

## Definition of Done

A story is considered done when:

- [ ] All tasks are completed and all acceptance criteria are met.
- [ ] Code follows Flutter and Dart coding standards.
- [ ] Unit or widget tests are written and passing, with overall test coverage of at least 70%.
- [ ] Integration tests pass.
- [ ] Firestore security rules cover the data the story reads or writes.
- [ ] Code is reviewed by at least one of the other team members (Mahmoud, Hamza, or Ahmed).
- [ ] The pull request is approved and merged into the main branch.
- [ ] The Product Owner manually tests and accepts the story.
- [ ] No critical bugs remain.
- [ ] Documentation is updated if needed.
- [ ] The GitHub Issue is updated and closed, and its project card is moved to Done.

---

## Sprint Schedule

### Sunday, 06 December 2026

- Sprint planning, confirm scope and sprint ownership.
- Verify GitHub, branches, issues and the Sprint 1 milestone.

### Monday, 07 December 2026

- Daily standup (15 minutes).
- Start Flutter and Firebase setup.

### Tuesday, 08 December 2026

- Daily standup (15 minutes).
- Complete setup and implement US-01 registration, validation and profile storage.

### Wednesday, 09 December 2026

- Daily standup (15 minutes).
- Complete US-01 and implement US-02 sign-in, role-based navigation and sign-out.

### Thursday, 10 December 2026

- Daily standup (15 minutes).
- Continue US-02 screens and write the registration and sign-in tests.
- Open the pull request for US-01 for review.

### Friday, 11 December 2026

- Daily standup (15 minutes).
- Integration testing and bug fixing for US-01 and US-02.
- Open the pull request for US-02 for review.

### Saturday, 12 December 2026 — Internal Deadline

- Daily standup (15 minutes).
- Final code review, merge of the pull requests, and last bug fixes.
- Hold the sprint review and retrospective.
- Record actual completed tasks, start and end dates, standup minutes, problems and solutions for the Sprint 1 work report.

This is a planned schedule; the execution report will record actual work and dates, not planned activities as completed.

---

## Daily Standup Schedule

**Time:** 6:00 PM (Gaza local time); on 12 December, 5:45 PM before the sprint review.  
**Days:** 06–12 December 2026 (daily during Sprint 1)  
**Duration:** 15 minutes maximum  
**Location:** VenueEase Team WhatsApp group (group call or chat if connection is weak)  

**Format:** Anas reports implementation progress and blockers; the other members report review or support activities and provide feedback. Each member answers:

1. What did I complete since the last standup?
2. What will I work on next?
3. Any blockers or help needed?

---

## Sprint Review Plan

**Date/Time:** 12/12/2026, 6:00 PM  
**Attendees:** Mahmoud, Hamza, Ahmed, Anas, and Instructor (subject to instructor availability)

**Agenda:**

1. Review the sprint goal - Scrum Master (5 minutes).
2. Demo completed features - Anas Sharif Hassan Al-Helou (30 minutes).
   - Flutter and Firebase setup.
   - Customer registration and validation (US-01).
   - Customer and administrator sign-in and sign-out (US-02).
3. Review incomplete work - Team (5 minutes).
4. Get feedback - Instructor (15 minutes).
5. Discuss Sprint 2 priorities - Product Owner (5 minutes).

---

## Sprint Retrospective Plan

**Date/Time:** 12/12/2026, 7:00 PM (after sprint review)  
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

- Mitigation: Work locally when possible, share updates when connected, and ask the team for support while keeping one implementation owner.

**Risk 4: Other courses, exams, or unavailable team members**

- Mitigation: Communicate early, share knowledge, and tell the team as soon as the deadline is at risk.

---

## Communication Plan

**Daily:**

- Check the WhatsApp group.
- Update GitHub issues and move project cards according to actual progress.
- Hold a 15-minute standup during Sprint 1.

**As Needed:**

- Discuss technical problems in GitHub issues or WhatsApp.
- Provide technical feedback and code reviews while preserving sprint ownership.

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
- Only customers register through the application. Administrator accounts are created by the team in Firebase.
---

**First drafted:** 06/12/2026   
**Reviewed by Team:** Mahmoud Nasser Abu Kraiem, Hamza Mohammad Yassin Barakat, Ahmed Abdel Aal Al-Shoubaki, and Anas Sharif Hassan Al-Helou.

**Team Commitment:**

We commit to working together, communicating openly, supporting each other, and delivering our best work this sprint.

**Signatures (each member writes the date they read the plan):**

- Mahmoud Nasser Abu Kraiem - 10/12/2026
- Hamza Mohammad Barakat - 10/12/2026
- Ahmed Abdel Aal Al-Shoubaki - 10/12/2026
- Anas Sharif Al-Helou - 10/12/2026
