USE sakila;

-- ==========================================================
-- DATABASE EXPLORATION
-- Sakila DVD Rental Database
-- Purpose: Understand the size and basic quality of the
-- database before performing business analysis.
-- ==========================================================


-- ----------------------------------------------------------
-- 1. Display all tables in the database
-- ----------------------------------------------------------

SHOW TABLES;


-- ----------------------------------------------------------
-- 2. Business Size Overview
-- ----------------------------------------------------------

-- Total number of customers
SELECT COUNT(*) AS total_customers
FROM customer;

-- Total number of films
SELECT COUNT(*) AS total_films
FROM film;

-- Total number of inventory copies
SELECT COUNT(*) AS total_inventory
FROM inventory;

-- Total number of rental transactions
SELECT COUNT(*) AS total_rentals
FROM rental;

-- Total number of payment transactions
SELECT COUNT(*) AS total_payments
FROM payment;

-- Total number of stores
SELECT COUNT(*) AS total_stores
FROM store;

-- total amount collected
select sum(p.amount) as total_amount
from payment as p;


-- ----------------------------------------------------------
-- 3. Data Quality Checks
-- ----------------------------------------------------------

-- Check for customers with missing email addresses
SELECT customer_id,
       first_name,
       last_name,
       email
FROM customer
WHERE email IS NULL;

-- Check for films with missing titles
SELECT COUNT(*) AS films_without_title
FROM film
WHERE title IS NULL;

-- Check for rental transactions with no return date
-- Note:
-- A NULL return_date does NOT necessarily indicate bad data.
-- It may simply represent rentals that are still active
-- (DVD not yet returned).

SELECT COUNT(*) AS active_rentals
FROM rental
WHERE return_date IS NULL;


-- ----------------------------------------------------------
-- 4. Duplicate Check
-- ----------------------------------------------------------

-- Check for duplicate customer email addresses
SELECT email,
       COUNT(*) AS occurrences
FROM customer
GROUP BY email
HAVING COUNT(*) > 1;


-- Question 1 
-- Marketing manager wants to identify the top 10 customers by total amount spend .
select c.first_name as first_name  , c.last_name  as last_name ,
sum(p.amount ) as total_amount ,
c.customer_id 
from customer as c left join payment as p 
on c.customer_id = p.customer_id 
group by c.customer_id
order by total_amount desc
limit 10

-- Question 2 
-- The Sales Manager wants to identify the customers who have rented the highest number of movies.
-- Display the Top 10 customers based on the total number of rental transactions.
select c.first_name as first_name ,
       c.last_name as last_name ,
       c.customer_id as customer_id , 
       count(r.rental_id)  as total_rentals
from customer as c left join rental as r 
on c.customer_id = r.customer_id 
group by c.customer_id 
order by total_rentals  desc 
limit 10

-- Question 3 
-- The Operations Manager wants to identify movies that have never been rented. 
-- This will help the company understand which films are not attracting customers
select f.title as film_title , 
       f.film_id  , count(r.rental_id) as total_rentals
from film as f left join inventory as i 
on f.film_id = i.film_id 
left join rental as r 
on r.inventory_id = i.inventory_id 
group by f.film_id 
having total_rentals = 0

-- Question 4 
-- The Marketing Team wants to identify the Top 10 most rented movies so they can understand customer preferences.
select f.title as film_title , 
       f.film_id  , count(r.rental_id) as total_rentals
from film as f left join inventory as i 
on f.film_id = i.film_id 
left join rental as r 
on r.inventory_id = i.inventory_id 
group by f.film_id 
order by total_rentals desc
limit 10

-- Question 5 
-- The Finance Manager wants to identify the Top 10 revenue-generating movies based on rental payments.
select f.title as title , 
       f.film_id  as film_id  , 
       sum(p.amount) as total_amt
from film as f left join inventory as i 
on f.film_id = i.film_id 
left join rental as r 
on r.inventory_id  = i.inventory_id 
left join payment as p 
on p.rental_id  = r.rental_id  
group by f.film_id 
order by total_amt desc 
limit 10

-- Question 6 
-- The Operations Manager wants to identify customers who have never rented a movie.

