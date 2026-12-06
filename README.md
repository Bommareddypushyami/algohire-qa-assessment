
Algohire QA Engineer take-home assessment
Candidate: Pushyami Bommareddy Date tested: 5 Dec 2026 (IST)

Index
Deliverable	Location
Report (Parts 1, 2, 4 written findings, 6, 7)	report/report.pdf (working notes in report/notes.md)
35 test cases, 8 marked to automate first (Part 3)	test-cases/test-cases.xlsx
API collection, tokens removed (Part 4)	api/collection.json and api/environment.json (secrets blank)
SQL queries, audit and explanations (Part 5)	sql/queries.sql
Evidence, named by bug and test ID	evidence/
Automation (bonus)	automation/
Walkthrough video (3 minutes or less)	https://www.loom.com/share/94af02740cf04d199af0c25f45fdc46a
Scope and environment
Website: https://automationintesting.online (public shared site)
API: https://restful-booker.herokuapp.com (documentation at /apidoc/index.html)
Database: PostgreSQL on dbfiddle.uk, with "now" set to 2026-03-01 as instructed
Machine: Windows laptop, Google Chrome, Postman desktop app
Test data: made-up only. No real names, phone numbers or emails. No tokens or passwords are stored in this repository.
Not done: load testing, security attacks, scraping (not allowed by the brief).
How the work was done
SQL: ran the four required queries and a 21-check data audit on PostgreSQL; two audit problems were then tried on the live API.
API: built a Postman collection with a 7-request chained flow (token, create, read, update, partial update, delete, confirm 404), authentication tests, and bad-data tests.
Website: three time-boxed exploratory sessions, one in the admin area and one with browser DevTools.
Bugs: each report has steps, actual and expected result with the source of the expectation, severity, priority and evidence.
AI tools note
I used Claude (AI assistant) to plan the order of work, explain Postman and SQL steps, and draft the wording of the test cases and report.
Every request, query and website check was run by me, and every screenshot in evidence/ is from my own testing.
I checked AI output by running it: SQL results against the data by hand, API results by reading the data back with a separate GET request.
Where the AI's expectation was wrong (for example documentation status codes), I corrected the report to match what I observed.
Algohire QA Engineer take-home assessment
Candidate: Pushyami Bommareddy Date tested: 5 Dec 2026 (IST)

Index
Deliverable	Location
Report (Parts 1, 2, 4 written findings, 6, 7)	report/report.pdf (working notes in report/notes.md)
35 test cases, 8 marked to automate first (Part 3)	test-cases/test-cases.xlsx
API collection, tokens removed (Part 4)	api/collection.json and api/environment.json (secrets blank)
SQL queries, audit and explanations (Part 5)	sql/queries.sql
Evidence, named by bug and test ID	evidence/
Automation (bonus)	automation/
Walkthrough video (3 minutes or less)	VIDEO LINK HERE
Scope and environment
Website: https://automationintesting.online (public shared site)
API: https://restful-booker.herokuapp.com (documentation at /apidoc/index.html)
Database: PostgreSQL on dbfiddle.uk, with "now" set to 2026-03-01 as instructed
Machine: Windows laptop, Google Chrome, Postman desktop app
Test data: made-up only. No real names, phone numbers or emails. No tokens or passwords are stored in this repository.
Not done: load testing, security attacks, scraping (not allowed by the brief).
How the work was done
SQL: ran the four required queries and a 21-check data audit on PostgreSQL; two audit problems were then tried on the live API.
API: built a Postman collection with a 7-request chained flow (token, create, read, update, partial update, delete, confirm 404), authentication tests, and bad-data tests.
Website: three time-boxed exploratory sessions, one in the admin area and one with browser DevTools.
Bugs: each report has steps, actual and expected result with the source of the expectation, severity, priority and evidence.
AI tools note
I used Claude (AI assistant) to plan the order of work, explain Postman and SQL steps, and draft the wording of the test cases and report.
Every request, query and website check was run by me, and every screenshot in evidence/ is from my own testing.
I checked AI output by running it: SQL results against the data by hand, API results by reading the data back with a separate GET request.
Where the AI's expectation was wrong (for example documentation status codes), I corrected the report to match what I observed.
