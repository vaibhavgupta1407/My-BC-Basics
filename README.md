# My-BC-Basics

`DemoBC` is a Microsoft Dynamics 365 Business Central AL extension that demonstrates record filtering with `SetRange` and `SetFilter` on the **Customer List** page.

## What the extension does

- Displays `App published: Hello world` when you open the **Customer List**.
- Adds **Show Customer Filter Examples** to the page's processing actions. The action counts customers whose **Country/Region Code** is `US` or `CA` and whose **Balance (LCY)** is greater than zero. It displays the count in a message.

The action starts with `SetRange` to select country code `US` and customer numbers from `10000` through `20000`, inclusive. It uses `SetFilter` to require a positive balance and replace the original country filter with `US|CA`. Finally, `SetRange("No.")` clears the customer number filter before `Count()` runs. These filters apply to the action's customer record variable, so the visible list stays as it was.

## Run locally

1. Install Visual Studio Code and the **AL Language** extension. Use a Business Central 26 on-premises development instance. The project targets application version `26.0.0.0` and AL runtime `15.0`.
2. Open `DemoBC` as the AL project folder. Copy the repository's `.vscode/launch.json` into `DemoBC/.vscode/launch.json` if you need a launch configuration there.
3. Set `server`, `serverInstance`, and `tenant` for your instance. The provided configuration uses `http://bcserver`, instance `BC260`, tenant `default`, and Windows authentication.
4. Run **AL: Download Symbols** from the Command Palette, then press **F5** to publish and debug. The launch configuration opens the **Customer List** (page `22`). Dismiss the greeting and run **Show Customer Filter Examples** to see the count for your tenant's customer data.

## Project files

| File | Purpose |
| --- | --- |
| [DemoBC/HelloWorld.al](DemoBC/HelloWorld.al) | Defines the Customer List page extension (`50100`) and its filter example. |
| [DemoBC/app.json](DemoBC/app.json) | Declares the extension metadata, target application and runtime, and object ID range `50100`–`50149`. |
| [.vscode/launch.json](.vscode/launch.json) | Provides the on-premises launch configuration. |

## Event subscribers and custom publishers

New learning examples are available in [DemoBC/EventSubscribers](DemoBC/EventSubscribers/README.md):

- [CustomerEventManagement.al](DemoBC/EventSubscribers/CustomerEventManagement.al) — standard Customer table event subscriber, without modifying data.
- [CustomerProcessMgt.al](DemoBC/EventSubscribers/CustomerProcessMgt.al) — a custom integration event publisher.
- [CustomerProcessSubscriber.al](DemoBC/EventSubscribers/CustomerProcessSubscriber.al) — validates Customer Name when the custom event is raised.

These examples use codeunit IDs `50105`–`50107` and are intended for learning in a sandbox. Read the folder README for call examples and testing guidance. They have **not yet been compiled or tested** against the Business Central environment.

## CalcFields vs. SetAutoCalcFields

See [DemoBC/FlowFields](DemoBC/FlowFields/README.md) for a practical AL example comparing `Customer.CalcFields("Balance (LCY)")` with `Customer.SetAutoCalcFields("Balance (LCY)")`.

- [CalcFieldsVsSetAutoCalcFields.al](DemoBC/FlowFields/CalcFieldsVsSetAutoCalcFields.al) — adds a **Compare CalcFields and SetAutoCalcFields** action to the Customer List and shows customer counts and balance totals using both approaches.
- [FlowFields README](DemoBC/FlowFields/README.md) — explains the difference, how to run the example and what to test.

The example uses page extension ID `50108` and is read-only. It has **not yet been compiled or tested** in a Business Central sandbox.

## Technical blogs

- [Understanding Event Subscribers in Dynamics 365 Business Central with Practical AL Examples](Blogs/Understanding-Event-Subscribers-in-Business-Central.md) — my first detailed technical article, with examples and links to AL source code.

## Web version of the technical blog (GitHub Pages)

A responsive, standalone HTML version of the Event Subscribers article is available in [docs/index.html](docs/index.html). It includes a section navigation menu, formatted AL code, copy-code buttons, and source links.

**Site publication setup:** In repository **Settings → Pages**, set **Build and deployment → Source** to **Deploy from a branch**, then select **main** and **/docs** and click **Save**. After GitHub reports a successful deployment, the expected website address is:

https://vaibhavgupta1407.github.io/My-BC-Basics/

The URL is a target address until the Pages deployment is confirmed. GitHub Pages setup is a repository setting and is not enabled merely by adding an HTML file.

## API Integration — Blog 02

- [Understanding API Integration in Business Central — article](Blogs/Understanding-API-Integration-in-Business-Central.md)
- [Custom API AL code and test guide](DemoBC/APIIntegration/README.md)
- [Example GET / POST HTTP requests](DemoBC/APIIntegration/Sample-GET-POST.http)

The demonstration uses a custom table (50120), API page (50121), and permission set (50122). **Only GitHub source files and test templates are complete; compilation, sandbox deployment and live API calls are not yet verified.** The web article is committed at [docs/api-integration.html](docs/api-integration.html). [Read on GitHub Pages](https://vaibhavgupta1407.github.io/My-BC-Basics/api-integration.html) after deployment completes.

## Database Transactions, Locking and Error Handling — Blog 03

- [Technical article](Blogs/Understanding-Database-Transactions-Locking-and-Error-Handling.md)
- [Web version](docs/database-transactions-locking-error-handling.html)
- [Read on GitHub Pages](https://vaibhavgupta1407.github.io/My-BC-Basics/database-transactions-locking-error-handling.html)
- [TryFunction example](DemoBC/ErrorHandling/TryFunctionExample.al)

TryFunction testing was reported completed in BC260 on-premises; other transaction and concurrency tests remain unverified.
