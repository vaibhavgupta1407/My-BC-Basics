# Understanding Event Subscribers in Dynamics 365 Business Central with Practical AL Examples

**By Vaibhav Gupta**  
*Microsoft Certified: Dynamics 365 Business Central Developer Associate (MB-820)*

As a Business Central developer, you often need to add validation or business logic to an existing process. Editing Microsoft's standard application code is not the preferred approach. **Events and event subscribers** allow you to extend behavior from your own AL extension.

This article explains the basics with practical code you can explore in the [My-BC-Basics repository](https://github.com/vaibhavgupta1407/My-BC-Basics).

## 1. What is an event?

An **event** gives other AL code a way to react when a particular point in an application process is reached.

Think of it this way:

- **Publisher:** Announces that an event has happened (or is about to happen).
- **Subscriber:** Runs code when that event is raised.

For example, you can subscribe to the Customer table's `OnBeforeInsertEvent` to run logic immediately before a customer is inserted.

The subscriber executes in the context of the publishing process. It does not automatically mean the transaction is committed.

## 2. Types of events

Business Central supports several types of events:

| Type | Simple explanation |
| --- | --- |
| **Business events** | Represent business activities and provide an event contract intended for subscribers. |
| **Integration events** | Allow developers to expose extension points in AL code. |
| **Trigger events** | Provided by the runtime for supported table and page trigger operations. |

You may also encounter internal events and other application event patterns. Always check which events are available for your installed version.

## 3. Practical example: standard table event subscriber

Let's subscribe to the Customer table's `OnBeforeInsertEvent`.

```al
namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

codeunit 50105 "Customer Event Management"
{
    [EventSubscriber(ObjectType::Table, Database::Customer,
        'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeCustomerInsert(
        var Rec: Record Customer; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary() then
            exit;

        // Place carefully reviewed validation or other logic here.
        // This demo intentionally does not change or block customers.
        if Rec.Name = '' then
            exit;
    end;
}
```

### How it works

1. A process tries to insert a Customer.
2. Business Central raises `OnBeforeInsertEvent`.
3. The subscriber is called.
4. In this learning example, it does not change the customer or stop the operation.

**Important:** It is tempting to add `Rec.TestField(Name)` to block unnamed customers, but some valid standard or integration flows insert a record before filling all its fields. Test such a requirement against all customer creation processes before enforcing it globally.

The `RunTrigger` parameter tells you whether the calling code requested the table's insert trigger. It is **not** a flag for skipping this subscriber.

[View the complete standard event subscriber](../DemoBC/EventSubscribers/CustomerEventManagement.al)

## 4. Practical example: create your own integration event

Suppose you have a custom customer process, and you want other extensions to add a check before it continues.

First, create an **event publisher**:

```al
namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

codeunit 50106 "Customer Process Mgt."
{
    procedure ProcessCustomer(var Customer: Record Customer)
    begin
        Customer.TestField("No.");

        OnBeforeProcessCustomer(Customer);

        // Continue your custom process here.
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeProcessCustomer(
        var Customer: Record Customer)
    begin
    end;
}
```

Next, create a **subscriber** for that event:

```al
namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

codeunit 50107 "Customer Process Subscriber"
{
    [EventSubscriber(
        ObjectType::Codeunit,
        Codeunit::"Customer Process Mgt.",
        'OnBeforeProcessCustomer', '',
        false, false)]
    local procedure ValidateCustomerName(
        var Customer: Record Customer)
    begin
        Customer.TestField(Name);
    end;
}
```

### What happens when the process runs?

1. Your code calls `ProcessCustomer(Customer)`.
2. The publisher checks that the customer number exists.
3. It raises `OnBeforeProcessCustomer`.
4. The subscriber checks the Name field.
5. If Name is blank, `TestField` raises an error; otherwise the calling process continues.

**Note:** These two codeunits are only a demonstration. Nothing calls `ProcessCustomer` automatically, and it does not insert, modify, or post records. You can call the procedure from a separate test codeunit or page action in your sandbox.

[View publisher AL code](../DemoBC/EventSubscribers/CustomerProcessMgt.al) · [View subscriber AL code](../DemoBC/EventSubscribers/CustomerProcessSubscriber.al)

## 5. OnBefore vs. OnAfter

The exact meaning depends on where the publisher raises the event.

- **OnBefore** events are normally used to check or adjust data before the main operation.
- **OnAfter** events are normally used to perform follow-up logic after that point in the operation.

An `OnAfter` event does **not** guarantee that a database transaction has already committed. Errors in a subscriber may still roll back work in the same transaction.

Do not rely on the relative order of multiple subscribers to the same event.

## 6. How to find the right event

**Option A: Visual Studio Code**

While editing AL, press **Shift + Alt + E** to browse available events and insert a subscriber.

**Option B: Event Recorder**

In VS Code, run the **Open Event Recorder** command, or open Event Recorder in the Business Central client when available. Record the process and review the events raised by your action. You can generate an AL snippet for a suitable event.

Before implementing your subscriber, inspect the event's parameters and the surrounding publisher code. The event name alone does not tell the whole story.

## 7. Common mistakes and best practices

- **Choose the correct event.** Verify the execution point and business process before coding.
- **Avoid unnecessary database calls.** Subscribers may run frequently, so extra lookups can affect performance.
- **Avoid unintended recursion.** Calling `Modify` or `Insert` from a related table event can raise more events.
- **Handle temporary records.** Check `IsTemporary()` when needed.
- **Do not depend on subscriber order.** Execution order is not guaranteed.
- **Be careful with `COMMIT`.** It may break the transaction boundary expected by the standard process.
- **Test complete workflows.** Include UI posting, background jobs, integrations, permissions and error scenarios where relevant.
- **Use appropriate errors.** A validation that raises `Error` can prevent the operation; do this only where it is intended.

## 8. Try the examples

The AL code is available in the public repository:

**[GitHub — Event Subscribers examples](../DemoBC/EventSubscribers/README.md)**

The code targets the repository's **Business Central 26** learning project with object IDs **50105–50107**. The files have been uploaded, but **I have not verified AL compilation or sandbox execution**. Please compile and test them in your own development environment before using them in a real solution.

## Conclusion

Event subscribers are a key part of writing maintainable Business Central extensions. They let you respond to standard and custom events without directly editing the original application.

The biggest lesson is not only *how* to subscribe to an event, but *which event* to choose and *how its code affects the whole business process*.

Have you faced a situation where choosing the wrong event caused unexpected behavior? Share your experience!

**Keep Learning, Keep Sharing! 🚀**

### Microsoft Learn references

- [Events in AL](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al)
- [Event types](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-event-types)
- [EventSubscriber attribute](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-eventsubscriber-attribute)
- [Subscribing to events](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events)
- [Finding events with Event Recorder](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-discoverability)
