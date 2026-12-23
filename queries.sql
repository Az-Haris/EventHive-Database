-- Query 1 · Booking history
select b.id as booking_id, u.name as attendee_name, event_id, e.title as event_title, tickets_booked, total_price, status from bookings b
inner join users u on b.attendee_id = u.id
inner join events e on b.event_id = e.id
order by booking_id asc


-- Query 2 · Events with no booking history
select e.id as event_id, title, category from events e
where not exists (
  select 1 from bookings b
  where e.id = b.event_id
)
order by e.id asc

-- Query 3 · Available tech events
select id as event_id, title, available_seats, price from events
where category = 'tech' and available_seats > 0 and date >= '2027-02-01 09:00:00+06'
order by date asc, event_id asc

-- Query 4 · Ticket sales and revenue
select e.id as event_id, e.title,
  count(b.id) as confirmed_bookings,
  sum(b.tickets_booked) as tickets_sold,
  sum(b.total_price) as revenue
  from events e
inner join bookings b on e.id = b.event_id
where b.status = 'confirmed'
group by e.id
having count(b.id) > 2
order by revenue desc, e.id asc




