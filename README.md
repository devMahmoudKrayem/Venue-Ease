# VenueEase

**Online Venue and Room Booking System**

VenueEase is a Flutter mobile application for browsing and reserving halls, meeting rooms, and event venues. Customers find a venue, check its availability, and send a booking request. Administrators publish venues and approve or reject requests from simple app screens.

> Software Engineering course team project, built in six two-week Scrum sprints.

---

## The Problem

People often reserve halls through phone calls, messages, or visits. This makes it hard to compare venues, confirm availability, and avoid double bookings. VenueEase gives customers one place to browse venues and send requests, and gives administrators one place to keep venue details, photos, and reservation decisions organized.

## Features

### Core (MVP)

| # | Feature | What it does |
|---|---------|--------------|
| F1 | Authentication and role-based access | Email/password sign-in with Firebase Authentication. Each account has a `user` or `admin` role and sees the matching screens. |
| F2 | Browse online venues | Customers view halls and rooms with photos, capacity, location, and details loaded from Cloud Firestore. |
| F3 | Online availability check | Customers pick a date and the app checks booking records. Approved bookings block the date, so double bookings are prevented. |
| F4 | Online reservation request | Customers submit the event date, time, guest count, and notes. The request is stored in Cloud Firestore with the status "Pending". |
| F5 | Admin venue and image management | Administrators add or edit venues and upload photos to Cloudinary. The image URL is saved with the venue in Firestore. |
| F6 | Booking status | Customers follow the status of their requests. Administrators approve or reject them. |

### Optional (if time permits)

| # | Feature | What it does |
|---|---------|--------------|
| A | Booking status notifications | A notification when a request is approved or rejected. |
| B | Venue favorites | Customers save favorite venues to their profile. |
| C | Simple booking reports | Administrators see booking counts for each venue. |

## Users

| User | Description |
|------|-------------|
| **Customer** (primary) | An individual or organizer planning a wedding, conference, meeting, or other event. |
| **Venue Administrator** (primary) | A hall or room owner, manager, or staff member responsible for reservations. |
| **Event Planner** (secondary) | A person arranging events for clients who needs to track requests for several events. |

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter (Dart), Material Design widgets |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Image hosting | Cloudinary (upload API) |
| Testing | Flutter test (unit and widget tests) |
| Version control | Git and GitHub (branches, pull requests, issues) |
| Project management | GitHub Issues, Milestones, and Projects |

## Architecture

```
Flutter screens (Customer / Admin)
        │
        ▼
Firebase Authentication ──► Cloud Firestore
                                ▲
Admin screen ──► Cloudinary ────┘  (image URL saved with the venue)
```

Customers browse venue data and create booking requests. Administrators add or edit venues and update booking status. For venue photos, the admin screen uploads the image to Cloudinary and saves the returned URL in the matching Firestore venue record.

## Project Plan

| Sprint | Weeks | Focus |
|--------|-------|-------|
| 1 | 3 - 4 | Repository and Firebase setup, registration, sign in by role |
| 2 | 5 - 6 | Firestore collections, venue list and details |
| 3 | 7 - 8 | Availability check, booking request, booking status |
| 4 | 9 - 10 | Add and edit venues, Cloudinary photo upload, approve or reject requests |
| 5 | 11 - 12 | Event tracking, input validation, optional features |
| 6 | 13 - 14 | Security-rule review, final testing, documentation, demo |

Work is tracked as **16 user stories** (US-01 to US-16) in [GitHub Issues](../../issues), each with a priority label and a sprint milestone.

## Documentation

- [Product backlog: user stories, acceptance criteria, and sprint plan](docs/product-backlog.md)
- [GitHub Issues: one issue per user story](../../issues)

## Definition of Done

A user story is done when:

- All acceptance criteria are met and shown to the Product Owner.
- Unit or widget tests are written and passing.
- Overall test coverage stays at 70% or higher.
- Firestore security rules cover the data the story reads or writes.
- Code is reviewed in a pull request and merged.
- The story's GitHub Issue is updated and closed.
- The Product Owner accepts the story.

## Getting Started

Setup instructions will be added during Sprint 1, once the Flutter project and the Firebase project are created.

## Team

| Name | Role | GitHub |
|------|------|--------|
| Mahmoud Nasser Abu Kraiem | Product Owner / Developer | [@devMahmoudKrayem](https://github.com/devMahmoudKrayem) |
| Hamza Mohammad Yassin Barakat | Scrum Master / Developer | [@iHamzaBt](https://github.com/iHamzaBt) |
| Ahmed Abdel Aal Al-Shoubaki | Developer | [@Ahmed-Alshobaki](https://github.com/Ahmed-Alshobaki) |
| Anas Sharif Hassan Al-Helou | Developer | [@anas-alhelou](https://github.com/anas-alhelou) |

## Status

The project is in the planning phase: the proposal and product backlog are complete, and Sprint 1 is next.
