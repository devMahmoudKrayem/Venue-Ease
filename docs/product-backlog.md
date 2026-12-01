# User Stories and Feature List

VenueEase - Online Venue and Room Booking System

| **Item**          | **Details**                                           |
|-------------------|-------------------------------------------------------|
| Project Name      | VenueEase - Online Venue and Room Booking System      |
| Team Name         | VenueEase Team                                        |
| Product Owner     | Mahmoud Nasser Suliman Abu Kraiem                     |
| Scrum Master      | Hamza Mohammad Yassin Barakat                         |
| GitHub Repository | https://github.com/devMahmoudKrayem/Venue-Ease        |
| GitHub Issues     | https://github.com/devMahmoudKrayem/Venue-Ease/issues |

## 1. User Types

| **User Type**                 | **Description**                                                                     | **Main Needs**                                                                   |
|-------------------------------|-------------------------------------------------------------------------------------|----------------------------------------------------------------------------------|
| Customer (Primary)            | An individual or organizer planning a wedding, conference, meeting, or other event. | Find a suitable venue, check its availability, and submit a reservation request. |
| Venue Administrator (Primary) | A hall or room owner, manager, or staff member responsible for reservations.        | Publish venue details, review requests, and keep the booking calendar organized. |
| Event Planner (Secondary)     | A person arranging events for clients or an organization.                           | Compare venues quickly and track requests for several events.                    |

## 2. Feature List

Features are taken from the project proposal and linked to their user stories.

| **\#** | **Feature**                          | **Description**                                                                                                                  | **Priority** | **User Stories**    |
|--------|--------------------------------------|----------------------------------------------------------------------------------------------------------------------------------|--------------|---------------------|
| F1     | Authentication and Role-Based Access | Customers and administrators sign in with Firebase Authentication; each account has a user or admin role.                        | Must-Have    | US-01, US-02, US-13 |
| F2     | Browse Online Venues                 | Customers view halls and rooms with Cloudinary photos, capacity, location, and basic details loaded from Firestore.              | Must-Have    | US-03, US-04        |
| F3     | Online Availability Check            | Customers select a date and the app checks booking records before a request is created; confirmed double bookings are prevented. | Must-Have    | US-05, US-10        |
| F4     | Online Reservation Request           | Customers submit event date, time, guest count, and notes; the request is stored in Cloud Firestore.                             | Must-Have    | US-06, US-12        |
| F5     | Admin Venue and Image Management     | Administrators add or edit venues, upload photos to Cloudinary, and save the image URL with the venue in Firestore.              | Must-Have    | US-08, US-09        |
| F6     | Booking Status                       | Customers view booking status online; administrators approve or reject requests through simple app screens.                      | Must-Have    | US-07, US-10, US-11 |
| A      | Booking Status Notifications         | A notification or in-app message when an administrator accepts or rejects a request.                                             | Nice-to-Have | US-14               |
| B      | Venue Favorites                      | Customers save favorite venues in their Firestore profile.                                                                       | Nice-to-Have | US-15               |
| C      | Simple Booking Reports               | Administrators view booking counts for each venue.                                                                               | Nice-to-Have | US-16               |

US-11, US-12, and US-13 are Should-Have stories that improve the Must-Have features F6, F4, and F1, so they are listed in those rows.

## 3. Backlog Summary

| **Priority** | **Number of Stories** | **Story Points** |
|--------------|-----------------------|------------------|
| Must-Have    | 10                    | 50               |
| Should-Have  | 3                     | 11               |
| Nice-to-Have | 3                     | 11               |
| Total        | 16                    | 72               |

Story points use the Fibonacci scale (1, 2, 3, 5, 8, 13). Sign In (US-02) is the 5-point reference story. Points are first estimates and will be confirmed with Planning Poker. Must-Have and Should-Have stories (61 points) are committed; Nice-to-Have stories (11 points) are built only if time permits.

## 4. Sprint Plan Overview

Stories are placed in the sprints of the proposal timeline. Each story is planned inside one sprint.

