CREATE SCHEMA cd;

CREATE TABLE cd.members (
    memid INT PRIMARY KEY,
    surname VARCHAR(200),
    firstname VARCHAR(200),
    address VARCHAR(300),
    zipcode INT,
    telephone VARCHAR(20),
    recommendedby INT,
    joindate TIMESTAMP,
    FOREIGN KEY (recommendedby) REFERENCES cd.members(memid)
);

CREATE TABLE cd.facilities (
    facid INT PRIMARY KEY,
    name VARCHAR(100),
    membercost NUMERIC,
    guestcost NUMERIC,
    initialoutlay NUMERIC,
    monthlymaintenance NUMERIC
);

CREATE TABLE cd.bookings (
    facid INT,
    memid INT,
    starttime TIMESTAMP,
    slots INT,
    FOREIGN KEY (memid) REFERENCES cd.members(memid),
    FOREIGN KEY (facid) REFERENCES cd.facilities(facid)
);

-- Insert sample members (5 rows)
INSERT INTO cd.members (memid, surname, firstname, address, zipcode, telephone, recommendedby, joindate) VALUES
(1, 'Smith', 'John', '123 Main St', 12345, '555-1234', NULL, '2020-01-10 10:00:00'),
(2, 'Doe', 'Jane', '456 Oak Ave', 67890, '555-5678', 1, '2020-02-15 14:30:00'),
(3, 'Brown', 'Charlie', '789 Pine Rd', 54321, '555-8765', 1, '2020-03-20 09:15:00'),
(4, 'Taylor', 'Emily', '321 Maple St', 13579, '555-2468', 2, '2020-04-05 16:45:00'),
(5, 'Wilson', 'Michael', '654 Cedar Blvd', 24680, '555-1357', 3, '2020-05-12 11:20:00');

-- Insert sample facilities (5 rows)
INSERT INTO cd.facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance) VALUES
(1, 'Tennis Court 1', 5.00, 25.00, 1000.00, 200.00),
(2, 'Tennis Court 2', 5.00, 25.00, 1000.00, 200.00),
(3, 'Badminton Court', 3.00, 15.00, 500.00, 100.00),
(4, 'Squash Court', 4.00, 20.00, 800.00, 150.00),
(5, 'Pool Table', 2.00, 10.00, 300.00, 50.00);

-- Insert sample bookings (5 rows)
INSERT INTO cd.bookings (facid, memid, starttime, slots) VALUES
(1, 1, '2020-06-01 09:00:00', 2),
(2, 2, '2020-06-02 10:00:00', 1),
(3, 3, '2020-06-03 11:00:00', 3),
(4, 4, '2020-06-04 12:00:00', 2),
(5, 5, '2020-06-05 13:00:00', 1);

--1
Select*from cd.facilities; 
/* This retrieves all columns and all rows from the facilities table in the cd schema. The * wildcard selects every field without filtering.*/

--2
select name, membercost from cd.facilities;
/*This query only returns the name and membercost columns from the facilities table. It’s useful when you only need specific information instead of the entire dataset.*/

--3
Select * from cd.facilities where membercost > 0;
/*This selects all facility records where the membercost is greater than zero. It effectively filters out free facilities.*/

--4
Select facid, name, membercost, monthlymaintenance from cd.facilities where membercost > 0 and membercost < monthlymaintenance/50;
/*This finds facilities that charge members a fee but the fee is less than one-fiftieth of the monthly maintenance cost. It ensures only low-cost, fee-based facilities are listed.*/

--5
Select * from cd.facilities where name like '%Tennis%';
/*This returns all facilities where the name contains the word “Tennis.” The % symbols are wildcards that allow for partial matches before and after the word.*/

--6
Select * from cd.facilities where facid in (1,5);
/*This retrieves the details of facilities with facid values of 1 or 5. Using IN avoids having to use multiple OR conditions.*/

--7
Select name, case when monthlymaintenance > 100 then 'expensive' else 'cheap' end as Cost from cd.facilities;
/*This adds a calculated column that labels each facility as “expensive” or “cheap” based on its monthly maintenance cost. It demonstrates how to classify data into categories using CASE*/

--8 
Select memid, surname, firstname, joindate from cd.members where joindate > '2012-09-01';
/*This lists all members who joined after September 1, 2012. The date comparison uses > to ensure only later join dates are included*/

--9
Select distinct surname from cd.members order by surname limit 10;
/*This returns the first 10 unique surnames in alphabetical order from the members table. DISTINCT ensures no duplicates are included*/

--10
Select surname from cd.members union select name from cd.facilities;
/*This combines surnames of members and names of facilities into a single result set. UNION automatically removes duplicates between the two queries*/

--11
Select max(joindate) as latest from cd.members;
/*This finds the most recent joindate from the members table. It returns only the latest date, not the member details*/

--12
Select firstname, surname, joindate
from cd.members
where joindate = (
    Select MAX(joindate)
    from cd.members
);
/*This retrieves the first and last names of the member(s) who joined most recently. The subquery finds the maximum join date, and the outer query matches members with that date*/


/*BONUS*/

--1 
Select facid, name, membercost, guestcost, initialoutlay, monthlymaintenance
from cd.facilities;

--2
Select name as facility_name, membercost as cost_to_member from cd.facilities;

--3
SELECT * FROM cd.facilities WHERE membercost <> 0;

--4
Select facid, name, membercost, monthlymaintenance
from cd.facilities
where membercost between 0.01 and (monthlymaintenance / 50 - 0.01);	

--5
Select * from cd.facilities where name ilike '%tennis%';

--6
Select f.*  
from cd.facilities f
join (values (1), (5)) as ids(facid) on f.facid = ids.facid;

--7
SELECT name,
       (ARRAY['cheap', 'expensive'])[(monthlymaintenance > 100)::int + 1] AS cost
FROM cd.facilities;

--8 
Select memid, surname, firstname, joindate
from cd.members
where joindate > DATE '2012-09-01';


--9
Select surname
from cd.members
group by surname
order by surname
limit 10;

--10
SELECT DISTINCT name_or_surname
FROM (
    SELECT surname AS name_or_surname
    FROM cd.members
    UNION ALL
    SELECT name
    FROM cd.facilities
) AS sub;

--11
Select joindate as latest
from cd.members
order by joindate desc
limit 1;

--12
Select firstname, surname, joindate
from (
    Select firstname, surname, joindate,
           rank() over (order by joindate desc) as rnk
    from cd.members
) sub
where rnk = 1;