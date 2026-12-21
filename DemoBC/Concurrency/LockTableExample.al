// LockTable() in Business Central AL
// Educational example: use a sandbox and a dedicated test customer.
// Adjust the object ID to your extension's available ID range.
codeunit 50190 "LockTable Example"
{
    procedure IncreaseCreditLimitWithoutLock(CustomerNo: Code[20]; Amount: Decimal)
    var
        Customer: Record Customer;
    begin
        Customer.Get(CustomerNo);
        Customer.Validate("Credit Limit (LCY)", Customer."Credit Limit (LCY)" + Amount);
        Customer.Modify(true);
    end;

    procedure IncreaseCreditLimitWithLock(CustomerNo: Code[20]; Amount: Decimal)
    var
        Customer: Record Customer;
    begin
        // Apply locking behavior before reading the record.
        Customer.LockTable();
        Customer.Get(CustomerNo);
        Customer.Validate("Credit Limit (LCY)", Customer."Credit Limit (LCY)" + Amount);
        Customer.Modify(true);
        // Locks are released when the transaction ends.
        // Avoid unnecessary processing or COMMIT here.
    end;
}

// Testing:
// 1. Use two independent sessions and the same test customer.
// 2. Compare concurrent read-modify-write operations with and without LockTable.
// 3. Verify the final credit limit and observe blocking or concurrency errors.
// Without explicit locking, concurrent updates may conflict; an overwrite
// is not guaranteed because Business Central can detect stale records.
//
// Without read scale-out, subsequent reads use UPDLOCK.
// With read scale-out, subsequent reads use REPEATABLEREAD.
// LockTable does not necessarily acquire an exclusive lock on the entire table.
// Reference:
// https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-locktable-method