| **Sprint** | **Weeks** | **Stories**                                        | **Points**   | **Focus**                                                      |
|------------|-----------|----------------------------------------------------|--------------|----------------------------------------------------------------|
| Sprint 1   | 3 - 4     | US-01, US-02                                       | 8            | Repository and Firebase set-up, registration, sign in by role  |
| Sprint 2   | 5 - 6     | US-03, US-04                                       | 8            | Firestore collections, venue list and venue details            |
| Sprint 3   | 7 - 8     | US-05, US-06, US-07                                | 13           | Availability check, booking request, booking status            |
| Sprint 4   | 9 - 10    | US-08, US-09, US-10                                | 21           | Add and edit venues, photo upload, approve or reject requests  |
| Sprint 5   | 11 - 12   | US-11, US-12 (US-14, US-15, US-16 if time permits) | 6 (+11)      | Event tracking, validation, optional features                  |
| Sprint 6   | 13 - 14   | US-13                                              | 5            | Security check, final testing, documentation, demo             |
| **Total**  |           | **16 stories**                                     | **61 (+11)** | **Must-Have and Should-Have committed; Nice-to-Have optional** |

Sprint 1 is planned light because the team has no velocity yet and must also set up the repository and the Firebase project. Sprint 4 is the heaviest sprint. If the velocity measured in Sprints 1 to 3 is lower than 21 points, US-09 (Edit Venue) moves to Sprint 5.

## 5. Assumptions and Scope Notes

- **Roles:** The app has two account roles, "user" and "admin". Customers and event planners use the "user" role. Every administrator can manage every venue; venues are not divided between owners in this version.

- **Administrator accounts:** Customers register in the app (US-01). Administrator accounts are created by the team in the Firebase console and given the "admin" role. There is no administrator sign-up screen.

- **Booking rule:** A venue can have one approved booking per day. The time a customer enters is shown to the administrator but does not create separate time slots. Only approved bookings block a date; pending requests do not.

- **Booking calendar:** Administrators keep the booking calendar organized through the Booking Requests list (US-10) and automatic date blocking (US-05, US-10). A separate calendar screen is out of scope.

- **Sample data:** Venues are added in the app from Sprint 4 (US-08), and requests are approved from Sprint 4 (US-10). Until then, the team enters sample venues and approved bookings directly in Firestore, so US-03 to US-07 can be built and tested in Sprints 2 and 3.

## 6. Must-Have User Stories (Priority 1)

These stories cover the six core features in the proposal (F1 to F6).

### User Story US-01: Customer Registration

**As a** new customer,

**I want** to create an account with my email and password,

**So that** I can send booking requests and follow them online.

**Priority:** Must-Have **Story Points:** 3 **Sprint:** Sprint 1 **Feature:** F1

**Acceptance Criteria:**

1. **Given** I am on the registration screen  
   **When** I enter my name, a valid email address, and a password of at least 6 characters  
   **Then** my account is created with the "user" role  
   **And** I am taken to the venue list

2. **Given** I am on the registration screen  
   **When** I enter an email that is already registered  
   **Then** I see "This email is already registered"  
   **And** no account is created

3. **Given** I am on the registration screen  
   **When** I enter a password shorter than 6 characters  
   **Then** I see "Password must be at least 6 characters"  
   **And** no account is created

4. **Given** I am on the registration screen  
   **When** I enter an email in the wrong format, such as "ahmed.com"  
   **Then** I see "Please enter a valid email address"  
   **And** the form is not submitted

5. **Given** I am on the registration screen  
   **When** I leave the name, email, or password field empty  
   **Then** I see "This field is required" under the empty field  
   **And** the form is not submitted

**Depends on:** Firebase project set up (Sprint 1 set-up task).

### User Story US-02: Sign In by Role

**As a** registered user,

**I want** to sign in and see the screens for my account type,

**So that** customers and administrators only see the actions that apply to them.

**Priority:** Must-Have **Story Points:** 5 **Sprint:** Sprint 1 **Feature:** F1

**Acceptance Criteria:**

1. **Given** I have a customer account  
   **When** I sign in with my correct email and password  
   **Then** I see the customer screens (venue list and My Bookings)

2. **Given** I have an administrator account  
   **When** I sign in with my correct email and password  
   **Then** I see the administrator screens (Manage Venues and Booking Requests)

3. **Given** I am on the sign-in screen  
   **When** I enter a wrong email or password  
   **Then** I see "Incorrect email or password"  
   **And** I stay on the sign-in screen

4. **Given** I am signed in  
   **When** I tap Sign Out  
   **Then** I return to the sign-in screen

**Depends on:** US-01. Administrator accounts are created as described in Section 5.

### User Story US-03: Browse Venues

