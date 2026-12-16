# Sandbox API testing — Blog 02

Status as of 16 December 2026: **Pending execution**. Source files and HTTP templates are available; no compilation, deployment or live HTTP results have been verified.

## Prerequisites

- Business Central sandbox and AL symbols matching the environment.
- Compile and publish objects 50120–50122.
- Authorized test identity with appropriate Business Central permissions.
- For BC online, obtain an OAuth token for the BC API resource. Keep credentials and tokens private.
- Set tenant, environment and company GUID in a private copy of [Sample-GET-POST.http](Sample-GET-POST.http).

## Test cases

| ID | Test | Expected result | Actual result |
| --- | --- | --- | --- |
| API-01 | Compile AL extension | No compilation errors | Pending |
| API-02 | Publish to sandbox | Extension installed | Pending |
| API-03 | Authorized GET collection | 200 OK; value array | Pending |
| API-04 | POST valid demo request | 201 Created; generated id and entryNo | Pending |
| API-05 | GET by returned SystemId | 200 OK; fields match POST | Pending |
| API-06 | POST malformed JSON | 400 Bad Request | Pending |
| API-07 | GET without bearer token (BC online) | 401 Unauthorized | Pending |
| API-08 | GET using nonexistent record GUID | 404 Not Found | Pending |

## Evidence

Record BC version, test date, environment type, actual HTTP status, and pass/fail for each case. Capture sanitized screenshots of compilation, deployment, GET and POST responses. Never publish tokens, credentials, tenant identifiers or real customer data. Use synthetic test data and clean up created demo records in the sandbox when finished.

## References

- [Setup and test instructions](README.md)
- [HTTP request template](Sample-GET-POST.http)
- [API page source](DemoIntegrationAPI.Page.al)

Do not mark the tests as passed until actual results have been observed.
