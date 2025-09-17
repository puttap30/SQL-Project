create database music_store;
use music_store;
-- 1. Genre and MediaType
CREATE TABLE Genre (
	genre_id INT PRIMARY KEY,
	name VARCHAR(120)
);
select * from Genre;
CREATE TABLE MediaType (
	media_type_id INT PRIMARY KEY,
	name VARCHAR(120)
);
select * from MediaType;
-- 2. Employee
CREATE TABLE Employee (
	employee_id INT PRIMARY KEY,
	last_name VARCHAR(120),
	first_name VARCHAR(120),
	title VARCHAR(120),
	reports_to INT,
  levels VARCHAR(255),
	birthdate DATE,
	hire_date DATE,
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100)
);
select * from employee;
-- 3. Customer
CREATE TABLE Customer (
	customer_id INT PRIMARY KEY,
	first_name VARCHAR(120),
	last_name VARCHAR(120),
	company VARCHAR(120),
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100),
	support_rep_id INT,
	FOREIGN KEY (support_rep_id) REFERENCES Employee(employee_id)
);
select * from customer;
-- 4. Artist
CREATE TABLE Artist (
	artist_id INT PRIMARY KEY,
	name VARCHAR(120)
);
select * from artist;
-- 5. Album
CREATE TABLE Album (
	album_id INT PRIMARY KEY,
	title VARCHAR(160),
	artist_id INT,
	FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
);
select * from album;
-- 6. Track
CREATE TABLE Track (
	track_id INT PRIMARY KEY,
	name VARCHAR(200),
	album_id INT,
	media_type_id INT,
	genre_id INT,
	composer VARCHAR(220),
	milliseconds INT,
	bytes INT,
	unit_price DECIMAL(10,2),
	FOREIGN KEY (album_id) REFERENCES Album(album_id),
	FOREIGN KEY (media_type_id) REFERENCES MediaType(media_type_id),
	FOREIGN KEY (genre_id) REFERENCES Genre(genre_id)
);
select * from track;
-- 7. Invoice
CREATE TABLE Invoice (
	invoice_id INT PRIMARY KEY,
	customer_id INT,
	invoice_date DATE,
	billing_address VARCHAR(255),
	billing_city VARCHAR(100),
	billing_state VARCHAR(100),
	billing_country VARCHAR(100),
	billing_postal_code VARCHAR(20),
	total DECIMAL(10,2),
	FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);
select * from invoice;
-- 8. InvoiceLine
CREATE TABLE InvoiceLine (
	invoice_line_id INT PRIMARY KEY,
	invoice_id INT,
	track_id INT,
	unit_price DECIMAL(10,2),
	quantity INT,
	FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);
