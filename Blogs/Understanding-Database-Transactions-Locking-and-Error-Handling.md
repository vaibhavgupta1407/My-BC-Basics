# Understanding Database Transactions, Locking and Error Handling in Dynamics 365 Business Central

**By Vaibhav Gupta** | Microsoft Certified Business Central Developer Associate (MB-820)

## 1. Introduction

Business Central automatically manages database transactions. AL developers need to understand transaction boundaries, concurrency and runtime errors to maintain consistent data. Commit(), LockTable() and TryFunction solve different problems.

## 2. Database transactions

A transaction groups database operations into a logical unit. Sales posting may create customer, G/L, item and value entries. An unhandled error normally rolls back uncommitted changes. Test the following procedure in a sandbox.

```al
procedure UpdateCustomer(CustomerNo: Code[20])
var
    Customer: Record Customer;
begin
    Customer.Get(CustomerNo);
    Customer.Validate(Name, 'Updated Customer');
    Customer.Modify(true);
    Error('Something went wrong.');
end;
```

Expected result: the uncommitted customer modification is rolled back.

## 3. Commit()

Commit() explicitly ends the current write transaction. Subsequent writes belong to a new transaction.

```al
procedure UpdateCustomerWithCommit(CustomerNo: Code[20])
var
    Customer: Record Customer;
begin
    Customer.Get(CustomerNo);
    Customer.Validate(Name, 'Updated Customer');
    Customer.Modify(true);
    Commit();
    Error('Something went wrong.');
end;
```

Expected result: the committed change remains despite the later error. Use explicit commits only for intentionally independent units of work, such as batch processing. Avoid unnecessary commits inside posting events because they can break atomicity.

## 4. LockTable()

Concurrent sessions may read and modify the same records. Call LockTable() before the read that needs protection.

```al
procedure UpdateCustomerPhone(CustomerNo: Code[20]; NewPhoneNo: Text[30])
var
    Customer: Record Customer;
begin
    Customer.LockTable();
    Customer.Get(CustomerNo);
    Customer.Validate("Phone No.", NewPhoneNo);
    Customer.Modify(true);
end;
```

In a normal read-write session subsequent reads use update locks; with read scale-out they use repeatable-read behavior. LockTable does not necessarily lock every row immediately. Locks normally last until the transaction ends. Keep transactions short and use consistent locking order to reduce blocking and deadlocks.

## 5. TryFunction

Evaluate the return value of a try method to catch runtime errors. GetLastErrorText() retrieves error details.

```al
procedure ProcessCustomer(CustomerNo: Code[20])
begin
    ClearLastError();
    if TryGetCustomer(CustomerNo) then
        Message('Customer found successfully.')
    else
        Message('Error: %1', GetLastErrorText());
end;

[TryFunction]
local procedure TryGetCustomer(CustomerNo: Code[20])
var
    Customer: Record Customer;
begin
    Customer.Get(CustomerNo);
end;
```

An existing customer returns true; a missing customer returns false. Database writes inside try methods are not automatically rolled back on failure. On-premises blocks these writes by default; online allows them. Avoid writes inside try methods and do not silently ignore business errors. For a simple existence check, evaluating Customer.Get directly is usually preferable.

## 6. Comparison

Commit() ends a write transaction; LockTable() protects subsequent reads; TryFunction catches errors when its result is evaluated. None is a substitute for the others.

## 7. Real-world scenario

For an external customer integration, validate incoming data first, use try methods for parsing when appropriate, protect read-and-update operations when necessary, apply business validations, and commit only intentionally independent records. Log failures and design retries to avoid duplicate processing.

## 8. Common mistakes and best practices

Avoid unnecessary commits in posting subscribers, excessive locking, external API calls while holding locks, inconsistent lock ordering, ignored try results and assumptions that try methods roll back writes. Test complete workflows and error scenarios.

## 9. Practical testing

Use test data in a development environment. Test rollback without Commit(), persistence after Commit(), concurrent updates in two sessions, and valid and invalid customer numbers with TryFunction. TryFunction testing in BC260 on-premises was reported completed by the author; the remaining scenarios are suggested tests, not verified results.

## 10. Conclusion

Understanding transactions, locking and error handling helps developers maintain data consistency and build reliable Business Central extensions. Keep learning, keep sharing!

## Source code and Microsoft Learn references

- [GitHub repository](https://github.com/vaibhavgupta1407/My-BC-Basics)
- [TryFunction AL example](https://github.com/vaibhavgupta1407/My-BC-Basics/blob/main/DemoBC/ErrorHandling/TryFunctionExample.al)
- [Database.Commit()](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method)
- [Record.LockTable()](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method)
- [Handling errors using Try methods](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods)
