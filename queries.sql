
SELECT bk.booking_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       v.brand || ' ' || v.model AS vehicle,
       bk.pickup_date, bk.return_date, bk.booking_status, bk.total_amount
FROM bookings bk
JOIN customers c ON c.customer_id = bk.customer_id
JOIN vehicles v ON v.vehicle_id = bk.vehicle_id
ORDER BY bk.booking_id;

SELECT v.brand || ' ' || v.model AS vehicle,
       COUNT(bk.booking_id) AS booking_count,
       COALESCE(SUM(bk.total_amount), 0) AS total_revenue
FROM vehicles v
LEFT JOIN bookings bk ON bk.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.brand, v.model
ORDER BY total_revenue DESC, booking_count DESC;

SELECT vehicle_id, brand, model, daily_rate
FROM vehicles
WHERE daily_rate > (SELECT AVG(daily_rate) FROM vehicles)
ORDER BY daily_rate DESC;

SELECT v.vehicle_id,
       v.brand || ' ' || v.model AS vehicle,
       v.plate_no,
       COUNT(m.maintenance_id) AS service_count,
       COALESCE(SUM(m.cost), 0) AS total_maintenance_cost,
       MAX(m.service_date) AS last_service_date
FROM vehicles v
LEFT JOIN maintenance_records m ON m.vehicle_id = v.vehicle_id
GROUP BY v.vehicle_id, v.brand, v.model, v.plate_no
HAVING COALESCE(SUM(m.cost), 0) > 5000
ORDER BY total_maintenance_cost DESC;
