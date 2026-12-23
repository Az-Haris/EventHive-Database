# EventHive: Database Design and SQL Queries

## Project Overview

EventHive is a PostgreSQL database for event ticket booking. It stores users, events and bookings, and helps an organizer answer questions such as which events have never received a booking and how much each popular event has earned.

One booking can cover several tickets, and cancelling a booking releases its seats. This is a database-only project, with no backend or deployment.

## Design Considerations

- The database has three tables: `users`, `events` and `bookings`.
- One account type covers both attendees and organizers, separated by `role`. Both can book tickets, but organizers cannot book their own events.
- A booking stores its `total_price` at the time of booking, so a later price change does not alter old bookings.
- Cancelled bookings are kept as history and excluded from ticket sales and revenue.
- A confirmed booking reduces available seats, and cancelling it restores them. A booking is rejected if there are too few seats.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps. `updated_at` is to be refreshed whenever a row changes.

## Database Tables

All fields are required, and each table has an `id` primary key.

### `users`

Stores attendees and organizers.

| Column                     | Type           | Rules                               |
| -------------------------- | -------------- | ----------------------------------- |
| `id`                       | `SERIAL`       | Primary key                         |
| `name`                     | `VARCHAR(50)`  | Required                            |
| `email`                    | `VARCHAR(100)` | Required, unique                    |
| `password`                 | `VARCHAR(255)` | Required, stores the hash only      |
| `role`                     | `VARCHAR(20)`  | `attendee` (default) or `organizer` |
| `created_at`, `updated_at` | `TIMESTAMPTZ`  | Default current time                |

### `events`

Stores the events run by organizers.

| Column                     | Type            | Rules                                                 |
| -------------------------- | --------------- | ----------------------------------------------------- |
| `id`                       | `SERIAL`        | Primary key                                           |
| `title`                    | `VARCHAR(255)`  | Required, not unique because events can share a title |
| `description`              | `TEXT`          | Required                                              |
| `category`                 | `VARCHAR(50)`   | Required                                              |
| `date`                     | `TIMESTAMP`     | Required                                              |
| `location`                 | `VARCHAR(255)`  | Required                                              |
| `total_seats`              | `INTEGER`       | Greater than 0                                        |
| `available_seats`          | `INTEGER`       | Between 0 and `total_seats`, starts equal to it       |
| `price`                    | `DECIMAL(10,2)` | 0 or more                                             |
| `organizer_id`             | `INTEGER`       | Foreign key to `users.id`                             |
| `created_at`, `updated_at` | `TIMESTAMPTZ`   | Default current time                                  |

### `bookings`

Stores every booking and links users to events.

| Column                     | Type            | Rules                                |
| -------------------------- | --------------- | ------------------------------------ |
| `id`                       | `SERIAL`        | Primary key                          |
| `event_id`                 | `INTEGER`       | Foreign key to `events.id`           |
| `attendee_id`              | `INTEGER`       | Foreign key to `users.id`            |
| `tickets_booked`           | `INTEGER`       | At least 1                           |
| `total_price`              | `DECIMAL(10,2)` | 0 or more, fixed at booking time     |
| `status`                   | `VARCHAR(20)`   | `confirmed` (default) or `cancelled` |
| `created_at`, `updated_at` | `TIMESTAMPTZ`   | Default current time                 |

## Table Relationships

| Relationship                | Forward | Reverse | Meaning                                                                                           |
| --------------------------- | ------- | ------- | ------------------------------------------------------------------------------------------------- |
| User → Events               | 1:N     | N:1     | An organizer can run zero or more events. Each event has one organizer.                           |
| User → Bookings             | 1:N     | N:1     | A user can make zero or more bookings. Each booking belongs to one user.                          |
| Event → Bookings            | 1:N     | N:1     | An event can have zero or more bookings. Each booking is for one event.                           |
| Users ↔ Events (attendance) | M:N     | M:N     | A user can attend many events and an event can have many attendees, connected through `bookings`. |

A user may book the same event more than once. The organizer relationship is separate from attendance.

## ERD

[EventHive ERD](https://drawsql.app/teams/alimuzzaman/diagrams/eventhive-dtabase-diagram)

## queries.sql Explanation

All four queries are in [`queries.sql`](queries.sql), in order, and each is labelled with a comment.

### Query 1: Booking History (`INNER JOIN`)

**Requirement:** Show every booking with the attendee's name and event title, ordered by booking ID.

**Explanation:** `bookings` is joined to `users` through `attendee_id` and to `events` through `event_id`. There is no status filter, so cancelled bookings are included.

### Query 2: Events with No Booking History (`NOT EXISTS`)

**Requirement:** Find events that have never received a booking, ordered by event ID.

**Explanation:** For each event, a subquery looks for a matching row in `bookings`. The event is kept only if there is none. An event with only cancelled bookings still has history, so it is not listed.

### Query 3: Available Tech Events (`WHERE`, `AND`, `ORDER BY`)

**Requirement:** List `tech` events with at least one free seat that start on or after 1 February 2027 at 09:00 in Dhaka.

**Explanation:** The category, seat and date conditions are combined with `AND`. The cutoff is fixed, so it does not depend on the day the query runs. Results are sorted by start time, then event ID.

### Query 4: Ticket Sales and Revenue (`GROUP BY`, `HAVING`)

**Requirement:** Report events with more than two confirmed bookings, with their booking count, tickets sold and revenue.

**Explanation:** `WHERE` removes cancelled bookings before grouping. Grouping by event ID keeps events with the same title separate. `HAVING` keeps groups with more than two bookings, `COUNT` and `SUM` calculate the totals, and results are sorted by revenue (highest first), then event ID.

## Key Features

- Three-table design with primary keys, foreign keys and value rules
- Price snapshot stored with each booking
- Booking history preserved after cancellation
- Reports using `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT` and `SUM`

## Viva Video

[Viva video](https://drive.google.com/file/d/1gU1rfV-53rz5REQooKldUFPoKAiVEQP6/view?usp=sharing)

1. Primary keys. What is a primary key? What properties must it have, and why do they matter when identifying a row?
2. Foreign keys. What is a foreign key? How does it help maintain valid relationships between tables?
3. Filtering. How do WHERE and HAVING differ? Explain what each clause filters and when it applies in a grouped query.
4. Joins. How do INNER JOIN and LEFT JOIN differ? Explain what each returns when a row in the left table has no match in the right table.

## Conclusion

EventHive models event booking with three related tables and answers the organizer's questions about booking history, unbooked events, upcoming tech events and revenue.
