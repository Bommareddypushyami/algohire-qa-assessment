# Testing notes

## Environment
- Browser:  chrome (for website sessions; not needed for Postman tests)
- OS: window
- Device: postman desktop app,Laptop
- Date/time: 5 dec 2026 , around 11:30 to 14:00 IST
- API: https://restful-booker.herokuapp.com
- Website: https://automationintesting.online 

### Ways the API accepts credentials
1. Token: POST /auth with {"username","password"} in the JSON body returns {"token": "..."}. The token is sent as a "Cookie: token=<value>" header on PUT, PATCH and DELETE.
2. Basic Auth: an "Authorization: Basic <base64 of admin:password123>" header, with no token.
3. Reading a booking (GET) needs no credentials.

### Tests

| ID | Request | Expected | Actual | Evidence |
|----|---------|----------|--------|----------|
| AUTH-1 | PUT /booking/{id}, no credentials | 401 Unauthorized (missing credentials) | 403 Forbidden | AUTH-1-no-token.png |
| AUTH-2 | PUT /booking/{id}, Cookie: token=wrongtoken123 | 401 or 403 (invalid credentials) | 403 Forbidden | AUTH-2-wrong-token.png |
| AUTH-3 | PUT /booking/{id}, Basic Auth admin/password123, no token | 200 if the documentation lists Basic Auth | 200 OK, booking changed | AUTH-3-basic-auth.png, AUTH-3-readback.png |
| AUTH-4 | POST /auth, wrong password | 401 Unauthorized | 200 OK, body says "Bad credentials" | AUTH-4-bad-login.png |
| AUTH-5 | GET /booking/{id}, no credentials | 200 (public read) | 200 OK, booking returned | AUTH-5-public-read.png |
| AUTH-6 | POST /auth, valid Basic Auth header but wrong password in body | Credentials judged by the body: rejected | 200 OK, body says "Bad credentials" | AUTH-6-basic-on-auth.png |

### What happens when credentials are missing, wrong or on the wrong endpoint
- Missing (AUTH-1) and wrong (AUTH-2): both return 403, so a client cannot tell "not logged in" from "bad token".
- Wrong password at login (AUTH-4): returns 200 with an error message in the body, not an error status. A client that checks only the status code would treat a failed login as a success.
- Wrong endpoint (AUTH-6): /auth reads credentials only from the JSON body. A valid Basic Auth header sent to /auth is ignored.
- Public endpoint (AUTH-5): GET needs no login, so anyone who knows or guesses a booking ID can read the guest name and dates.
- Basic Auth (AUTH-3): the update endpoints accept the admin username and password directly, so the password alone is enough, with no token needed.

### How I checked each claim
I sent each request in Postman and recorded the status code and body. For AUTH-3 I read the booking back with GET to confirm the data really changed. Each request was run on a fresh booking, because the shared server resets and the chain's delete step removes bookings.

## Bugs found (add one line each as you find them)
- BUG-01: 
API validation bug): Checkout before check-in is accepted
Environment: Windows, Postman desktop, 5 Dec 2026, ~12:35 IST, restful-booker.herokuapp.com
Steps: POST /booking with checkin 2026-12-22 and checkout 2026-12-20, then GET /booking/1385
Actual: 200 OK on create, and GET returns the same reversed dates.
Expected: a 4xx error. A stay cannot end before it starts (basic booking logic; SQL audit A06 shows the same bad data).
Severity: Major. Priority: High. Reversed dates break availability and price calculation.
Evidence: API-checkout-before-checkin.png, API-checkout-before-checkin-readback.png
- BUG-02: 
(API validation bug): Negative total price is accepted
Steps: POST /booking with totalprice -500, then GET /booking/178
Actual: 200 OK on create, and GET returns totalprice -500.
Expected: a 4xx error. A price cannot be negative.
Severity: Major. Priority: High. It can corrupt revenue figures and refunds.
Evidence: API-negative-price.png, API-negative-price-readback.png
BUG-03 (API behaviour): Failed login returns 200 OK
Steps: POST /auth with username admin and password wrongpassword
Actual: 200 OK, body {"reason": "Bad credentials"}.
Expected: 401 Unauthorized. A failed login should not return a success status. (Expectation from standard HTTP semantics; to be compared with the documentation.)
Severity: Medium. Priority: Medium. Clients that check only the status code will treat a failed login as a success.
Evidence: AUTH-4-bad-login.png, AUTH-6-basic-on-auth.png
BUG-04 (API robustness): Missing firstname causes 500 Internal Server Error
Environment: Windows, Postman desktop, 5 Dec 2026, restful-booker.herokuapp.com
Steps: POST /booking with a valid body that has no "firstname" field
Actual: 500 Internal Server Error, repeated on every attempt.
Expected: 400 Bad Request with a message naming the missing field. Invalid input must not crash the server. (Source: HTTP standard; documentation says: fill in after Step 2)
Severity: Major. Priority: High. The client gets no useful error, and a server error hides a validation problem.
Evidence: API-500-missing-firstname.png
BUG-07 (Functional): Booking can be made for dates in the past
Environment: Windows, Chrome, automationintesting.online, 5 Dec 2026
Steps: 1) Open a room  2) Select 1 Dec 2026 to 3 Dec 2026 (today is 5 Dec 2026)  3) Enter guest details  4) Click Reserve Now
Actual: The booking is accepted and a confirmation is shown.
Expected: Past dates cannot be selected or reserved. (Source: common booking logic; a guest cannot stay in the past. Confirm with the product owner.)
Severity: Medium. Priority: Medium. It lets bad bookings reach the calendar and the owner's reports.

[report.pdf](https://github.com/user-attachments/files/35908696/report.pdf)