select * from invoiceline;
-- 9. Playlist
CREATE TABLE Playlist (
 	playlist_id INT PRIMARY KEY,
	name VARCHAR(255)
);
select * from playlist;
-- 10. PlaylistTrack
CREATE TABLE PlaylistTrack (
	playlist_id INT,
	track_id INT,
	PRIMARY KEY (playlist_id, track_id),
	FOREIGN KEY (playlist_id) REFERENCES Playlist(playlist_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);
select * from playlisttrack;

-- Questions
-- 1.Who is the senior most employee based on job title? 
select employee_id,first_name, last_name,title
from employee
order by title desc
limit 1;

-- 2.Which countries have the most Invoices?
select billing_country,count(*) as invoice_count 
from invoice
group by billing_country
order by invoice_count desc,billing_country asc;

-- 3.What are the top 3 values of total invoice?
select invoice_id ,total
from invoice
order by total desc
limit 3;

-- 4.Which city has the best customers? - We would like to throw a promotional Music Festival in the city we made the most money. Write a query that returns one city that has the highest sum of invoice totals. Return both the city name & sum of all invoice totals
select  billing_city,sum(total) as city
from invoice
group by billing_city
order by city desc
limit 1;

-- 5. Who is the best customer? - The customer who has spent the most money will be declared the best customer. Write a query that returns the person who has spent the most money
select c.customer_id,c.first_name,c.last_name,sum(i.total) as total_spent
from customer c
join invoice i on i.customer_id=c.customer_id
group by  c.customer_id, c.first_name, c.last_name
order by total_spent desc
limit 1;

-- 6. Write a query to return the email, first name, last name, & Genre of all Rock Music listeners. Return your list ordered alphabetically by email starting with A
select distinct c.email,c.first_name,c.last_name,g.name as genre
from customer c 
inner join invoice i on i.customer_id=c.customer_id
inner join invoiceline il on il.invoice_id=i.invoice_id
inner join track t on t.track_id=il.track_id
inner join genre g on g.genre_id=t.genre_id
where g.name='Rock'
order by c.email asc;

-- 7. Let's invite the artists who have written the most rock music in our dataset. Write a query that returns the Artist name and total track count of the top 10 rock bands 
select ar.name as artist ,count(*) as rock_count
from track t
inner join genre g on g.genre_id=t.genre_id
inner join album a on a.album_id=t.album_id
inner join artist ar on ar.artist_id=a.artist_id
where g.name='Rock'
group by ar.name 
order by rock_count desc
limit 10;

-- 8. Return all the track names that have a song length longer than the average song length.- Return the Name and Milliseconds for each track. Order by the song length, with the longest songs listed first
select t.name,t.milliseconds 
from track t
where t.milliseconds > (select avg(milliseconds) from track )
order by t.milliseconds desc;

-- 9. Find how much amount is spent by each customer on artists? Write a query to return customer name, artist name and total spent 
select concat(c.first_name,' ',c.last_name) as customer,a.name as Artist,sum(il.unit_price*il.quantity) as total
from customer c
inner join invoice i on i.customer_id=c.customer_id
inner join invoiceline il on il.invoice_id=i.invoice_id
inner JOIN Track  t  ON t.track_id = il.track_id
inner JOIN Album  al ON al.album_id = t.album_id
inner JOIN Artist a  ON a.artist_id= al.artist_id
GROUP BY customer, Artist
ORDER BY total DESC;

-- 10. We want to find out the most popular music Genre for each country. We determine the most popular genre as the genre with the highest amount of purchases. Write a query that returns each country along with the top Genre. For countries where the maximum number of purchases is shared, return all Genres
WITH genre_counts AS (
  SELECT c.country, g.name AS genre, COUNT(*) AS purchases
  FROM Customer c
  JOIN Invoice i      ON i.customer_id = c.customer_id
  JOIN InvoiceLine il ON il.invoice_id = i.invoice_id
  JOIN Track t        ON t.track_id    = il.track_id
  JOIN Genre g        ON g.genre_id    = t.genre_id
  GROUP BY c.country, g.name
),
ranked AS (
  SELECT country, genre, purchases,
         DENSE_RANK() OVER (PARTITION BY country ORDER BY purchases DESC) AS rnk
  FROM genre_counts
)
SELECT country, genre, purchases
FROM ranked
WHERE rnk = 1
ORDER BY country, genre;

-- 11.Write a query that determines the customer that has spent the most on music for each country. Write a query that returns the country along with the top customer and how much they spent. For countries where the top amount spent is shared, provide all customers who spent this amount
CREATE TEMPORARY TABLE tmp_genre_counts AS
SELECT c.country AS country, g.name AS genre, COUNT(*) AS purchases
FROM Customer c
JOIN Invoice i      ON i.customer_id = c.customer_id
JOIN InvoiceLine il ON il.invoice_id = i.invoice_id
JOIN Track t        ON t.track_id    = il.track_id
JOIN Genre g        ON g.genre_id    = t.genre_id
GROUP BY c.country, g.name;

CREATE TEMPORARY TABLE tmp_country_max AS
SELECT country, MAX(purchases) AS max_purchases
FROM tmp_genre_counts
GROUP BY country;

SELECT gc.country, gc.genre, gc.purchases
FROM tmp_genre_counts gc
JOIN tmp_country_max cm
  ON cm.country = gc.country AND cm.max_purchases = gc.purchases
ORDER BY gc.country, gc.genre;

DROP TEMPORARY TABLE IF EXISTS tmp_country_max;
DROP TEMPORARY TABLE IF EXISTS tmp_genre_counts;

