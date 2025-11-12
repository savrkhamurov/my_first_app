SET search_path=bookings;

DO $$
DECLARE
	new_book_ref char(6) := upper(substr(md5(random()::text),0,7));
	new_ticket_no text := ((random() * 10^12)::bigint)::text;
BEGIN
	INSERT INTO bookings (book_ref, book_date, total_amount)
	VALUES (new_book_ref,now(),0)
	ON CONFLICT DO NOTHING;

	INSERT INTO tickets (ticket_no, book_ref, passenger_id, passenger_name)
	VALUES (new_ticket_no, new_book_ref, '7606 314159', 'SHARAEV EVGENY')
	ON CONFLICT DO NOTHING;

	INSERT INTO ticket_flights (ticket_no, flight_id, fare_conditions, amount)
	VALUES (new_ticket_no, 19271, 'Business', 0),
		   (new_ticket_no, 19272, 'Business', 0)
	ON CONFLICT DO NOTHING;
END $$;