**As a** customer,

**I want** to browse halls and rooms with their photo, capacity, and location,

**So that** I can compare venue choices in one place.

**Priority:** Must-Have **Story Points:** 5 **Sprint:** Sprint 2 **Feature:** F2

**Acceptance Criteria:**

1. **Given** I am signed in as a customer  
   **When** I open the venue list  
   **Then** I see each venue's photo, name, capacity, and location

2. **Given** an administrator has added or edited a venue  
   **When** I open or refresh the venue list  
   **Then** I see the latest venue details

3. **Given** no venues have been added  
   **When** I open the venue list  
   **Then** I see "No venues are available yet"

4. **Given** my phone has no internet connection  
   **When** I open the venue list  
   **Then** I see "Could not load venues. Check your connection and try again"  
   **And** I see a Retry button

**Depends on:** US-02. Sample venues are entered in Firestore until US-08 is done (Section 5).

### User Story US-04: View Venue Details

**As a** customer,

**I want** to open a venue and see its details,

**So that** I can decide if it suits my event.

**Priority:** Must-Have **Story Points:** 3 **Sprint:** Sprint 2 **Feature:** F2

**Acceptance Criteria:**

1. **Given** I am on the venue list  
   **When** I tap a venue  
   **Then** I see its photo, name, capacity, location, and description

2. **Given** I am on the venue details screen  
   **When** the screen loads  
   **Then** I see a "Check Availability" button

3. **Given** I am on the venue details screen  
   **When** I tap Back  
   **Then** I return to the venue list

**Depends on:** US-03.

### User Story US-05: Check Availability

**As a** customer,

**I want** to select a date and see if the venue is available,

**So that** I do not waste time requesting a date that is already booked.

**Priority:** Must-Have **Story Points:** 5 **Sprint:** Sprint 3 **Feature:** F3

**Acceptance Criteria:**

1. **Given** I am on a venue's details screen  
   **When** I select a date with no approved booking for this venue  
   **Then** I see "Available"  
   **And** I can continue to the booking request form

2. **Given** I am on a venue's details screen  
   **When** I select a date that already has an approved booking  
   **Then** I see "Not available - this date is already booked"  
   **And** the Continue button is disabled

3. **Given** I am selecting a date  
   **When** I open the date picker  
   **Then** past dates cannot be selected

4. **Given** a date has only pending requests for this venue  
   **When** I select that date  
   **Then** I see "Available"

**Depends on:** US-04. Sample approved bookings are entered in Firestore until US-10 is done (Section 5).

### User Story US-06: Send Booking Request

**As a** customer,

**I want** to send a booking request with the event date, time, guest count, and notes,

**So that** the administrator and I both have a clear booking record online.

**Priority:** Must-Have **Story Points:** 5 **Sprint:** Sprint 3 **Feature:** F4

**Acceptance Criteria:**

1. **Given** I selected an available date  
   **When** I enter the start time, guest count, and notes and tap Submit  
   **Then** my request is saved with the status "Pending"  
   **And** I see "Your request has been sent"

2. **Given** I am on the booking form  
   **When** I leave the time or guest count empty  
   **Then** I see "This field is required"  
   **And** the request is not sent

3. **Given** I sent a request  
   **When** I open My Bookings  
   **Then** I see the new request with the status "Pending"

**Depends on:** US-05.

### User Story US-07: View Booking Status

**As a** customer,

**I want** to see the status of my booking requests,

**So that** I know if they are pending, approved, or rejected without sending messages.

**Priority:** Must-Have **Story Points:** 3 **Sprint:** Sprint 3 **Feature:** F6

**Acceptance Criteria:**

1. **Given** I am signed in as a customer  
   **When** I open My Bookings  
   **Then** I see each request with its venue, date, and status

2. **Given** the status of my request has changed to "Approved" or "Rejected"  
   **When** I open My Bookings  
   **Then** I see the new status on that request

3. **Given** I have not sent any requests  
   **When** I open My Bookings  
   **Then** I see "You have no booking requests yet"

**Depends on:** US-06. Status changes come from US-10 in Sprint 4; until then they are tested with sample data.

### User Story US-08: Add Venue with Photo

**As a** venue administrator,

**I want** to add a venue with its details and photo,

**So that** customers can find it and request it in the app.

**Priority:** Must-Have **Story Points:** 8 **Sprint:** Sprint 4 **Feature:** F5

