# SingleInstance vs. Normal Codeunit

Normal codeunit variables have separate state. Repeated calls through the same variable can retain its state. A SingleInstance codeunit shares global state across variables within the same client session and company, until the company is closed.

## Run the example

Publish the extension to a sandbox and run codeunit 50111 using a development launch configuration (startupObjectType: Codeunit, startupObjectId: 50111).

Expected output:
- Normal A: 1, Normal B: 1
- SingleInstance A: 1, SingleInstance B: 2

The demo explicitly resets the shared counter before and after execution to make repeated runs predictable. No database records are modified.

Use normal codeunits for ordinary business logic and SingleInstance for deliberate session-level shared state, such as caching. Do not use it for durable storage or cross-session communication.

[Microsoft Learn: SingleInstance property](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-singleinstance-property)
