# Understanding API Integration in Dynamics 365 Business Central with Practical AL Examples

**By Vaibhav Gupta**  
*Microsoft Certified: Dynamics 365 Business Central Developer Associate (MB-820)*

> **Draft — not yet published to the blog website.** Example files are available in GitHub, but the code has **not** been compiled and the GET/POST calls have **not** been executed against a live Business Central sandbox.

## 1. What is API integration?

An API allows external applications to exchange data with Business Central. For example, a portal can create a request in Business Central, or a mobile app can read information using an HTTP request. API responses commonly use JSON.

## 2. Standard vs. custom APIs

Business Central includes standard APIs for common entities such as customers, vendors, and items. Before building a custom endpoint, check whether the standard API already meets your requirements.

For specialized data, an AL `PageType = API` page can expose your own table through a versioned endpoint.

## 3. Practical example: a demo integration request

Suppose an external portal wants to create requests with an external reference, description and status. To keep the example safe and independent from standard posting logic, we create a small custom table.

### Custom table

[View the complete table AL file](../DemoBC/APIIntegration/DemoIntegrationRequest.Table.al)

```al
table 50120 "Demo Integration Request"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "External Reference"; Code[50]) { }
        field(3; Description; Text[100]) { }
        field(4; Status; Code[20]) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}
```

The table uses an auto-incremented integer primary key. Each row also has a system-generated `SystemId` GUID.

### API page

[View the full API page AL file](../DemoBC/APIIntegration/DemoIntegrationAPI.Page.al)

```al
page 50121 "Demo Integration API"
{
    PageType = API;
    APIPublisher = 'mybcbasics';
    APIGroup = 'integration';
    APIVersion = 'v1.0';
    EntityName = 'demoRequest';
    EntitySetName = 'demoRequests';
    SourceTable = "Demo Integration Request";
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(entryNo; Rec."Entry No.") { Editable = false; }
                field(externalReference; Rec."External Reference") { }
                field(description; Rec.Description) { }
                field(status; Rec.Status) { }
            }
        }
    }
}
```

Properties such as `APIPublisher`, `APIGroup`, `APIVersion`, `EntityName` and `EntitySetName` define the external API route. `ODataKeyFields = SystemId` identifies a row by its GUID.

## 4. Endpoint

For Business Central online, the collection URL takes this form:

```text
https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environment}/api/mybcbasics/integration/v1.0/companies({companyId})/demoRequests
```

Replace the tenant, environment and company placeholders with values from your own **sandbox**.

## 5. GET request

Use GET to retrieve integration requests:

```http
GET https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environment}/api/mybcbasics/integration/v1.0/companies({companyId})/demoRequests
Authorization: Bearer {access_token}
Accept: application/json
```

If authorized, a successful list request should return **HTTP 200 OK** with a JSON object containing a `value` array. An empty array means no matching records were returned.

## 6. POST request

Use POST to create a demo request:

```http
POST https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environment}/api/mybcbasics/integration/v1.0/companies({companyId})/demoRequests
Authorization: Bearer {access_token}
Content-Type: application/json
Accept: application/json

{
  "externalReference": "REQ002",
  "description": "Created through API",
  "status": "New"
}
```

A successful POST should return **HTTP 201 Created** and the created entity. Copy the returned `id` value and use GET to retrieve that individual record. The request does not need to set `entryNo` or `id`.

[Open the ready-to-edit HTTP test template](../DemoBC/APIIntegration/Sample-GET-POST.http). Replace placeholders only in a **private local copy** — never commit bearer tokens.

## 7. Authentication and permissions

Business Central online APIs use **Microsoft Entra ID / OAuth 2.0**. For unattended systems, you can configure service-to-service authentication with a registered app and relevant Business Central API permissions. Grant administrator consent and register the application in Business Central with an appropriate permission set.

The client-credentials token request uses the scope:

`https://api.businesscentral.dynamics.com/.default`

The sample repository includes a [demo API permission set](../DemoBC/APIIntegration/DemoAPIAccess.PermissionSet.al). In real integrations, provide the minimum permissions needed.

## 8. Common errors

| Error | What to check |
| --- | --- |
| 400 Bad Request | Invalid JSON, values or field sizes. |
| 401 Unauthorized | Missing/expired token, wrong audience. |
| 403 Forbidden | Missing BC application authorization or permissions. |
| 404 Not Found | Wrong route, environment, company or unpublished extension. |
| 429 Too Many Requests | Rate limits; apply retries with backoff. |

## 9. Best practices

- Prefer standard APIs when possible.
- Keep APIs versioned and document field names.
- Use `SystemId` as a stable row identifier.
- Do not put secrets or access tokens in GitHub.
- Use least-privilege permissions.
- Test GET/POST and negative scenarios in a sandbox.
- Handle pagination, throttling and meaningful error responses.
- Validate inputs and avoid exposing sensitive fields.

## 10. Next step: collect real testing evidence

This draft intentionally does **not** include made-up screenshots or API responses. Compile and publish the AL extension, obtain an authorized token, and test both requests in Postman or the VS Code REST Client. Then add screenshots of the actual request and response **with all secrets and sensitive data hidden** before publishing.

**Keep Learning, Keep Sharing! 🚀**

## Source and references

- [All AL and HTTP examples](../DemoBC/APIIntegration/README.md)
- [Microsoft Learn — Custom API](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-develop-custom-api)
- [Microsoft Learn — Endpoint structure](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/api-endpoint-structure)
- [Microsoft Learn — S2S authentication](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/automation-apis-using-s2s-authentication)