**Acceptance Criteria:**

1. **Given** I am on the Add Venue screen  
   **When** I enter the name, capacity, location, and description, choose a photo, and tap Save  
   **Then** the photo is uploaded  
   **And** the venue is saved with its photo  
   **And** customers can see it in the venue list

2. **Given** I am on the Add Venue screen  
   **When** I leave a required field empty  
   **Then** I see "This field is required"  
   **And** the venue is not saved

3. **Given** I am on the Add Venue screen  
   **When** I enter a capacity that is not a whole number above 0  
   **Then** I see "Capacity must be a number greater than 0"  
   **And** the venue is not saved

4. **Given** I am choosing a venue photo  
   **When** I choose a file that is not a JPG or PNG image  
   **Then** I see "Please choose a JPG or PNG image"  
   **And** the file is not uploaded

5. **Given** I am adding a venue  
   **When** the photo upload fails  
   **Then** I see "Photo upload failed. Please try again"  
   **And** the details I entered are kept so I can try again

**Depends on:** US-02 (administrator role).

### User Story US-09: Edit Venue

**As a** venue administrator,

**I want** to edit a venue's details and photo,

**So that** the venue information stays correct.

**Priority:** Must-Have **Story Points:** 5 **Sprint:** Sprint 4 **Feature:** F5

**Acceptance Criteria:**

1. **Given** I am viewing a venue as an administrator  
   **When** I change its details and tap Save  
   **Then** I see "Venue updated"  
   **And** customers see the new details

2. **Given** I am editing a venue  
   **When** I choose a new photo and tap Save  
   **Then** the venue shows the new photo

3. **Given** I am editing a venue  
   **When** I leave a required field empty  
   **Then** I see "This field is required"  
   **And** the changes are not saved

**Depends on:** US-08.

### User Story US-10: Approve or Reject Requests

**As a** venue administrator,

**I want** to review booking requests and approve or reject them,

**So that** customers get a clear decision and no venue is double booked.

**Priority:** Must-Have **Story Points:** 8 **Sprint:** Sprint 4 **Feature:** F6, F3

**Acceptance Criteria:**

1. **Given** I am signed in as an administrator  
   **When** I open Booking Requests  
   **Then** I see each request with its venue, customer name, date, time, guest count, notes, and status  
   **And** pending requests are shown first

2. **Given** I am viewing a pending request  
   **When** I tap Approve  
   **Then** the status changes to "Approved"  
   **And** that date is no longer available for this venue

3. **Given** I am viewing a pending request  
   **When** I tap Reject  
   **Then** the status changes to "Rejected"  
   **And** the date stays available for other customers

4. **Given** the venue already has an approved booking on that date  
   **When** I try to approve another request for the same date  
   **Then** I see "This venue is already booked on this date"  
   **And** the request stays "Pending"

5. **Given** two administrators approve requests for the same venue and date at the same moment  
   **When** both approvals are saved  
   **Then** only one request becomes "Approved"  
   **And** the other administrator sees "This venue is already booked on this date"

**Depends on:** US-06.

## 7. Should-Have User Stories (Priority 2)

These stories improve the Must-Have features F1, F4, and F6. They come from the proposal's validation and security goals and the Event Planner user type.

### User Story US-11: Organize Requests by Event

**As an** event planner,

**I want** to label each booking request with an event name and filter my requests by event or status,

**So that** I can track bookings for several clients separately.

**Priority:** Should-Have **Story Points:** 3 **Sprint:** Sprint 5 **Feature:** F6

**Acceptance Criteria:**

1. **Given** I am filling in the booking request form  
   **When** I enter an event name, such as "Ali Wedding", and submit  
   **Then** the request is saved with that event name  
   **And** My Bookings shows the event name on the request

2. **Given** I have requests for several events  
   **When** I filter My Bookings by an event name  
   **Then** I only see the requests for that event

3. **Given** I am on My Bookings  
   **When** I filter by "Pending", "Approved", or "Rejected"  
   **Then** I only see requests with that status

4. **Given** I am on My Bookings  
   **When** no request matches the filter I chose  
   **Then** I see "No requests match this filter"

**Depends on:** US-06, US-07.

### User Story US-12: Booking Form Validation

**As a** customer,

**I want** clear messages when I enter wrong booking details,

**So that** I can fix my request before I send it.