select count(r.rental_id ) as total_rented
from customer as c left join rental as r 
on c.customer_id = r.customer_id 
group by c.customer_id 
having total_rented = 0

-- Question 7 
-- The Finance Manager wants to identify all films that have generated more than $100 in total revenue.
-- Display the films in descending order of revenue.

select f.title as film_title , sum(p.amount) as total_revenue
from film as f left join inventory as i
on f.film_id = i.film_id 
left join rental as r 
on r.inventory_id  = i.inventory_id 
left join payment as p 
on p.rental_id = r.rental_id 
group by f.film_id 
having total_revenue > 100 
order by total_revenue desc

-- Question 8
-- The Business Manager wants to identify the movie categories that have generated the highest total revenue.
-- Display all categories from highest to lowest revenue. 

select c.name as category_name , sum(p.amount) as total_revenue
from category as c left join film_category as fm
on c.category_id = fm.category_id 
left join film as f 
on f.film_id = fm.film_id 
left join inventory as i 
on i.film_id  = f.film_id 
left join rental as r 
on r.inventory_id  = i.inventory_id 
left join payment as p 
on p.rental_id  = r.rental_id 
group by c.category_id 
order by total_revenue desc


-- Question 9 
-- The Marketing Manager wants to identify the Top 5 movie categories based on the total number of rental transactions.

select c.name as category_name , count(r.rental_id) as total_rentals
from category as c left join film_category as fm
on c.category_id = fm.category_id 
left join film as f 
on f.film_id = fm.film_id 
left join inventory as i 
on i.film_id  = f.film_id 
left join rental as r 
on r.inventory_id  = i.inventory_id 
left join payment as p 
on p.rental_id  = r.rental_id 
group by c.category_id 
order by total_rentals desc
limit 5

-- Question 10 
-- The Content Manager wants to identify the Top 10 actors whose movies have been rented the most.
 
select a.first_name as first_name  , a.last_name as last_name  , count(r.rental_id ) as total_rentals
from actor as a left join film_actor as fa
on a.actor_id = fa.actor_id 
left join film as f
on f.film_id  = fa.film_id 
left join inventory as i 
on f.film_id = i.film_id 
left join rental as r 
on r.inventory_id = i.inventory_id 
group by a.actor_id 
order by total_rentals desc 
limit 10


-- Question 11
-- The Content Manager wants to analyze movie ratings. Display the number of films available under each movie rating (G, PG, PG-13, R, NC-17). 
-- Sort the results from highest to lowest.
select rating , count(film.title) as count
from film 
group by rating 
order by rating desc

-- Question 12 
-- The Operations Manager wants to analyze the movie catalog by language.
-- Display the number of films available in each language, sorted from highest to lowest.

 select name , count(f.title ) 
 from film as f left join `language` as L
 on f.language_id = L.language_id 
 group by f.language_id  
 order by count(f.title ) desc

 
 -- Question 13 
 -- The Content Manager wants to understand the movie catalog by film length. 
 -- Display the Top 10 longest movies along with their duration (in minutes).

 select f.title  , f.`length` 
 from film as f 
 order by f.`length` desc
 limit 10
 
 -- Question 14 
 -- The Content Manager wants to identify the average duration of movies for each movie rating (G, PG, PG-13, R, NC-17).
 -- Display the ratings from the highest average duration to the lowest.
 
select rating , AVG(f.`length` ) as  average
from film as f
group by rating 
order by average desc

-- Question 15 
-- The Business Manager wants to identify the Top 10 actors based on the total revenue generated by the movies they have appeared in. 
-- Display the actors from highest to lowest revenue.
 
select a.first_name as first_name  , a.last_name as last_name  , sum(p.amount) as total_revenue
from actor as a left join film_actor as fa
on a.actor_id = fa.actor_id 
left join film as f
on f.film_id  = fa.film_id 
left join inventory as i 
on f.film_id = i.film_id 
left join rental as r 
on r.inventory_id = i.inventory_id 
left join payment as p
on p.rental_id = r.rental_id
group by a.actor_id 
order by total_revenue  desc 
limit 10





 
 
 
 
 
 
 




