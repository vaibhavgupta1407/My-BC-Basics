# Custom Business Central API — GET and POST learning example

This example is part of [My BC Basics](../../README.md) and accompanies the second technical blog draft about API integration.

**Status:** Source uploaded to GitHub. **AL compilation, deployment, and live GET/POST requests have not yet been performed or verified.**

## Files

| File | Purpose |
| --- | --- |
| [DemoIntegrationRequest.Table.al](DemoIntegrationRequest.Table.al) | Persistent demo table (object 50120), with auto-increment entry number and a SystemId. |
| [DemoIntegrationAPI.Page.al](DemoIntegrationAPI.Page.al) | Custom API page (50121), exposes GET and POST. |
| [DemoAPIAccess.PermissionSet.al](DemoAPIAccess.PermissionSet.al) | Sample permission set (50122) with read/insert/modify/delete on the demo table. |
| [Sample-GET-POST.http](Sample-GET-POST.http) | Example HTTP requests; replace placeholders locally. |

Only use **test data in a sandbox**. Do not commit credentials, bearer tokens, tenant secrets or customer data.

## How to test in Business Central

1. Open the AL project in VS Code and confirm that the project's `app.json` allows IDs 50120–50122.
2. Download symbols for your Business Central environment.
3. Compile and publish the extension to a development/sandbox company.
4. Assign an appropriate permission set (such as `Demo API Access`) to your testing identity or Business Central application account. In production, prefer a least-privilege permission set instead of granting all RIMD actions.
5. If using an external application, register an app in **Microsoft Entra ID** with the appropriate **Dynamics 365 Business Central** application permission, grant administrator consent, and register the app in **Business Central > Microsoft Entra Applications** with permission sets.
6. Obtain an OAuth 2.0 access token for the correct tenant and BC API resource. For client credentials, the scope is `https://api.businesscentral.dynamics.com/.default`.
7. Find the company GUID using an authorized company API or API Overview page.
8. Copy [Sample-GET-POST.http](Sample-GET-POST.http) to a private scratch file and replace the placeholder values. Do not commit real tokens.
9. Send the GET request. If no records exist yet, an empty `value` array is expected.
10. Send the POST request with `externalReference`, `description`, and `status`. The `entryNo` is auto-generated and `id` comes from `SystemId`; neither needs to be supplied.
11. Expect **201 Created** for a successful POST. Copy the returned `id` GUID, then GET that specific record. Expect **200 OK**.
12. Inspect the created record in Business Central via your preferred administrative/test interface. The example does not include a user-facing list page.

## Endpoint

```text
https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environment}/api/mybcbasics/integration/v1.0/companies({companyId})/demoRequests
```

The endpoint becomes available after the AL extension is successfully published and the calling identity has adequate permissions.

## Examples

POST JSON body:

```json
{
  "externalReference": "REQ002",
  "description": "Created through API",
  "status": "New"
}
```

A successful GET collection response uses a JSON object containing a `value` array. The real `id` is a GUID; values shown in the blog are illustrative, **not captured API results**.

## Troubleshooting

| HTTP status | What to check |
| --- | --- |
| 400 | JSON payload, AL validation, field sizes and request shape. |
| 401 | Bearer token and OAuth audience. |
| 403 | App authorization and assigned BC permission sets. |
| 404 | Tenant, environment, company GUID, API route, and extension publication. |
| 429 | Throttling and retry/back-off behavior. |

**Important:** We have not tested these requests against your tenant. A real GET or POST requires a published sandbox extension, an authorized identity and an access token. Do not paste access tokens or client secrets into chat.

## Microsoft Learn

- [Developing a custom API](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-develop-custom-api)
- [API endpoint structure](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/api-endpoint-structure)
- [Service-to-service authentication](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/automation-apis-using-s2s-authentication)