**Priority:** Should-Have **Story Points:** 3 **Sprint:** Sprint 5 **Feature:** F4

**Acceptance Criteria:**

1. **Given** I am on the booking form for a venue with a capacity of 200  
   **When** I enter a guest count of 250  
   **Then** I see "Guest count exceeds venue capacity (max 200)"  
   **And** the request is not sent

2. **Given** I am on the booking form  
   **When** I enter a guest count of 0 or a value that is not a number  
   **Then** I see "Guest count must be at least 1"  
   **And** the request is not sent

3. **Given** I selected today's date  
   **When** I choose a start time that has already passed  
   **Then** I see "Please choose a time later than now"  
   **And** the request is not sent

4. **Given** I fixed the wrong information  
   **When** I tap Submit again  
   **Then** my request is saved with the status "Pending"

**Depends on:** US-06.

### User Story US-13: Protect Booking Data

**As a** customer,

**I want** my bookings to be visible only to me and the administrators,

**So that** my event details stay private.

**Priority:** Should-Have **Story Points:** 5 **Sprint:** Sprint 6 **Feature:** F1

**Acceptance Criteria:**

1. **Given** I am signed in as a customer  
   **When** I open My Bookings  
   **Then** I only see my own requests

2. **Given** I am signed in as a customer  
   **When** I use the app  
   **Then** I do not see the Approve, Reject, Add Venue, or Edit Venue options

3. **Given** I am signed in as a customer  
   **When** I try to open another customer's booking or change a booking status  
   **Then** access is denied  
   **And** no data is shown or changed

4. **Given** I am not signed in  
   **When** I open the app  
   **Then** I only see the sign-in and registration screens  
   **And** no booking data is loaded

**Depends on:** US-02, US-06, US-10.

**Note:** Security rules are written with each story (see the Definition of Done). This story checks all of them together in Sprint 6, the security-rule review in the proposal timeline.

## 8. Nice-to-Have User Stories (Priority 3)

These are the three additional features in the proposal (A, B, C), built only if time permits.

### User Story US-14: Booking Status Notifications

**As a** customer,

**I want** to get a notification when my request is approved or rejected,

**So that** I do not need to keep checking the app.

**Priority:** Nice-to-Have **Story Points:** 5 **Sprint:** Sprint 5 (if time permits) **Feature:** A

**Acceptance Criteria:**

1. **Given** I sent a booking request  
   **When** an administrator approves or rejects it  
   **Then** I get a notification with the venue name, the date, and the new status

2. **Given** I received a status notification  
   **When** I tap it  
   **Then** the app opens that request in My Bookings

**Depends on:** US-10.

### User Story US-15: Favorite Venues

**As a** customer,

**I want** to save venues to my favorites,

**So that** I can find the venues I like quickly.

**Priority:** Nice-to-Have **Story Points:** 3 **Sprint:** Sprint 5 (if time permits) **Feature:** B

**Acceptance Criteria:**

1. **Given** I am on a venue details screen  
   **When** I tap the heart icon  
   **Then** the venue is added to my Favorites list  
   **And** the heart icon is filled

2. **Given** a venue is in my Favorites list  
   **When** I tap the filled heart icon  
   **Then** the venue is removed from my Favorites list

3. **Given** I have not saved any favorites  
   **When** I open Favorites  
   **Then** I see "You have no favorite venues yet"

**Depends on:** US-04.

### User Story US-16: Booking Reports

**As a** venue administrator,

**I want** to see booking counts for each venue,

**So that** I know which venues are booked the most.

**Priority:** Nice-to-Have **Story Points:** 3 **Sprint:** Sprint 5 (if time permits) **Feature:** C

**Acceptance Criteria:**

1. **Given** I am signed in as an administrator  
   **When** I open Reports  
   **Then** I see each venue with its number of approved, pending, and rejected requests

2. **Given** a request was approved or rejected  
   **When** I open Reports again  
   **Then** the counts include that change

**Depends on:** US-10.

## 9. Definition of Done

A user story is considered done when:

- All acceptance criteria are met and shown to the Product Owner.

- Unit or widget tests are written and passing.

- Overall test coverage stays at 70% or higher, as set in the proposal success criteria.

- Firestore security rules cover the data the story reads or writes.

- Code is reviewed in a pull request and merged.

- The story's GitHub Issue is updated and closed.

- The Product Owner accepts the story.
