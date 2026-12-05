# Testing notes

## Environment
- Browser: 
- OS: 
- Device: 
- Date/time: 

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

## Questions for the product owner
-
