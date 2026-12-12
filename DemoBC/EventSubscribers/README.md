# Event Publishers and Subscribers in AL

This folder contains educational examples for Dynamics 365 Business Central 26.

## Files

| File | Purpose |
| --- | --- |
| [CustomerEventManagement.al](CustomerEventManagement.al) | Subscribes to the standard Customer table `OnBeforeInsertEvent`. |
| [CustomerProcessMgt.al](CustomerProcessMgt.al) | Publishes a custom `OnBeforeProcessCustomer` integration event. |
| [CustomerProcessSubscriber.al](CustomerProcessSubscriber.al) | Subscribes to the custom integration event and checks that the Customer Name is filled in. |

## How the custom example works

1. AL code calls `Codeunit "Customer Process Mgt."` and its `ProcessCustomer(Customer)` procedure.
2. The publisher first checks that `Customer."No."` is present.
3. It raises `OnBeforeProcessCustomer(Customer)`.
4. `Customer Process Subscriber` handles that event and calls `Customer.TestField(Name)`.
5. The process resumes if there is no error. The example deliberately does **not** save or change Customer records.

The standard table event example demonstrates the subscriber syntax but does not block Customer creation or update any data. This is intentional: applying a mandatory Name check to every Customer insert can break standard and integration workflows that populate Name after the initial insert.

## Try the publisher in your sandbox

After compiling and publishing the extension, call the public `ProcessCustomer(var Customer: Record Customer)` procedure from a separate test codeunit or an AL page action. For example:

```al
procedure DemoProcessCustomer(CustomerNo: Code[20])
var
    Customer: Record Customer;
    CustomerProcess: Codeunit "Customer Process Mgt.";
begin
    Customer.Get(CustomerNo);
    CustomerProcess.ProcessCustomer(Customer);
end;
```

Use a test Customer in a sandbox. To see the validation error, pass a record that has a number but a blank Name (for instance, use an unsaved record variable in a test), rather than altering production Customer data.

## Notes

- `OnBeforeInsertEvent` fires before a Customer record is inserted. Its `RunTrigger` parameter indicates whether the caller requested the table `OnInsert` trigger, and does not control whether this subscriber executes.
- A publisher only raises its event when the containing procedure is executed. Merely installing the extension does not call `ProcessCustomer`.
- Multiple subscribers to the same event have no guaranteed execution order.
- This is sample code; compile and test it in your own Business Central 26 sandbox. Do not use real customer data in demonstrations.

## Microsoft Learn

- [Events in AL](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al)
- [EventSubscriber attribute](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-eventsubscriber-attribute)
